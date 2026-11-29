pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse
import Eclipse.Services
Singleton {
    id: root

    property int requests: 0
    property bool gpu: false
    readonly property real cpuUsage: Cpu.percentage
    readonly property real cpuTemp: Cpu.temperature
    readonly property real memoryUsed: Memory.used
    readonly property real memoryTotal: Memory.total
    readonly property real memoryUsedPercentage: Memory.percentage
    readonly property real swapUsed: 0
    readonly property real swapTotal: 0
    readonly property real swapUsedPercentage: 0
    readonly property var disco: Storage.primaryDisk ?? null
    readonly property real diskUsed: (disco?.used ?? 0) * 1024
    readonly property real diskTotal: (disco?.total ?? 0) * 1024
    readonly property real diskUsedPercentage: disco?.perc ?? 0
    readonly property real gpuUsage: Gpu.percentage
    readonly property real gpuTemp: Gpu.temperature

    function requestMetric(which: string): void {
        requests++;
    }

    function requestGpuMonitoring(on: bool): void {
        if (on !== false)
            gpu = true;
    }

    ServiceRef {
        service: Cpu
    }

    ServiceRef {
        service: Memory
    }

    ServiceRef {
        service: root.gpu ? Gpu : null
    }

    ServiceRef {
        service: Storage
    }
}
