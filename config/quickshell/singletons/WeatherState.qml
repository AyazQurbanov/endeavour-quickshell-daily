pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool loaded: false
    property bool loading: false
    property bool stale: false
    property string city: Config.city === "auto" ? "Locating..." : Config.city
    property string temperatureText: "--°" + Config.temperatureUnit
    property string condition: "Updating weather..."
    property string iconName: "partly-cloudy-day"

    readonly property url iconUrl: Config.iconUrl("weather/" + iconName + ".svg")

    function refresh(force) {
        if (weatherProc.running)
            return;
        root.loading = true;
        const args = [
            "python3",
            Config.scriptPath("fetch-weather.py"),
            "--city",
            Config.city,
            "--unit",
            Config.temperatureUnit,
            "--cache-ttl",
            String(Math.max(300, Config.weatherRefreshMinutes * 60 - 60))
        ];
        if (force)
            args.push("--force");
        weatherProc.command = args;
        weatherProc.running = true;
    }

    Process {
        id: weatherProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false;
                try {
                    const data = JSON.parse(this.text.trim());
                    if (data && data.ok) {
                        const temp = Number(data.temperature);
                        const sign = temp > 0 ? "+" : "";
                        root.temperatureText = sign + temp + "°" + (data.unit || Config.temperatureUnit);
                        root.city = data.city || Config.city;
                        root.condition = data.condition || "Clear";
                        root.iconName = data.icon || "partly-cloudy-day";
                        root.stale = Boolean(data.stale);
                        root.loaded = true;
                    } else if (data) {
                        root.city = data.city || Config.city;
                        if (!root.loaded) {
                            root.temperatureText = "--°" + Config.temperatureUnit;
                            root.condition = data.condition || "Weather unavailable";
                            root.iconName = data.icon || "cloudy";
                        } else {
                            root.stale = true;
                        }
                    }
                } catch (err) {
                    if (!root.loaded)
                        root.condition = "Weather unavailable";
                }
            }
        }
        onExited: (code, status) => {
            root.loading = false;
        }
    }

    Timer {
        id: debounceTimer
        interval: 400
        repeat: false
        onTriggered: root.refresh(true)
    }

    Timer {
        interval: Math.max(2, Config.weatherRefreshMinutes) * 60 * 1000
        repeat: true
        running: true
        onTriggered: root.refresh(false)
    }

    Connections {
        target: Config
        function onCityChanged() {
            debounceTimer.restart();
        }
        function onTemperatureUnitChanged() {
            debounceTimer.restart();
        }
    }

    Component.onCompleted: refresh(false)
}
