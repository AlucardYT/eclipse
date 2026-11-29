pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.services
import ".."
import qs.i18n

ColumnLayout {
    id: root

    required property PopoutState popouts

    property bool _isSidebarOpen: popouts.sidebarOpen && popouts.isHorizontal && popouts.currentSection === "end"

    function refresh() {
        kb.refresh();
    }

    spacing: Tokens.spacing.medium
    implicitWidth: Math.max(Tokens.sizes.bar.kbLayoutWidth, _isSidebarOpen ? Tokens.sizes.sidebar.width - Tokens.padding.extraLargeIncreased : 0)

    Component.onCompleted: kb.start()

    KbLayoutModel {
        id: kb
    }

    PopoutHeader {
        text: Tr.tr("Keyboard layouts")
    }

    Surface {
        Layout.fillWidth: true
        implicitHeight: cardLayout.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        clip: true

        ColumnLayout {
            id: cardLayout

            width: parent.width - Tokens.padding.medium * 2
            x: Tokens.padding.medium
            y: Tokens.padding.medium
            spacing: Tokens.spacing.small

            ListView {
                id: list

                model: kb.visibleModel

                Layout.fillWidth: true

                clip: true
                interactive: true
                implicitHeight: Math.min(contentHeight, Tokens.sizes.bar.kbLayoutWidth)
                visible: kb.visibleModel.count > 0
                spacing: Tokens.spacing.small

                add: Transition {
                    Anim {
                        property: "opacity"
                        from: 0
                        to: 1
                        type: Anim.DefaultEffects
                    }
                    Anim {
                        property: "y"
                    }
                }
                remove: Transition {
                    Anim {
                        property: "opacity"
                        to: 0
                        type: Anim.FastEffects
                    }
                }
                move: Transition {
                    Anim {
                        property: "y"
                    }
                }
                displaced: Transition {
                    Anim {
                        property: "y"
                    }
                }

                delegate: Item {
                    id: kbDelegate

                    required property int layoutIndex
                    required property string label
                    readonly property bool isDisabled: layoutIndex > 3

                    width: list.width
                    height: rowText.implicitHeight + Tokens.padding.small * 2
                    ToolTip.visible: isDisabled && layer.containsMouse
                    ToolTip.text: Tr.tr("XKB limitation: maximum 4 layouts allowed")

                    StateLayer {
                        id: layer

                        onClicked: {
                            if (!kbDelegate.isDisabled)
                                kb.switchTo(kbDelegate.layoutIndex);
                        }

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        implicitHeight: parent.height
                        radius: Tokens.rounding.full
                        enabled: !kbDelegate.isDisabled
                    }

                    StyledText {
                        id: rowText

                        anchors.verticalCenter: layer.verticalCenter
                        anchors.left: layer.left
                        anchors.right: layer.right
                        anchors.leftMargin: Tokens.padding.small
                        anchors.rightMargin: Tokens.padding.small
                        text: kbDelegate.label
                        elide: Text.ElideRight
                        opacity: kbDelegate.isDisabled ? 0.4 : 1.0
                    }
                }
            }

            StyledRect {
                visible: kb.activeLabel.length > 0 && list.visible
                Layout.fillWidth: true
                implicitHeight: 1
                color: Colours.palette.m3outlineVariant
            }

            RowLayout {
                id: activeRow

                visible: kb.activeLabel.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: Tokens.padding.small
                Layout.rightMargin: Tokens.padding.small
                spacing: Tokens.spacing.small

                MaterialIcon {
                    text: "keyboard"
                    color: Colours.palette.m3primary
                }

                StyledText {
                    Layout.fillWidth: true
                    text: kb.activeLabel
                    elide: Text.ElideRight
                    font: Tokens.font.label.large
                    color: Colours.palette.m3primary
                }

                Connections {
                    function onActiveLabelChanged() {
                        if (!activeRow.visible)
                            return;
                        popIn.restart();
                    }

                    target: kb
                }

                SequentialAnimation {
                    id: popIn

                    ParallelAnimation {
                        Anim {
                            target: activeRow
                            property: "opacity"
                            to: 0
                            type: Anim.FastEffects
                        }
                        Anim {
                            target: activeRow
                            property: "scale"
                            to: 0.92
                            type: Anim.FastEffects
                        }
                    }

                    ParallelAnimation {
                        Anim {
                            target: activeRow
                            property: "opacity"
                            to: 1
                            type: Anim.DefaultEffects
                        }
                        Anim {
                            target: activeRow
                            property: "scale"
                            to: 1
                            type: Anim.FastSpatial
                        }
                    }
                }
            }
        }
    }
}
