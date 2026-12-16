-- ===========================================================================
--  BurnerLaptopRice · Hyprland (0.57+, Lua-Config)
--  Wird zur Laufzeit in die laufende Session geladen (siehe scripts/rice-switch)
-- ===========================================================================

local SRC = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = SRC:match("^(.*)/[^/]+$") or "."

package.path = DIR .. "/?.lua;" .. DIR .. "/?/init.lua;" .. package.path

local C = dofile(DIR .. "/colors.lua")

local function hex(name, fallback)
	return (C[name] or fallback or C.primary or "84d6c2"):gsub("#", "")
end

local function colour(name)
	return hex(name)
end

local function rgba(name, alpha)
	return "rgba(" .. colour(name) .. (alpha or "ff") .. ")"
end

-- ---------------------------------------------------------------------------
-- Umgebung
--------------------------------------------------------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "WhiteSur-cursors")
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("ADW_DEBUG_COLOR_SCHEME", "prefer-dark")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("SDL_VIDEODRIVER", "wayland,x11")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- ---------------------------------------------------------------------------
-- Monitor
--------------------------------------------------------------------------------
-- Aufstellung kommt aus der lokalen monitors.lua der Haupt-Rice
-- (~/.config/hypr/monitors.lua, nicht im Repo). Fehlt sie, gilt die
-- generische Regel: bevorzugte Auflösung, automatisch angeordnet.
local mon_setup = (os.getenv("HOME") or "") .. "/.config/hypr/monitor-setup.lua"
local mon_ok, mon_mod = pcall(dofile, mon_setup)
local has_mon_setup = mon_ok and type(mon_mod) == "table" and type(mon_mod.apply) == "function"

-- Workspaces pro Monitor: Gruppen 1-10, 11-20, ... je Bildschirm.
local RICE_ROOT = DIR:gsub("/config/hypr$", "")
local ws_ok, ws_mod = pcall(dofile, DIR .. "/workspaces.lua")
local workspaces = (ws_ok and type(ws_mod) == "table") and ws_mod or nil

local function sync_workspaces()
	if not workspaces or type(workspaces.bind_workspaces) ~= "function" then return end
	pcall(workspaces.bind_workspaces)
	-- Waybar-Config (feste Gruppen je Monitor) nachziehen; die Leiste liest
	-- die Datei per SIGUSR2 neu. Fehlt sie, passiert nichts.
	pcall(hl.exec_cmd, RICE_ROOT .. "/scripts/rice-bar render >/dev/null 2>&1")
end

-- Verbundene DRM-Ausgaenge lesen: interne Panels (eDP/LVDS/DSI) von externen
-- Bildschirmen unterscheiden. Bei Fehler bleibt der bisherige Monitor-Plan.
local function read_drm_connectors()
	local internal, external = {}, {}
	local pipe = io.popen([[for f in /sys/class/drm/card*-*/status; do
		[ -r "$f" ] && printf '%s %s\n' "$f" "$(cat "$f")"
	done 2>/dev/null]])
	if not pipe then return internal, external, false end
	for line in pipe:lines() do
		local path, status = line:match("^(%S+)%s+(%S+)$")
		if status == "connected" and path then
			local port = path:match("/([^/]+)/status$") or ""
			port = port:gsub("^card%d+%-", "")
			-- Achtung: Lua-Patterns kennen kein "|". Die Alternation muss
			-- einzeln geprueft werden, sonst matcht "^(eDP|LVDS|DSI)%-"
			-- wortwoertlich und interne Panels gelten nie als intern.
			if port:match("^eDP%-") or port:match("^LVDS%-") or port:match("^DSI%-") then
				internal[#internal + 1] = port
			elseif port ~= "" and not port:match("^Writeback") then
				external[#external + 1] = port
			end
		end
	end
	pipe:close()
	return internal, external, true
end

-- Live-Zustand der Outputs (auch deaktivierte): Name -> { description, enabled }.
local function monitor_map()
	local map = {}
	local ok_mons, mons = pcall(hl.get_monitors, { all = true })
	if ok_mons and type(mons) == "table" then
		for _, mon in ipairs(mons) do
			local ok_fields, name, desc, enabled = pcall(function()
				return mon.name, mon.description, mon.enabled
			end)
			if ok_fields and name then
				map[name] = { description = desc, enabled = enabled }
			end
		end
	end
	return map
end

local function monitor_active(map, port)
	local info = map[port]
	return info ~= nil and info.enabled ~= false
end

local function internal_in_list(port)
	if port:match("^eDP%-") or port:match("^LVDS%-") or port:match("^DSI%-") then
		return true
	end
	return false
end

local function resolve_port(output, live)
	if output:sub(1, 5) == "desc:" then
		local want = output:sub(6)
		for name, info in pairs(live) do
			if info.description == want then return name end
		end
		return output
	end
	return output
end

local function apply_monitor_layout(force)
	local internal, external, scanned = read_drm_connectors()
	local has_external = scanned and #external > 0
	local has_internal = scanned and #internal > 0

	if not has_mon_setup then
		hl.monitor({
			output = "",
			mode = "preferred",
			position = "auto",
			scale = 1,
		})
		if has_internal then
			for _, p in ipairs(internal) do
				if has_external then
					hl.monitor({ output = p, disabled = true })
				else
					hl.monitor({ output = p, disabled = false, mode = "preferred", position = "0x0", scale = 1 })
				end
			end
		end
		return
	end

	if not scanned or not has_internal then
		mon_mod.apply()
		return
	end

	local live = monitor_map()

	-- Nichts zu tun, wenn der gewuenschte Zustand schon steht. Das verhindert
	-- auch Rueckkopplung durch die monitor.added/removed-Ereignisse, die das
	-- Aus-/Einschalten des internen Panels selbst ausloest.
	if not force then
		if has_external then
			local all_off = true
			for _, p in ipairs(internal) do
				if monitor_active(live, p) then all_off = false break end
			end
			if all_off then return end
		else
			local all_on = true
			for _, p in ipairs(internal) do
				if not monitor_active(live, p) then all_on = false break end
			end
			if all_on then return end
		end
	end

	if has_external then
		-- Externer Bildschirm (Dock/HDMI/DP/DVI) angeschlossen: Laptop-Panel
		-- aus. Die Regeln in monitors.lua werden dabei auf disabled=true
		-- gesetzt, damit auch ein spaeteres mon_mod.apply() es aus laesst.
		for _, m in ipairs(mon_mod.list or {}) do
			if type(m) == "table" and type(m.output) == "string" then
				local port = resolve_port(m.output, live)
				if internal_in_list(port) then
					m.output = port
					m.disabled = true
				end
			end
		end

		mon_mod.apply()

		-- Nachfassen, falls die Regel (z. B. desc:...) nicht griff.
		local after = monitor_map()
		for _, p in ipairs(internal) do
			if monitor_active(after, p) then
				hl.monitor({ output = p, disabled = true })
			end
		end
	else
		-- Kein externer Bildschirm mehr: Laptop-Panel sofort wieder an und
		-- allein auf 0x0, weil die Position in monitors.lua relativ zum
		-- Mehrschirm-Aufbau ist (eDP-1 dort z. B. x = -1817) und der Laptop
		-- sonst ausserhalb des sichtbaren Bereichs laege.
		local covered = {}
		for _, m in ipairs(mon_mod.list or {}) do
			if type(m) == "table" and type(m.output) == "string" then
				local port = resolve_port(m.output, live)
				if internal_in_list(port) then
					m.output = port
					m.disabled = false
					m.mode = m.mode or "preferred"
					m.scale = m.scale or 1
					m.position = "0x0"
					covered[port] = true
				end
			end
		end

		mon_mod.apply()

		local after = monitor_map()
		for _, p in ipairs(internal) do
			if not covered[p] or not monitor_active(after, p) then
				hl.monitor({ output = p, disabled = false, mode = "preferred", position = "0x0", scale = 1 })
			end
		end
	end
end

local apply_monitors = function(force)
	apply_monitor_layout(force)
	sync_workspaces()
end

-- Fuer den Waechter rice-display-auto (hyprctl eval "rice_apply_monitors(true)").
function rice_apply_monitors(force)
	apply_monitors(force == true)
end

-- Fuer rice-monitors: Regeln und Waybar-Gruppen nach Layoutwechsel neu setzen.
function rice_sync_workspaces()
	sync_workspaces()
end

apply_monitors(true)

-- Beim An- und Abstecken eines externen Bildschirms sofort reagieren.
local monitor_timer = 0
local function apply_monitors_soon()
	monitor_timer = monitor_timer + 1
	local generation = monitor_timer
	hl.timer(function()
		if generation ~= monitor_timer then return end
		apply_monitors(false)
	end, { timeout = 150, type = "oneshot" })
end

hl.on("monitor.added", apply_monitors_soon)
hl.on("monitor.removed", apply_monitors_soon)

-- ---------------------------------------------------------------------------
-- Look & Feel
--------------------------------------------------------------------------------
hl.config({
	-- AMD rendert, HDMI haengt an NVIDIA: Hardware-Cursor-Blits schlagen fehl.
	cursor = {
		no_hardware_cursors = true,
	},

	general = {
		layout = "dwindle",
		gaps_in = 5,
		gaps_out = 10,
		border_size = 1,
		resize_on_border = false,
		allow_tearing = false,
		col = {
			active_border = rgba("primary"),
			inactive_border = rgba("outline_variant"),
		},
	},

	decoration = {
		rounding = 15,
		rounding_power = 2,
		active_opacity = 1.0,
		inactive_opacity = 0.9,
		shadow = {
			enabled = false,
			range = 4,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},
		blur = {
			enabled = true,
			size = 4,
			passes = 2,
			ignore_opacity = true,
			new_optimizations = true,
			special = false,
			popups = true,
			xray = true,
			vibrancy = 0.1696,
		},
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	animations = {
		enabled = true,
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		focus_on_activate = true,
		allow_session_lock_restore = true,
		background_color = rgba("background"),
	},

	render = {
		new_render_scheduling = true,
		cm_auto_hdr = 0,
	},

	input = {
		kb_layout = "de",
		kb_variant = "",
		kb_options = "",
		follow_mouse = 1,
		sensitivity = 0,
		accel_profile = "flat",
		force_no_accel = true,
		numlock_by_default = true,
		repeat_delay = 250,
		repeat_rate = 35,
		touchpad = {
			natural_scroll = true,
			tap_to_click = true,
			disable_while_typing = true,
			clickfinger_behavior = true,
		},
	},

	gestures = {
		workspace_swipe_distance = 700,
		workspace_swipe_cancel_ratio = 0.15,
		workspace_swipe_direction_lock = true,
	},
})

-- ---------------------------------------------------------------------------
-- Animationen (aus dem Vorbild uebernommen)
--------------------------------------------------------------------------------
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("been", { type = "bezier", points = { { 0.24, 0.9 }, { 0.25, 0.91 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1.0 }, { 0.0, 1.0 } } })
hl.curve("linear", { type = "bezier", points = { { 0.0, 0.0 }, { 1.0, 1.0 } } })
hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("slow", { type = "bezier", points = { { 0.0, 0.85 }, { 0.3, 1.0 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.7, 0.6 }, { 0.1, 1.1 } } })
hl.curve("bounce", { type = "bezier", points = { { 1.1, 1.6 }, { 0.1, 0.85 } } })

hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "slow", style = "popin" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "been", style = "popin 70%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "overshot" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "wind" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bounce", style = "popin" })

-- ---------------------------------------------------------------------------
-- Gesten
--------------------------------------------------------------------------------
-- Gesten kommen von der Haupt-Rice (4 Finger horizontal = Workspace,
-- 3 Finger hoch = Special). Hyprland kann bestehende Gesten nicht
-- ersetzen ("will be overshadowed"), also hier bewusst keine eigenen.

-- ---------------------------------------------------------------------------
-- Fenster- und Layer-Regeln
--------------------------------------------------------------------------------
-- dofile statt require: beim erneuten Anwenden (rice-switch --reload) würde
-- require die schon geladenen Module aus package.loaded nehmen und die
-- neuen Tastenbelegungen nie ausführen.
dofile(DIR .. "/rules.lua")

-- ---------------------------------------------------------------------------
-- Tasten
--------------------------------------------------------------------------------
dofile(DIR .. "/keybinds.lua")

-- ---------------------------------------------------------------------------
-- Einstellungen aus dem Einstellungsfenster (optional)
--------------------------------------------------------------------------------
-- Zusatz-Keybinds (Tastatur-Seite) und Overrides/Regeln/Autostart
-- (Fenster-, Maus-, Workspace-Seite) liegen im State-Ordner und werden
-- bei jedem Reload neu angewandt.
local USER_STATE = os.getenv("HOME") .. "/.local/state/burner-rice"

local function load_optional(path)
	local fh = io.open(path, "r")
	if not fh then return nil end
	fh:close()
	local ok, result = pcall(dofile, path)
	if ok and type(result) == "table" then return result end
	return nil
end

local custom_binds = load_optional(USER_STATE .. "/custom-keybinds.lua")
if custom_binds then
	for _, item in ipairs(custom_binds) do
		if type(item) == "table" and type(item.keys) == "string" and type(item.cmd) == "string" then
			pcall(hl.unbind, item.keys)
			pcall(hl.bind, item.keys, hl.dsp.exec_cmd(item.cmd))
		end
	end
end

local user_overrides = load_optional(USER_STATE .. "/overrides.lua")
if user_overrides then
	if type(user_overrides.config) == "table" then
		pcall(hl.config, user_overrides.config)
	end
	if type(user_overrides.window_rules) == "table" then
		for _, rule in ipairs(user_overrides.window_rules) do
			if type(rule) == "table" then pcall(hl.window_rule, rule) end
		end
	end
end

-- ---------------------------------------------------------------------------
-- Session/Portale (beim Start; die Haupt-Config endet vor ihrem eigenen Block,
-- wenn die Burner-Rice aktiv ist)
-- ---------------------------------------------------------------------------
hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY "
		.. "XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE "
		.. "&& systemctl --user start hyprland-session.target")
	if user_overrides and type(user_overrides.autostart) == "table" then
		for _, cmd in ipairs(user_overrides.autostart) do
			if type(cmd) == "string" and cmd ~= "" then hl.exec_cmd(cmd) end
		end
	end
end)
