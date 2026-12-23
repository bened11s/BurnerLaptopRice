-- Fenster- und Layer-Regeln (BurnerLaptopRice)

-- Video-Player: deckend, kein Blur
hl.window_rule({
	match = { class = "^(mpv|vlc)$" },
	no_blur = true,
	opacity = "1 1 override",
})

-- Einstellungs-/Systemdialoge schweben und sind leicht transparent
hl.window_rule({
	match = { class = "^(nm-applet|nm-connection-editor|blueman-manager|org.gnome.FileRoller)$" },
	float = true,
	opacity = "0.8 0.8 override",
})
hl.window_rule({
	match = { class = "^(org.gnome.DiskUtility|org.gnome.SystemMonitor)$" },
	float = true,
	opacity = "0.8 0.8 override",
})

-- Dateien und Editoren
hl.window_rule({ match = { class = "^(org.gnome.Nautilus|dolphin|nemo)$" }, opacity = "0.8 0.8 override" })
hl.window_rule({ match = { class = "^(gedit|org.gnome.TextEditor|mousepad)$" }, opacity = "0.9 0.9 override" })
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol|com.saivert.pwvucontrol|pwvucontrol)$" }, float = true, size = "50% 60%", opacity = "0.9 0.9 override" })
hl.window_rule({ match = { class = "^kitty$" }, opacity = "0.9 0.9 override" })
hl.window_rule({
	match = { class = "^de\\.benedikt\\.RiceSettings$" },
	float = true,
	size = "1180 860",
	center = true,
	no_blur = true,
	opacity = "1.0 1.0 override"
})

hl.window_rule({
	match = { class = "^de\\.benedikt\\.RiceWallhaven$" },
	float = true,
	size = "92% 88%",
	center = true,
	opacity = "1.0 1.0 override"
})

-- Cinder-Medienplayer (Terminal-Oberfläche in Textzeichen)
hl.window_rule({
	match = { class = "^rice-player$" },
	float = true,
	size = "1180 760",
	center = true,
	opacity = "0.97 0.96 override"
})

-- Chat und Musik
hl.window_rule({ match = { class = "^(discord|vesktop|org.telegram.desktop)$" }, opacity = "0.85 0.7 override" })
hl.window_rule({ match = { class = "^Spotify$" }, opacity = "0.8 0.6 override" })
hl.window_rule({ match = { class = "^zen$" }, opacity = "0.9 0.7 override" })

-- Maximieren-Wuensche der Apps ignorieren (Wayland-Workflow)
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Leere XWayland-Hilfsflaechen nicht fokussierbar
hl.window_rule({
	match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false },
	no_focus = true,
})

-- Speichern-/Datei-Dialoge
hl.window_rule({
	match = { title = "^(Save As|Save a File|Pick Files)$" },
	float = true,
	size = "50% 60%",
	center = true,
})
hl.window_rule({ match = { initial_title = "(Open Files)" }, float = true, size = "70% 60%" })

-- Float-Terminal (SUPER + SHIFT + Return)
hl.window_rule({ match = { class = "^kitty-float$" }, float = true, size = "800 550", center = true })

-- Layer: Leiste, Benachrichtigungen, Launcher
hl.layer_rule({ match = { namespace = "waybar" }, blur = true, ignore_alpha = 0.5 })
hl.layer_rule({ match = { namespace = "notifications" }, blur = true, ignore_alpha = 0.5, xray = false })
hl.layer_rule({ match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.5, animation = "popin 80%" })
hl.layer_rule({ match = { namespace = "logout_dialog" }, blur = true })
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "hyprpicker" }, animation = "fade" })
