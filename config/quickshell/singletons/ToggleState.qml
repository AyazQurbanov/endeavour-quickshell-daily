pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool nightLight: false
    property bool dnd: false
    property bool caffeine: false
    property bool muted: false
    property int volume: 100

    function refreshAll() {
        if (!statusProc.running)
            statusProc.running = true;
    }

    function toggleNightLight() {
        const enable = !root.nightLight;
        root.nightLight = enable;
        const temp = String(Config.nightLightTemperature || 4500);
        if (enable)
            actionProc.command = ["sh", "-c", "pkill -x hyprsunset >/dev/null 2>&1 || true; setsid -f hyprsunset -t \"$1\" </dev/null >/dev/null 2>&1", "--", temp];
        else
            actionProc.command = ["sh", "-c", "pkill -x hyprsunset >/dev/null 2>&1 || true"];
        actionProc.running = false;
        actionProc.running = true;
        recheckTimer.restart();
    }

    function toggleDnd() {
        const enable = !root.dnd;
        root.dnd = enable;
        const flag = enable ? "1" : "0";
        const mode = enable ? "true" : "false";
        const makoCmd = enable ? "makoctl mode -a dnd" : "makoctl mode -r dnd";
        const swayncCmd = enable ? "swaync-client -dn" : "swaync-client -df";
        dndProc.command = [
            "sh",
            "-c",
            "mkdir -p \"$HOME/.cache/endeavour-quickshell-daily\" && printf '%s' \"$1\" > \"$HOME/.cache/endeavour-quickshell-daily/dnd\"; "
                + "if command -v dunstctl >/dev/null 2>&1; then dunstctl set-paused \"$2\" >/dev/null 2>&1 || true; fi; "
                + "if command -v makoctl >/dev/null 2>&1; then " + makoCmd + " >/dev/null 2>&1 || true; fi; "
                + "if command -v swaync-client >/dev/null 2>&1; then " + swayncCmd + " >/dev/null 2>&1 || true; fi",
            "--",
            flag,
            mode
        ];
        dndProc.running = false;
        dndProc.running = true;
    }

    function toggleCaffeine() {
        root.caffeine = !root.caffeine;
    }

    function toggleMute() {
        root.muted = !root.muted;
        muteProc.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        muteProc.running = false;
        muteProc.running = true;
        recheckTimer.restart();
    }

    function powerAction(kind) {
        if (kind === "lock")
            powerProc.command = ["sh", "-c", "pidof hyprlock >/dev/null || setsid -f hyprlock </dev/null >/dev/null 2>&1"];
        else if (kind === "suspend")
            powerProc.command = ["sh", "-c", "systemctl suspend"];
        else if (kind === "logout")
            powerProc.command = ["hyprctl", "dispatch", "exit"];
        else if (kind === "reboot")
            powerProc.command = ["systemctl", "reboot"];
        else if (kind === "shutdown")
            powerProc.command = ["systemctl", "poweroff"];
        else
            return;
        powerProc.running = false;
        powerProc.running = true;
    }

    function _runThemeScript(args) {
        const homeScript = Config.homeDir + "/.config/hypr/scripts/set-theme.sh";
        const repoScript = decodeURIComponent(Qt.resolvedUrl("../../hypr/scripts/set-theme.sh").toString().replace("file://", ""));
        themeProc.command = [
            "bash",
            "-c",
            "home=\"$1\"; repo=\"$2\"; shift 2; if [ -f \"$home\" ]; then exec bash \"$home\" \"$@\"; elif [ -f \"$repo\" ]; then exec bash \"$repo\" \"$@\"; fi",
            "--",
            homeScript,
            repoScript
        ].concat(args);
        themeProc.running = false;
        themeProc.running = true;
    }

    function setTheme(themeId) {
        if (!themeId || typeof themeId !== "string")
            return;
        Config.themeName = themeId;
        _runThemeScript([themeId]);
    }

    function cycleTheme(delta) {
        _runThemeScript([delta < 0 ? "--prev" : "--next"]);
    }

    function toggleThemeSyncWallpaper() {
        const next = !Config.themeSyncWallpaper;
        Config.themeSyncWallpaper = next;
        _runThemeScript(["--sync-wallpaper", next ? "on" : "off"]);
    }

    function openConfig() {
        const term = Config.terminal || "kitty";
        const ed = Config.editor || "";
        configProc.command = [
            "sh",
            "-c",
            "ed=\"$2\"; if [ -z \"$ed\" ]; then ed=\"${VISUAL:-${EDITOR:-nano}}\"; fi; "
                + "target=\"$HOME/.config/quickshell/config.local.json\"; "
                + "if [ ! -f \"$target\" ]; then target=\"$HOME/.config/quickshell/config.json\"; fi; "
                + "setsid -f \"$1\" -e \"$ed\" \"$target\" </dev/null >/dev/null 2>&1",
            "--",
            term,
            ed
        ];
        configProc.running = false;
        configProc.running = true;
    }

    Process {
        id: caffeineProc
        running: root.caffeine
        command: [
            "systemd-inhibit",
            "--what=idle",
            "--who=Quickshell",
            "--why=Caffeine mode",
            "--mode=block",
            "sleep",
            "infinity"
        ]
    }

    Process {
        id: statusProc
        command: [
            "sh",
            "-c",
            "pgrep -x hyprsunset >/dev/null 2>&1 && echo 1 || echo 0; "
                + "wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || echo 'Volume: 1.00'; "
                + "cat \"$HOME/.cache/endeavour-quickshell-daily/dnd\" 2>/dev/null || echo 0"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length >= 1)
                    root.nightLight = lines[0].trim() === "1";
                if (lines.length >= 2) {
                    const volLine = lines[1].trim();
                    root.muted = volLine.indexOf("MUTED") !== -1;
                    const match = volLine.match(/([0-9]+\.[0-9]+)/);
                    if (match)
                        root.volume = Math.max(0, Math.min(150, Math.round(Number(match[1]) * 100)));
                }
                if (lines.length >= 3)
                    root.dnd = lines[2].trim() === "1";
            }
        }
    }

    Process { id: actionProc }
    Process { id: dndProc }
    Process { id: muteProc }
    Process { id: powerProc }
    Process { id: configProc }
    Process { id: themeProc }

    Timer {
        id: recheckTimer
        interval: 400
        repeat: false
        onTriggered: root.refreshAll()
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: root.refreshAll()
    }
}
