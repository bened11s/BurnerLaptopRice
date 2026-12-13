-- Keybinds (BurnerLaptopRice)
-- bind() raeumt vorher die Tastenbelegung der alten Rice weg (hl.unbind),
-- damit z. B. SUPER+Q nicht gleichzeitig "Fenster schliessen" und "Terminal"
-- ausloest. Ein `hyprctl reload` stellt die alten Binds komplett wieder her.

local SRC = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = SRC:match("^(.*)/[^/]+$") or "."
local RICE = DIR:gsub("/config/hypr$", "")
local SCRIPTS = DIR .. "/scripts"

-- Altlast der Haupt-Rice: SUPER allein (beim Loslassen) zaehlt dort Taps und
-- laedt beim 6. Mal die dynamic-island-Shell neu. Im Burner-Modus wuerde damit
-- die alte Leiste wieder auftauchen (und das Wallpaper der Shell das unsere
-- ueberdecken), also Belegung entfernen.
pcall(hl.unbind, "SUPER + SUPER_L")

local function bind(keys, action, opts)
	pcall(hl.unbind, keys)
	return hl.bind(keys, action, opts)
end

local function run(cmd)
	return hl.dsp.exec_cmd(cmd)
end

local function script(name)
	return SCRIPTS .. "/" .. name
end

local function rice(name)
	return RICE .. "/scripts/" .. name
end

-- ---------------------------------------------------------------------------
-- Programme
--------------------------------------------------------------------------------
bind("SUPER + Return", run("kitty"))
bind("SUPER + SHIFT + Return", run("kitty --class kitty-float"))
bind("SUPER + Q", hl.dsp.window.close())
bind("CTRL + ALT + Delete", hl.dsp.exit())
bind("SUPER + E", run("dolphin"))
bind("SUPER + SHIFT + E", run("dolphin"))
bind("SUPER + D", run('rofi -show drun -config "' .. RICE .. '/config/rofi/config.rasi"'))
bind("SUPER + B", run("xdg-open 'https://'"))
bind("SUPER + C", run("hyprpicker -a"))
bind(
	"SUPER + V",
	run(
		"cliphist list | head -n 200 | rofi -dmenu -i -p Clipboard -config '"
			.. RICE
			.. "/config/rofi/picker.rasi' | cliphist decode | wl-copy"
	)
)
bind("SUPER + W", run(rice("rice-wall")))
bind("SUPER + L", run("pidof hyprlock || hyprlock -c '" .. DIR .. "/hyprlock.conf'"))
bind("SUPER + SHIFT + Q", run(rice("rice-kill")))
bind("SUPER + Escape", run(rice("rice-power")))
bind("SUPER + SHIFT + R", run(rice("rice-switch") .. " burner"))

-- ---------------------------------------------------------------------------
-- Fenster
--------------------------------------------------------------------------------
bind("SUPER + Space", hl.dsp.window.float())
bind("SUPER + P", hl.dsp.window.pseudo())
bind("SUPER + J", run("hyprctl dispatch togglesplit"))
bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + SHIFT + P", hl.dsp.window.pin())
bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
bind("ALT + Tab", hl.dsp.window.cycle_next(), { repeating = true })

-- ---------------------------------------------------------------------------
-- Fokus
--------------------------------------------------------------------------------
bind("SUPER + left", hl.dsp.focus({ direction = "left" }))
bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
bind("SUPER + up", hl.dsp.focus({ direction = "up" }))
bind("SUPER + down", hl.dsp.focus({ direction = "down" }))

-- Fenster verschieben
bind("SUPER + CTRL + left", hl.dsp.window.move({ direction = "left" }))
bind("SUPER + CTRL + right", hl.dsp.window.move({ direction = "right" }))
bind("SUPER + CTRL + up", hl.dsp.window.move({ direction = "up" }))
bind("SUPER + CTRL + down", hl.dsp.window.move({ direction = "down" }))

-- Fenster skalieren
bind("SUPER + SHIFT + left", run("hyprctl dispatch resizeactive -50 0"), { repeating = true })
bind("SUPER + SHIFT + right", run("hyprctl dispatch resizeactive 50 0"), { repeating = true })
bind("SUPER + SHIFT + up", run("hyprctl dispatch resizeactive 0 -50"), { repeating = true })
bind("SUPER + SHIFT + down", run("hyprctl dispatch resizeactive 0 50"), { repeating = true })

-- ---------------------------------------------------------------------------
-- Workspaces
--------------------------------------------------------------------------------
for i = 1, 10 do
	local key = tostring(i % 10)
	bind("SUPER + " .. key, hl.dsp.focus({ workspace = tostring(i) }))
	bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = tostring(i) }))
end

bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- ---------------------------------------------------------------------------
-- Leiste / System
--------------------------------------------------------------------------------
bind("SUPER + R", run(rice("rice-waybar") .. " restart"))
bind("SUPER + H", run("pkill -SIGUSR1 waybar"))
bind("SUPER + SHIFT + W", run(rice("rice-wall") .. " --random"))
bind("SUPER + SHIFT + S", run(script("screenshot.sh") .. " region --edit"))
bind("SUPER + Print", run(script("screenshot.sh") .. " region"))

-- ---------------------------------------------------------------------------
-- Multimedia-Tasten
--------------------------------------------------------------------------------
bind("XF86AudioRaiseVolume", run(script("volume.sh") .. " --inc"), { repeating = true })
bind("XF86AudioLowerVolume", run(script("volume.sh") .. " --dec"), { repeating = true })
bind("XF86AudioMute", run(script("volume.sh") .. " --toggle"))
bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
bind("XF86MonBrightnessUp", run(script("brightness.sh") .. " --inc"), { repeating = true })
bind("XF86MonBrightnessDown", run(script("brightness.sh") .. " --dec"), { repeating = true })
bind("XF86AudioNext", run("playerctl next"), { locked = true })
bind("XF86AudioPrev", run("playerctl previous"), { locked = true })
bind("XF86AudioPlay", run("playerctl play-pause"), { locked = true })
bind("XF86AudioPause", run("playerctl play-pause"), { locked = true })
