pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string distroId: "linux"
    readonly property var icones: ({
            arch: "arch-symbolic",
            cachyos: "cachyos-symbolic",
            debian: "debian-symbolic",
            endeavouros: "endeavouros-symbolic",
            fedora: "fedora-symbolic",
            gentoo: "gentoo-symbolic",
            manjaro: "manjaro-symbolic",
            linuxmint: "mint-symbolic",
            nixos: "nixos-symbolic",
            ubuntu: "ubuntu-symbolic"
        })
    readonly property string distroIcon: icones[distroId] ?? "linux-symbolic"

    FileView {
        path: "/etc/os-release"
        onLoaded: {
            const m = text().match(/^ID=["']?([^"'\n]+)/m);
            if (m)
                root.distroId = m[1];
        }
    }
}
