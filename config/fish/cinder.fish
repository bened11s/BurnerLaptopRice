# Cinder // Terminal-Look (nur im Burner-Modus geladen)
#
# Wird von ~/.config/fish/config.fish nur gesourct, wenn die Flagdatei
# ~/.local/state/burner-rice/active existiert (rice-switch burner|main).
# Ersetzt das NOX-Startbanner durch den klassischen Arch-Begruessungsschirm:
# Arch-Logo links, Systeminfos rechts, Linux-Tage aus dem NOX-Daycounter.

function fish_greeting
    set -q CINDER_GREETING; or set -g CINDER_GREETING 1
    test $CINDER_GREETING = 1; or return

    set -l cfg $HOME/.local/share/burner-rice/config/fastfetch/config.jsonc
    if test -f $cfg; and type -q fastfetch
        fastfetch -c $cfg
    end
end
