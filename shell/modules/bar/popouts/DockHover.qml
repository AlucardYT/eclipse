import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Mpris
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.components.effects

RowLayout {
    id: root

    required property PopoutState popouts
    property var model: popouts.dockModel

    property MprisPlayer player: {
        if (!model)
            return null;
        return Players.list.find(p => p.identity.toLowerCase().includes(model.appClass.toLowerCase()) || (model.id && p.identity.toLowerCase().includes(model.id.toLowerCase().replace(".desktop", "")))) || null;
    }

    spacing: Tokens.spacing.medium

    Surface {
        visible: !root.model || !root.model.toplevels || root.model.toplevels.length === 0
        Layout.alignment: Qt.AlignTop
        radius: Tokens.rounding.medium
        clip: true
        implicitWidth: fallbackLayout.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: fallbackLayout.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: fallbackLayout

            anchors.centerIn: parent
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                TintedIcon {
                    tint: IconThemes.shellTint
                    colour: IconThemes.tintColour
                    saturation: IconThemes.shellSaturation
                    id: fallbackIcon

                    asynchronous: true
                    Layout.alignment: Qt.AlignVCenter
                    implicitSize: fallbackDetails.implicitHeight
                    source: model ? Icons.getAppIcon(model.iconName, "image-missing") : ""
                }

                ColumnLayout {
                    id: fallbackDetails

                    spacing: 0
                    Layout.fillWidth: true

                    StyledText {
                        Layout.fillWidth: true
                        text: model ? (model.entry ? model.entry.name : model.appClass) : ""
                        font.pointSize: Tokens.font.body.medium.pointSize
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    Repeater {
        model: root.model ? root.model.toplevels : []

        delegate: Surface {
            required property var modelData

            readonly property real windowRatio: (modelData.lastIpcObject && modelData.lastIpcObject.size[0] > 0) ? (modelData.lastIpcObject.size[1] / modelData.lastIpcObject.size[0]) : 0.75
            readonly property real targetWidth: Tokens.sizes.bar.windowPreviewSize
            readonly property real targetHeight: Math.max(50, Math.min(targetWidth * windowRatio, Tokens.sizes.bar.windowPreviewSize * 1.5))

            Layout.alignment: Qt.AlignTop
            radius: Tokens.rounding.medium
            clip: true
            implicitWidth: cardLayout.implicitWidth + Tokens.padding.medium * 2
            implicitHeight: cardLayout.implicitHeight + Tokens.padding.medium * 2

            ColumnLayout {
                id: cardLayout

                anchors.centerIn: parent
                spacing: Tokens.spacing.medium

                RowLayout {
                    Layout.fillWidth: true
                    Layout.maximumWidth: targetWidth

                    TintedIcon {
                        tint: IconThemes.shellTint
                        colour: IconThemes.tintColour
                        saturation: IconThemes.shellSaturation
                        asynchronous: true
                        Layout.alignment: Qt.AlignVCenter
                        implicitSize: titleText.implicitHeight
                        source: root.model ? Icons.getAppIcon(root.model.iconName, "image-missing") : ""
                    }

                    StyledText {
                        id: titleText

                        Layout.fillWidth: true
                        text: modelData.title || ""
                        color: Colours.palette.m3onSurfaceVariant
                        elide: Text.ElideRight
                    }

                    IconButton {
                        type: IconButton.Tonal
                        icon: "chevron_right"
                        font: Tokens.font.icon.small
                        onClicked: {
                            root.popouts.selectedClientAddress = modelData.address;
                            root.popouts.detachRequested("winfo");
                        }
                    }

                    IconButton {
                        type: IconButton.Tonal
                        icon: "close"
                        font: Tokens.font.icon.small
                        onClicked: {
                            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.window.close({ window = "address:0x${modelData.address}" })` : `closewindow address:0x${modelData.address}`);
                            root.popouts.hasCurrent = false;
                        }
                    }
                }

                Item {
                    Layout.preferredWidth: targetWidth
                    Layout.preferredHeight: targetHeight

                    StateLayer {
                        radius: Tokens.rounding.small

                        onClicked: {
                            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ window = "address:0x${modelData.address}" })` : `focuswindow address:0x${modelData.address}`);
                            root.popouts.hasCurrent = false;
                        }

                        ClippingWrapperRectangle {
                            anchors.fill: parent
                            color: "transparent"
                            radius: Tokens.rounding.small

                            SafeScreencopy {
                                captureSource: {
                                    if (!modelData || !modelData.wayland) return null; // qmllint disable unresolved-type
                                    const ipc = modelData.lastIpcObject;
                                    if (ipc) {
                                        if (ipc.mapped === false || ipc.hidden) return null;
                                        if (ipc.size && (ipc.size[0] <= 0 || ipc.size[1] <= 0)) return null;
                                    }
                                    return modelData.wayland;
                                }
                                live: visible
                                constraintSize.width: targetWidth
                                constraintSize.height: targetHeight
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Tokens.spacing.medium
                    visible: !!root.player

                    IconButton {
                        type: IconButton.Text
                        icon: "skip_previous"
                        visible: root.player ? root.player.canGoPrevious : false
                        onClicked: root.player.previous()
                    }

                    IconButton {
                        type: IconButton.Text
                        icon: (root.player && root.player.isPlaying) ? "pause" : "play_arrow"
                        visible: root.player ? root.player.canTogglePlaying : false
                        onClicked: root.player.togglePlaying()
                    }

                    IconButton {
                        type: IconButton.Text
                        icon: "skip_next"
                        visible: root.player ? root.player.canGoNext : false
                        onClicked: root.player.next()
                    }
                }
            }
        }
    }
}
