import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.services

CaelCard {
    id: root

    readonly property int ringSize: 80

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: ringSize + Tokens.padding.large * 2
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
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        Resource {
            icon: "memory"
            value: Cpu.percentage
        }

        Resource {
            icon: "memory_alt"
            value: Memory.percentage
            fgColour: Colours.palette.m3tertiary
        }

        Resource {
            icon: "hard_disk"
            value: Storage.percentage
            fgColour: Colours.palette.m3secondary
        }
    }

    component Resource: CircularProgress {
        id: res

        required property string icon

        implicitSize: root.ringSize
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
