pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string username: Quickshell.env("USER") || Quickshell.env("LOGNAME") || "user"
    property string osName: "EndeavourOS"
    property string uptimeText: "up 0 minutes"
    property int cpuPercent: 0
    property int ramPercent: 0

    property double _prevIdle: 0
    property double _prevTotal: 0

    function _parseStats(raw) {
        const sections = raw.split("---SECTION---");
        if (sections.length >= 1) {
            const cpuLine = sections[0].trim();
            const parts = cpuLine.split(/\s+/);
            if (parts.length >= 5 && parts[0] === "cpu") {
                let total = 0;
                for (let i = 1; i < parts.length; i++) {
                    const val = Number(parts[i]);
                    if (!isNaN(val))
                        total += val;
                }
                const idle = (Number(parts[4]) || 0) + (Number(parts[5]) || 0);
                if (root._prevTotal > 0 && total > root._prevTotal) {
                    const diffTotal = total - root._prevTotal;
                    const diffIdle = idle - root._prevIdle;
                    const usage = ((diffTotal - diffIdle) / diffTotal) * 100.0;
                    root.cpuPercent = Math.max(0, Math.min(100, Math.round(usage)));
                }
                root._prevTotal = total;
                root._prevIdle = idle;
            }
        }

        if (sections.length >= 2) {
            const memLines = sections[1].trim().split("\n");
            let memTotal = 0;
            let memAvail = 0;
            for (let j = 0; j < memLines.length; j++) {
                const line = memLines[j].trim();
                const tokens = line.split(/\s+/);
                if (tokens.length >= 2) {
                    if (tokens[0] === "MemTotal:")
                        memTotal = Number(tokens[1]) || 0;
                    else if (tokens[0] === "MemAvailable:")
                        memAvail = Number(tokens[1]) || 0;
                }
            }
            if (memTotal > 0) {
                const usedPct = ((memTotal - memAvail) / memTotal) * 100.0;
                root.ramPercent = Math.max(0, Math.min(100, Math.round(usedPct)));
            }
        }

        if (sections.length >= 3) {
            const upTokens = sections[2].trim().split(/\s+/);
            const totalSec = Math.floor(Number(upTokens[0]) || 0);
            const days = Math.floor(totalSec / 86400);
            const hours = Math.floor((totalSec % 86400) / 3600);
            const mins = Math.floor((totalSec % 3600) / 60);
            const chunks = [];
            if (days > 0)
                chunks.push(days + (days === 1 ? " day" : " days"));
            if (hours > 0)
                chunks.push(hours + (hours === 1 ? " hour" : " hours"));
            if (mins > 0 || chunks.length === 0)
                chunks.push(mins + (mins === 1 ? " minute" : " minutes"));
            root.uptimeText = "up " + chunks.join(", ");
        }
    }

    Process {
        id: osProc
        command: ["sh", "-c", "cat /etc/os-release 2>/dev/null || true"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n");
                let pretty = "";
                let name = "";
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (line.startsWith("PRETTY_NAME="))
                        pretty = line.slice(12).replace(/^"|"$/g, "");
                    else if (line.startsWith("NAME="))
                        name = line.slice(5).replace(/^"|"$/g, "");
                }
                if (name.length > 0)
                    root.osName = name;
                else if (pretty.length > 0)
                    root.osName = pretty;
            }
        }
    }

    Process {
        id: statsProc
        command: [
            "sh",
            "-c",
            "head -n 1 /proc/stat; echo '---SECTION---'; awk '/^(MemTotal|MemAvailable):/ {print $1, $2}' /proc/meminfo; echo '---SECTION---'; cat /proc/uptime"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root._parseStats(this.text)
        }
    }

    Timer {
        interval: 2500
        repeat: true
        running: true
        onTriggered: {
            if (!statsProc.running)
                statsProc.running = true;
        }
    }
}
