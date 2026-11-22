pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n
import qs.modules.utilities.cards as Cards
import qs.modules.bar.popouts as BarPopouts

// Parte de cima da barra lateral (estilo ii), num cartão só: sliders de
// brilho/volume, blocos (rede, saída, entrada, manter acordado) e os atalhos.
StyledRect {
    id: root

    required property ScreenState screenState
    property var popouts

    readonly property var monitor: Brightness.getMonitorForScreen(QsWindow.window?.screen ?? null)

    implicitHeight: layout.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainerLow

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.medium
        spacing: Tokens.spacing.small

        // ---------- sliders ----------
        PillSlider {
            Layout.fillWidth: true
            visible: !!root.monitor
            icon: "light_mode"
            value: root.monitor?.brightness ?? 0
            onMoved: root.monitor?.setBrightness(value)
        }

        PillSlider {
            Layout.fillWidth: true
            icon: Audio.muted ? "volume_off" : Audio.volume < 0.4 ? "volume_down" : "volume_up"
            to: 1.5
            value: Audio.volume
            onMoved: Audio.setVolume(value)
            onIconClicked: if (Audio.sink?.audio)
                Audio.sink.audio.muted = !Audio.sink.audio.muted
        }

        // ---------- blocos ----------
        GridLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.extraSmall
            columns: 2
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Tile {
                icon: Nmcli.activeEthernet ? "lan" : Nmcli.active ? "wifi" : "signal_disconnected"
                title: Nmcli.isConnected || Nmcli.activeEthernet ? Tr.tr("Internet") : Tr.tr("Sem conexão")
                subtitle: Nmcli.activeEthernet?.iface ?? Nmcli.active?.ssid ?? Nmcli.activeInterface ?? ""
                checked: Nmcli.isConnected || !!Nmcli.activeEthernet
                onClicked: Quickshell.execDetached(["nm-connection-editor"])
            }

            Tile {
                icon: "coffee"
                title: Tr.tr("Manter acordado")
                subtitle: IdleInhibitor.enabled ? Tr.tr("Desde %1").arg(Qt.formatTime(IdleInhibitor.enabledSince, "hh:mm")) : Tr.tr("Desligado")
                checked: IdleInhibitor.enabled
                onClicked: IdleInhibitor.enabled = !IdleInhibitor.enabled
            }

            Tile {
                icon: Audio.muted ? "headset_off" : "headphones"
                title: Tr.tr("Saída")
                subtitle: Audio.muted ? Tr.tr("Mudo") : (Audio.sink?.description || Audio.sink?.nickname || Tr.tr("Nenhuma"))
                checked: !Audio.muted
                onClicked: if (Audio.sink?.audio)
                    Audio.sink.audio.muted = !Audio.sink.audio.muted
                onWheel: d => Audio.setVolume(Math.max(0, Math.min(1.5, Audio.volume + d * 0.05)))
            }

            Tile {
                icon: Audio.sourceMuted ? "mic_off" : "mic"
                title: Tr.tr("Microfone")
                subtitle: Audio.sourceMuted ? Tr.tr("Mudo") : `${Math.round(Audio.sourceVolume * 100)}% · ${Audio.source?.description || Audio.source?.nickname || ""}`
                checked: !Audio.sourceMuted
                onClicked: if (Audio.source?.audio)
                    Audio.source.audio.muted = !Audio.source.audio.muted
                onWheel: d => Audio.setSourceVolume(Math.max(0, Math.min(1.5, Audio.sourceVolume + d * 0.05)))
            }
        }

        // ---------- atalhos rápidos ----------
        Cards.Toggles {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.extraSmall
            embedded: true
            screenState: root.screenState
            popouts: root.popouts
        }
    }

    component PillSlider: T.Slider {
        id: slider

        property string icon
        signal iconClicked

        from: 0
        to: 1
        implicitHeight: 40
        live: true

        background: StyledRect {
            radius: Tokens.rounding.full
            color: Colours.tPalette.m3surfaceContainer

            StyledRect {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: Math.max(parent.height, slider.visualPosition * parent.width)
                radius: Tokens.rounding.full
                color: Colours.palette.m3primaryContainer
            }
        }

        handle: Item {}

        MaterialIcon {
            anchors.left: parent.left
            anchors.leftMargin: Tokens.padding.large - 2
            anchors.verticalCenter: parent.verticalCenter
            text: slider.icon
            color: Colours.palette.m3onPrimaryContainer
            fontStyle: Tokens.font.icon.small

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: slider.iconClicked()
            }
        }

        StyledText {
            anchors.right: parent.right
            anchors.rightMargin: Tokens.padding.large
            anchors.verticalCenter: parent.verticalCenter
            text: `${Math.round(slider.value * 100)}%`
            color: slider.visualPosition * slider.width > slider.width - width - Tokens.padding.large * 2 ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }

        WheelHandler {
            onWheel: e => {
                slider.value = Math.max(slider.from, Math.min(slider.to, slider.value + (e.angleDelta.y > 0 ? 0.05 : -0.05)));
                slider.moved();
            }
        }
    }

    component Tile: StyledRect {
        id: tile

        property string icon
        property string title
        property string subtitle
        property bool checked
        signal clicked
        signal wheel(real delta)

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 60
        radius: Tokens.rounding.large
        color: checked ? Colours.palette.m3primaryContainer : Colours.tPalette.m3surfaceContainer

        StateLayer {
            radius: tile.radius
            color: tile.checked ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
            onClicked: tile.clicked()
        }

        WheelHandler {
            onWheel: e => tile.wheel(e.angleDelta.y > 0 ? 1 : -1)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.large
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: tile.icon
                color: tile.checked ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.medium
                fill: tile.checked ? 1 : 0
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: tile.title
                    color: tile.checked ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                    font: Tokens.font.label.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: tile.subtitle
                    color: tile.checked ? Qt.alpha(Colours.palette.m3onPrimaryContainer, 0.75) : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }
        }
    }
}
