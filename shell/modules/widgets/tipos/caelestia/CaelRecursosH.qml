import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.services

// Os anéis de CPU, memória e disco do dashboard, deitados (versão horizontal do Recursos).
Cartao {
    id: root

    readonly property int anel: 80

    implicitWidth: linha.implicitWidth + Tokens.padding.large * 2
    implicitHeight: anel + Tokens.padding.large * 2
    radius: Tokens.rounding.large

    ServiceRef {
        service: Cpu
    }

    ServiceRef {
        service: Memory
    }

    ServiceRef {
        service: Storage
    }

    RowLayout {
        id: linha

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        Recurso {
            icon: "memory"
            value: Cpu.percentage
        }

        Recurso {
            icon: "memory_alt"
            value: Memory.percentage
            fgColour: Colours.palette.m3tertiary
        }

        Recurso {
            icon: "hard_disk"
            value: Storage.percentage
            fgColour: Colours.palette.m3secondary
        }
    }

    component Recurso: CircularProgress {
        id: res

        required property string icon

        implicitSize: root.anel
        strokeWidth: Tokens.sizes.dashboard.resourceProgressThickness

        Behavior on clampedVal {
            Anim {}
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: res.icon
            font: Tokens.font.icon.large
            color: res.fgColour
        }
    }
}
