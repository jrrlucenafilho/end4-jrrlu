pragma Singleton

import QtQuick
import Quickshell
import qs.modules.common.models.hyprland

Singleton {
    id: root

    property int selectedIndex: 0
    property alias monitors: monitorConfig.monitors

    readonly property var monitor: monitorConfig.monitors[selectedIndex] ?? ({})
    readonly property int monitorCount: monitorConfig.monitors.length

    MonitorConfigOption { id: monitorConfig }

    function selectMonitor(index) {
        if (index >= 0 && index < root.monitorCount) root.selectedIndex = index;
    }

    function updateMonitor(index, changes) {
        monitorConfig.updateMonitor(index, changes);
    }

    function applyMonitor(monitor) {
        monitorConfig.applyMonitor(monitor);
    }

    function applyMonitors(monitors) {
        monitorConfig.applyMonitors(monitors);
    }

    function applyAndSave(index) {
        monitorConfig.applyAndSave(index);
    }

    function save(index) {
        monitorConfig.save(index);
    }

    function saveMany(indices) {
        monitorConfig.saveMany(indices);
    }

    function saveHdr(index) {
        monitorConfig.saveHdr(index);
    }

    function logicalWidth(monitor) {
        return monitorConfig.logicalWidth(monitor);
    }

    function logicalHeight(monitor) {
        return monitorConfig.logicalHeight(monitor);
    }
}
