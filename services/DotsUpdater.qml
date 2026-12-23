pragma Singleton

import qs
import QtQuick
import Quickshell

Singleton {
    id: root

    function runSystemUpdate() {
        Quickshell.execDetached([
            "kitty", "--hold",
            "fish", "-i", "-l", "-c",
            "if type -q yay; yay -Syu --combinedupgrade=false; else if type -q paru; paru -Syu; else; sudo pacman -Syu; end"
        ])
        Qt.callLater(() => GlobalStates.settingsOpen = false)
    }

    function runUpdateDots() {
        const updateScript = `
            set -e
            DIR="$HOME/.config/quickshell"

            rm -rf "$DIR/end4-jrrlu-tmp"
            git clone https://github.com/jrrlucenafilho/end4-jrrlu.git "$DIR/end4-jrrlu-tmp"

            rm -rf "$DIR/end4-jrrlu-old"
            [ -d "$DIR/end4-jrrlu" ] && mv "$DIR/end4-jrrlu" "$DIR/end4-jrrlu-old"
            mv "$DIR/end4-jrrlu-tmp" "$DIR/end4-jrrlu"

            killall qs 2>/dev/null || true
            sleep 0.5
            setsid qs -c end4-jrrlu >/tmp/qs.log 2>&1 < /dev/null &
            disown

            rm -rf "$DIR/end4-jrrlu-old"
        `

        Quickshell.execDetached(["kitty", "--hold", "bash", "-c", updateScript])
        Qt.callLater(() => GlobalStates.settingsOpen = false)
    }

    function runUpdateBaseEnd4() {
        const updateScript = `
            set -e
            DIR="$HOME/.cache/dots-hyprland"

            if [ -d "$DIR/.git" ]; then
                git -C "$DIR" pull --ff-only
            else
                rm -rf "$DIR"
                git clone https://github.com/end-4/dots-hyprland.git "$DIR"
            fi

            cd "$DIR"
            ./setup install
        `

        Quickshell.execDetached(["kitty", "--hold", "bash", "-c", updateScript])
        Qt.callLater(() => GlobalStates.settingsOpen = false)
    }
}
