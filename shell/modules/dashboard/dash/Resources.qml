import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.services

Item {
    id: root

    anchors.top: parent.top
    anchors.bottom: parent.bottom

    implicitWidth: layout.implicitWidth + layout.anchors.margins * 2

    ServiceRef {
        service: root.visible ? Cpu : null // só com o painel aberto
    }

    ServiceRef {
        service: root.visible ? Memory : null // só com o painel aberto
    }

    ServiceRef {
        service: root.visible ? Storage : null // só com o painel aberto
    }

    ColumnLayout {
        id: layout

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: Tokens.padding.large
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

        Layout.fillHeight: true
        // o layout divide a altura por igual sem ler a altura natural (implicitSize: height
        // devolve a própria altura: tamanho que depende de si mesmo é receita de laço de layout)
        Layout.preferredHeight: 0
        implicitSize: height
        strokeWidth: Tokens.sizes.dashboard.resourceProgressThickness

        Behavior on clampedVal {
            Anim {}
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: res.icon
            fontStyle: Tokens.font.icon.large
            color: res.fgColour
        }
    }
}
