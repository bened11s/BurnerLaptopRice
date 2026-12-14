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

local function apply_monitors()
	if not has_mon_setup then
		hl.monitor({
			output = "",
			mode = "preferred",
			position = "auto",
			scale = 1,
		})
		return
	end

	local internal, external, scanned = read_drm_connectors()
	if scanned and #internal > 0 and #external == 0 then
		-- monitors.lua kommt von der Haupt-Rice und kann ein Docked-Profil mit
		-- disabled=true fuer den Laptop-Bildschirm enthalten. Ohne externen
		-- Monitor wuerde dann der letzte echte Output ausgehen und Hyprland nur
		-- noch einen Headless-FALLBACK anlegen. Deshalb interne Panels hier
		-- zwangsweise aktiv lassen (inkl. Ersatzwerten, falls Felder fehlen).
		local desc_to_port = {}
		local ok_mons, mons = pcall(hl.get_monitors, { all = true })
		if ok_mons and type(mons) == "table" then
			for _, mon in ipairs(mons) do
				local ok_fields, name, desc = pcall(function() return mon.name, mon.description end)
				if ok_fields and name and desc then desc_to_port[desc] = name end
			end
		end

		for _, m in ipairs(mon_mod.list or {}) do
			if type(m) == "table" and type(m.output) == "string" then
				local port = m.output
				if port:sub(1, 5) == "desc:" then
					port = desc_to_port[port:sub(6)] or port
				end
				for _, p in ipairs(internal) do
					if port == p then
						m.output = p
						if m.disabled == true then
							m.disabled = false
							m.mode = m.mode or "preferred"
							m.scale = m.scale or 1
						end
						-- Positionen aus monitors.lua sind relativ zum
						-- Mehrschirm-Aufbau (eDP-1 steht dort z. B. links
						-- vom HP-Monitor, x = -1817). Allein angeschlossen
						-- waere der Laptop-Bildschirm damit selbst
						-- ausserhalb des sichtbaren Bereichs.
						m.position = "0x0"
						break
					end
				end
			end
		end

		mon_mod.apply()
		-- Falls die interne Regel nur per desc:... vorlag und live nicht griff,
		-- den tatsaechlichen Portnamen zusaetzlich explizit aktivieren.
		for _, p in ipairs(internal) do
			local covered = false
			for _, m in ipairs(mon_mod.list or {}) do
				if type(m) == "table" and m.output == p then covered = true break end
			end
			if not covered then
				hl.monitor({ output = p, disabled = false, mode = "preferred", position = "0x0", scale = 1 })
			end
		end
	else
		mon_mod.apply()
	end
end

apply_monitors()

-- Externen Bildschirm im Betrieb abgesteckt: Regel erneut anwenden, damit der
-- Laptop nicht mit deaktiviertem Panel und Headless-FALLBACK zurueckbleibt.
hl.on("monitor.removed", apply_monitors)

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
-- Session/Portale (beim Start; die Haupt-Config endet vor ihrem eigenen Block,
-- wenn die Burner-Rice aktiv ist)
-- ---------------------------------------------------------------------------
hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY "
		.. "XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE "
		.. "&& systemctl --user start hyprland-session.target")
end)
