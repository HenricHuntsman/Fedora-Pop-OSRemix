# ~/.profile — Fedora-Pop
export XDG_CURRENT_DESKTOP=GNOME
export QT_QPA_PLATFORMTHEME=gtk3

if [ -n "$BASH_VERSION" ]; then
    [ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
fi