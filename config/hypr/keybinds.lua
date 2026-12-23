-- Tastenkürzel – bewusst identisch zur Hyprland-Rice belegt.
-- Wo die Haupt-Rice die dynamic-island-Shell aufruft, steht hier das
-- Gegenstück der Burner-Rice (rofi, mako, hyprlock, rice-*).

local info = debug.getinfo(1, "S").source
local DIR = info:sub(2):match("^(.*)/[^/]+$")
local RICE = DIR:gsub("/config/hypr$", "")
local SCRIPTS = DIR .. "/scripts" -- Volume, Helligkeit, Screenshot (config/hypr/scripts)
local TOOLS = RICE .. "/scripts" -- rice-* liegen auf Repo-Ebene
local STATE = (os.getenv("HOME") or "") .. "/.local/state/burner-rice"
local recorded = {}
local pending_cmd = nil

local function run(cmd)
	pending_cmd = cmd
	return hl.dsp.exec_cmd(cmd)
end

-- bind() ueberschreibt eine Belegung der Haupt-Rice, statt sie zu stapeln.
local function bind(keys, action, opts)
	pcall(hl.unbind, keys)
	hl.bind(keys, action, opts)
	if pending_cmd then
		recorded[#recorded + 1] = keys .. "\t" .. pending_cmd
		pending_cmd = nil
	end
end

-- Der Super-Tap der Haupt-Rice (Shell-Menü / 6x = Shell-Reload) hat hier
-- nichts zu suchen: er hat im Burner-Modus die Shell der Haupt-Rice gestartet.
pcall(hl.unbind, "SUPER + SUPER_L")

-- Kombinationen, die es hier nicht gibt (Shell-Ansichten). Ohne Unbind
-- würden sie ins Leere greifen.
local drop = {
	"SUPER + Tab",
	"SUPER + ALT + D",
	"SUPER + ALT + SHIFT + M",
}
for i = 1, #drop do
	pcall(hl.unbind, drop[i])
end

local ROFI = "rofi -show drun -config " .. RICE .. "/config/rofi/config.rasi"
local PICKER = "rofi -dmenu -i -config " .. RICE .. "/config/rofi/picker.rasi"
local LOCK = "hyprlock -c " .. DIR .. "/hyprlock.conf"
local TOGGLE = TOOLS .. "/rice-toggle"

-- Apps -------------------------------------------------------------------
bind("SUPER + Q", run("kitty"))
bind("SUPER + Return", run("kitty"))
bind("SUPER + W", run("zen-browser"))
bind("SUPER + P", run("kate"))
bind("SUPER + E", run("nemo"))
bind("CTRL + ALT + V", run("prlimit --stack=unlimited pwvucontrol"))
bind("SUPER + B", run(RICE .. "/scripts/rice-bluetooth"))
bind("SUPER + ALT + N", run(RICE .. "/scripts/rice-wifi"))

-- Shell-Ansichten --------------------------------------------------------
bind("SUPER + Space", run(ROFI))
bind("SUPER + A", run("makoctl mode -t do-not-disturb"))
bind("SUPER + N", run("makoctl dismiss --all"))
bind("SUPER + I", run("kitty --class sysmon -e btop"))
bind("SUPER + X", run(RICE .. "/scripts/rice-power"))
-- Einstellungen: GTK-Fenster, rofi-Menü nur als Rückfallebene
bind("SUPER + SHIFT + G", run('command -v python3 >/dev/null && ' .. RICE .. '/scripts/rice-settings-gui || ' .. RICE .. '/scripts/rice-settings'))
bind("SUPER + L", run(LOCK))
bind("SUPER + ALT + L", run("[ -n \"$(pidof hyprlock)\" ] || " .. LOCK), { locked = true })
bind("SUPER + SHIFT + L", run("systemctl suspend"), { locked = true })

-- Fenster ----------------------------------------------------------------
bind("SUPER + C", hl.dsp.window.close())
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + ALT + space", hl.dsp.window.float())
bind("SUPER + SHIFT + P", hl.dsp.window.pin())
bind("CTRL + SUPER + Backslash", hl.dsp.window.center())
bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
bind("SUPER + Comma", hl.dsp.group.toggle())
bind("SUPER + U", hl.dsp.window.move({ out_of_group = true }))
bind("ALT + TAB", hl.dsp.window.cycle_next(), { repeating = true })
bind("SHIFT + ALT + TAB", hl.dsp.window.cycle_next({ next = false }), { repeating = true })

-- Fokus und Verschieben
bind("SUPER + left", hl.dsp.focus({ direction = "left" }))
bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
bind("SUPER + up", hl.dsp.focus({ direction = "up" }))
bind("SUPER + down", hl.dsp.focus({ direction = "down" }))
bind("SUPER + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
bind("SUPER + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
bind("SUPER + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Workspaces -------------------------------------------------------------
-- Jeder Monitor hat seine eigene 10er-Gruppe (siehe workspaces.lua und
-- monitors.lua). SUPER+1..5 adressiert den Workspace der fokussierten
-- Anzeige, nicht einen globalen Index; die Gruppen bleiben so pro Monitor.
local ws_mod = nil
do
	local ok, mod = pcall(dofile, DIR .. "/workspaces.lua")
	if ok and type(mod) == "table" and type(mod.offset) == "function" then
		ws_mod = mod
	end
end

local function workspace_target(i)
	local offset = 0
	if ws_mod then
		local ok, value = pcall(ws_mod.offset)
		if ok and type(value) == "number" then offset = value end
	end
	return offset + i
end

local function wsaction(action, i)
	return function()
		local target = tostring(workspace_target(i))
		if action == "move" then
			return hl.dispatch(hl.dsp.window.move({ workspace = target, follow = false }))
		end
		return hl.dispatch(hl.dsp.focus({ workspace = target }))
	end
end

-- Alte globale Belegungen (6..0) entfernen, damit nichts aus einer früheren
-- Konfiguration hängen bleibt; die Haupt-Rice belegt nur 1..5.
for i = 6, 10 do
	local key = (i == 10) and "0" or tostring(i)
	pcall(hl.unbind, "SUPER + " .. key)
	pcall(hl.unbind, "SUPER + SHIFT + " .. key)
	pcall(hl.unbind, "SUPER + ALT + " .. key)
end

for i = 1, 5 do
	local key = tostring(i)
	bind("SUPER + " .. key, wsaction("focus", i))
	bind("SUPER + SHIFT + " .. key, wsaction("move", i))
	bind("SUPER + ALT + " .. key, wsaction("move", i))
end
bind("CTRL + SUPER + Left", hl.dsp.focus({ workspace = "m-1" }), { repeating = true })
bind("CTRL + SUPER + Right", hl.dsp.focus({ workspace = "m+1" }), { repeating = true })
bind("CTRL + SUPER + SHIFT + Left", hl.dsp.window.move({ workspace = "m-1" }), { repeating = true })
bind("CTRL + SUPER + SHIFT + Right", hl.dsp.window.move({ workspace = "m+1" }), { repeating = true })
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "m+1" }))

-- Scratchpads ------------------------------------------------------------
bind("SUPER + S", run(TOGGLE .. " special"))
bind("SUPER + G", run(TOGGLE .. " steam steam steam"))
bind("SUPER + M", run(TOGGLE .. " music spotify spotify-launcher"))
bind("SUPER + D", run(TOGGLE .. " communication Discord discord"))
bind("CTRL + SHIFT + Escape", run(TOGGLE .. " sysmon sysmon 'kitty --class sysmon -e btop'"))
bind("SUPER + ALT + S", hl.dsp.window.move({ workspace = "special:special" }))

-- Audio und Helligkeit ---------------------------------------------------
bind("XF86AudioMute", run(SCRIPTS .. "/volume.sh --toggle"), { locked = true })
bind("SUPER + SHIFT + M", run(SCRIPTS .. "/volume.sh --toggle"), { locked = true })
bind("XF86AudioMicMute", run(SCRIPTS .. "/volume.sh --toggle-mic"), { locked = true })
bind("End", run((os.getenv("HOME") or "") .. "/.local/bin/mic-mute"), { locked = true })
bind("XF86AudioRaiseVolume", run(SCRIPTS .. "/volume.sh --inc"), { locked = true, repeating = true })
bind("XF86AudioLowerVolume", run(SCRIPTS .. "/volume.sh --dec"), { locked = true, repeating = true })
bind("XF86MonBrightnessUp", run(SCRIPTS .. "/brightness.sh --inc"), { locked = true })
bind("XF86MonBrightnessDown", run(SCRIPTS .. "/brightness.sh --dec"), { locked = true })

-- Medien
bind("CTRL + SUPER + Space", run("playerctl play-pause"), { locked = true })
bind("XF86AudioPlay", run("playerctl play-pause"), { locked = true })
bind("SUPER + ALT + P", run("kitty --class rice-player --title 'Cinder Player' -e " .. TOOLS .. "/rice-player"))
bind("XF86AudioNext", run("playerctl next"), { locked = true })
bind("XF86AudioPrev", run("playerctl previous"), { locked = true })

-- Screenshots ------------------------------------------------------------
bind("Print", run(SCRIPTS .. "/screenshot.sh full"), { locked = true })
bind("SUPER + SHIFT + S", run(SCRIPTS .. "/screenshot.sh region"))
bind("SUPER + SHIFT + ALT + S", run(SCRIPTS .. "/screenshot.sh region --edit"))

-- Werkzeuge --------------------------------------------------------------
bind("SUPER + V", run("cliphist list | head -n 300 | " .. PICKER .. " -p Zwischenablage | cliphist decode | wl-copy"))
bind("SUPER + ALT + V", run("cliphist list | " .. PICKER .. " -p 'Löschen' | cliphist delete"))
bind("SUPER + SHIFT + C", run("hyprpicker -a"))
bind("SUPER + SHIFT + W", run(RICE .. "/scripts/rice-wall --random"))
bind("SUPER + ALT + W", run(RICE .. "/scripts/rice-wallhaven"))
bind("CTRL + SUPER + SHIFT + T", run(RICE .. "/scripts/rice-theme random"))
bind("CTRL + SUPER + N", run(TOOLS .. "/rice-night toggle"))
bind("CTRL + SUPER + G", run(TOOLS .. "/rice-game toggle"))

-- Rice wechseln ----------------------------------------------------------
bind("SUPER + SHIFT + R", run(RICE .. "/scripts/rice-switch burner"))
bind("CTRL + SUPER + ALT + R", run(RICE .. "/scripts/rice-waybar restart"))
bind("CTRL + SUPER + SHIFT + R", run(RICE .. "/scripts/rice-switch main"))
bind("SUPER + SHIFT + Q", run(RICE .. "/scripts/rice-kill"))

-- Aufnahme, Emoji, Tastenkürzel, Monitore --------------------------------
bind("CTRL + ALT + R", run(TOOLS .. "/rice-record"))
bind("SUPER + ALT + R", run(TOOLS .. "/rice-record --sound"))
bind("SUPER + SHIFT + ALT + R", run(TOOLS .. "/rice-record --region --sound"))
bind("SUPER + Period", run(TOOLS .. "/rice-emoji"))
bind("SUPER + K", run(TOOLS .. "/rice-keybinds"))
bind("SUPER + ALT + M", run(TOOLS .. "/rice-monitors next"))

-- Übersicht für `rice-keybinds` schreiben (Verzeichnis existiert im Betrieb).
pcall(function()
	local fh = io.open(STATE .. "/keybinds.tsv", "w")
	if not fh then
		return
	end
	for i = 1, #recorded do
		fh:write(recorded[i], "\n")
	end
	fh:close()
end)
