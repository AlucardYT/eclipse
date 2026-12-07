pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.controls
import qs.modules.settings.common
import qs.services
import Quickshell
import Quickshell.Widgets
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Target windows")
    isSubPage: true

    function addTarget(value: string): void {
        if (!value)
            return;
        const list = Array.from(GlobalConfig.utilities.gameMode.autoEnableRegexes);
        if (!list.includes(value)) {
            list.push(value);
            GlobalConfig.utilities.gameMode.autoEnableRegexes = list;
            GlobalConfig.save();
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Add target window")
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: contentRow.implicitHeight + Tokens.padding.medium * 2
            z: 1

            ConnectedRect {
                anchors.fill: parent
                first: true
            }

            RowLayout {
                id: contentRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Tokens.padding.largeIncreased
                anchors.rightMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Custom regex")
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Add a custom class or regex pattern")
                        font: Tokens.font.label.small
                        color: Colours.palette.m3outline
                        elide: Text.ElideRight
                    }
                }

                StyledTextField {
                    id: customInput

                    Layout.preferredWidth: Tokens.sizes.nexus.textFieldWidth
                    Layout.maximumWidth: contentRow.width / 2
                    Layout.alignment: Qt.AlignVCenter
                    verticalPadding: Tokens.padding.small
                    placeholderText: "^steam_app_.*$"
                    onAccepted: {
                        root.addTarget(text);
                        text = "";
                    }
                }

                IconButton {
                    Layout.alignment: Qt.AlignVCenter
                    icon: "add"
                    type: IconButton.Tonal
                    onClicked: {
                        root.addTarget(customInput.text);
                        customInput.text = "";
                    }
                }
            }
        }

        WindowPickerRow {
            page: root
            Layout.fillWidth: true
            last: true
            icon: "touch_app"
            label: Tr.tr("Pick from running windows")
            status: Tr.tr("Select an open window to add it automatically")
            onSelected: windowClass => root.addTarget(windowClass)
        }

        SectionHeader {
            text: Tr.tr("Target window list")
        }

        ItemList {
            id: targetList

            showList: true
            first: true
            last: true
            placeholderIcon: "sports_esports"
            placeholderText: Tr.tr("No target windows")
            model: GlobalConfig.utilities.gameMode.autoEnableRegexes

            delegate: Item {
                id: delegateRect

                required property string modelData
                required property int index
                readonly property bool isRegex: modelData.startsWith("^") && modelData.endsWith("$")

                anchors.left: targetList.list.contentItem.left
                anchors.right: targetList.list.contentItem.right
                implicitHeight: itemLayout.implicitHeight + Tokens.padding.medium * 2

                RowLayout {
                    id: itemLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    IconImage {
                        visible: !delegateRect.isRegex
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.5)
                        source: delegateRect.isRegex ? "" : Quickshell.iconPath(delegateRect.modelData, "image-missing")
                    }

                    MaterialIcon {
                        visible: delegateRect.isRegex
                        text: "code"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: delegateRect.modelData
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: {
                            const list = Array.from(GlobalConfig.utilities.gameMode.autoEnableRegexes);
                            list.splice(delegateRect.index, 1);
                            GlobalConfig.utilities.gameMode.autoEnableRegexes = list;
                            GlobalConfig.save();
                        }
                    }
                }
            }
        }
    }
}
