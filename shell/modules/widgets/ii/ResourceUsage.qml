pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse
import Eclipse.Services
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// CPU, memória, disco e GPU do plugin do Eclipse. Como no ii, CPU, memória e disco medem
// enquanto existir algum widget de recursos (este singleton só nasce quando um deles usa);
// a GPU só depois de requestGpuMonitoring(true). Os serviços do Eclipse já dão 0–1 (não dividir por 100).
Singleton {
    id: root

    property int pedidos: 0
    property bool gpu: false
    readonly property real cpuUsage: Cpu.percentage
    readonly property real cpuTemp: Cpu.temperature
    readonly property real memoryUsed: Memory.used // KiB, como no ii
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

    function requestMetric(qual: string): void {
        pedidos++;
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
