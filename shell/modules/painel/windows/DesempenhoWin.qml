pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// Métricas do painel-daemon. O link existe só enquanto esta janela está visível
// (painel aberto ou janela fixada): fechou, o daemon para de amostrar.
ColumnLayout {
    id: root

    property var m: ({})
    property var history: []

    function gb(bytes: var): string {
        return bytes ? (bytes / 1073741824).toFixed(1) : "—";
    }

    function num(v: var, suffix: string): string {
        return v === null || v === undefined ? "—" : Math.round(v) + suffix;
    }

    spacing: Tokens.spacing.medium

    DaemonLink {
        id: link

        metrics: true
        onMetricsReceived: m => {
            root.m = m;
            const h = root.history.slice(-39);
            h.push(m.gpu ?? 0);
            root.history = h;
        }
    }

    StyledText {
        visible: !link.connected
        text: Tr.tr("painel-daemon não está rodando")
        color: Colours.palette.m3error
        font: Tokens.font.label.medium
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.large

        ColumnLayout {
            spacing: 0

            StyledText {
                text: root.num(root.m.gpu, "%")
                color: Colours.palette.m3primary
                font: Tokens.font.headline.medium
            }

            StyledText {
                text: Tr.tr("uso da GPU")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.small
            }
        }

        // histórico do uso da GPU (40 amostras), barras crescendo de baixo
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            Layout.minimumWidth: 40 * 4
            Layout.alignment: Qt.AlignBottom

            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: parent.height
                spacing: 1

                Repeater {
                    model: root.history

                    delegate: StyledRect {
                        required property real modelData

                        y: 44 - height
                        width: 3
                        height: Math.max(3, 44 * modelData / 100)
                        radius: 1.5
                        color: Colours.palette.m3primary
                    }
                }
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: Tokens.spacing.small
        rowSpacing: Tokens.spacing.small

        Stat {
            icon: "memory"
            label: Tr.tr("CPU")
            value: `${root.num(root.m.cpu, "%")} · ${root.num(root.m.cpuTemp, "°")}`
        }

        Stat {
            icon: "auto_awesome_motion"
            label: Tr.tr("GPU")
            value: `${root.num(root.m.gpuTemp, "°")} · ${root.num(root.m.gpuPower, " W")}`
        }

        Stat {
            icon: "memory_alt"
            label: Tr.tr("RAM")
            value: `${root.gb(root.m.ramUsed)} / ${root.gb(root.m.ramTotal)} GB`
        }

        Stat {
            icon: "developer_board"
            label: Tr.tr("VRAM")
            value: `${root.gb(root.m.vramUsed)} / ${root.gb(root.m.vramTotal)} GB`
        }
    }

    IconTextButton {
        Layout.fillWidth: true
        Layout.bottomMargin: 1
        icon: "tune"
        text: Tr.tr("Editar o HUD do MangoHud (FPS)")
        type: IconTextButton.Tonal
        onClicked: PainelConfig.setWin("mangohud", { open: true })
    }

    component Stat: StyledRect {
        id: stat

        property string icon
        property string label
        property string value

        Layout.fillWidth: true
        implicitWidth: statRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: statRow.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        color: Colours.layer(Colours.palette.m3surfaceContainer, 2)

        RowLayout {
            id: statRow

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: stat.icon
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.small
            }

            ColumnLayout {
                spacing: 0

                StyledText {
                    text: stat.label
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.small
                }

                StyledText {
                    text: stat.value
                    font: Tokens.font.mono.small
                }
            }
        }
    }
}
