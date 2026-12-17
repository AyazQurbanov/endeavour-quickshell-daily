pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    readonly property string activeTitle: {
        const title = Hyprland.activeToplevel && Hyprland.activeToplevel.title ? Hyprland.activeToplevel.title.trim() : "";
        return title.length > 0 ? title : Config.idleTitle;
    }

    readonly property var workspaceIds: {
        const labels = Config.workspaceLabels || ["I", "II", "III", "IV", "V", "VI"];
        const baseCount = Math.max(1, labels.length);
        const ids = [];
        for (let i = 1; i <= baseCount; i++)
            ids.push(i);

        const list = Hyprland.workspaces ? Hyprland.workspaces.values : [];
        const extras = [];
        for (let j = 0; j < list.length; j++) {
            const wid = list[j] ? list[j].id : 0;
            if (wid > baseCount && extras.indexOf(wid) === -1)
                extras.push(wid);
        }
        extras.sort(function(a, b) { return a - b; });
        return ids.concat(extras);
    }

    function isFocused(wsId) {
        return Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace !== undefined && Hyprland.focusedWorkspace.id === wsId;
    }

    function isOccupied(wsId) {
        const list = Hyprland.workspaces ? Hyprland.workspaces.values : [];
        for (let i = 0; i < list.length; i++) {
            const ws = list[i];
            if (ws && ws.id === wsId)
                return true;
        }
        return false;
    }

    function labelFor(wsId) {
        const labels = Config.workspaceLabels || [];
        if (wsId >= 1 && wsId <= labels.length)
            return String(labels[wsId - 1]);
        return toRoman(wsId);
    }

    function toRoman(num) {
        if (num <= 0 || num > 39)
            return String(num);
        const pairs = [
            [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]
        ];
        let remaining = Math.floor(num);
        let out = "";
        for (let i = 0; i < pairs.length; i++) {
            while (remaining >= pairs[i][0]) {
                out += pairs[i][1];
                remaining -= pairs[i][0];
            }
        }
        return out;
    }

    function focusWorkspace(wsId) {
        if (wsId > 0)
            Hyprland.dispatch("workspace " + wsId);
    }

    function stepWorkspace(delta) {
        if (delta > 0)
            Hyprland.dispatch("workspace e+1");
        else if (delta < 0)
            Hyprland.dispatch("workspace e-1");
    }
}
