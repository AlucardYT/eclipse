pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Eclipse
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.containers
import qs.modules.settings.common
import qs.services
import qs.i18n

PopupRow {
    id: row

    required property PageBase page
    readonly property int popupHeight: page.flickable.height - y + page.flickable.contentY - Tokens.padding.large - Tokens.padding.extraExtraLarge

    signal selected(windowClass: string)

    keepPopupAsChild: {
        if (page.nState.animatingContainer || page.opacity < 1)
            return true;

        let p = page.parent;
        while (p && p.objectName !== "PageContainer")
            p = p.parent;
        return p?.opacity < 1;
    }
    popup.topMovement: Math.max(Tokens.sizes.nexus.minPopupHeight - popupHeight, Tokens.padding.large)

    Loader {
        anchors.centerIn: parent
        active: row.popup.animDriver > 0

        sourceComponent: Item {
            implicitWidth: Tokens.sizes.nexus.popupWidth
            implicitHeight: CUtils.clamp(row.popupHeight, Tokens.sizes.nexus.minPopupHeight, Tokens.sizes.nexus.maxPopupHeight)

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                VerticalFadeListView {
                    id: list

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    delegate: StateLayer {
                        id: windowItem

                        required property var modelData
                        required property int index

                        anchors.fill: undefined
                        anchors.left: list.contentItem.left
                        anchors.right: list.contentItem.right
                        implicitHeight: itemLayout.implicitHeight + itemLayout.anchors.margins * 2
                        radius: Tokens.rounding.small

                        onClicked: {
                            row.popup.open = false;
                            row.selected(modelData.lastIpcObject?.class ?? "");
                        }

                        RowLayout {
                            id: itemLayout

                            anchors.fill: parent
                            anchors.margins: Tokens.padding.medium
                            spacing: Tokens.spacing.medium

                            IconImage {
                                asynchronous: true
                                implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.8)
                                source: Quickshell.iconPath(windowItem.modelData.lastIpcObject?.class ?? "", "image-missing")
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                StyledText {
                                    Layout.fillWidth: true
                                    text: windowItem.modelData.lastIpcObject?.title ?? Tr.tr("Unknown")
                                    font: Tokens.font.body.small
                                    elide: Text.ElideRight
                                }

                                StyledText {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: windowItem.modelData.lastIpcObject?.class ?? ""
                                    color: Colours.palette.m3outline
                                    font: Tokens.font.label.small
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }

                    Component.onCompleted: updateModel()

                    function updateModel() {
                        let toplevels = [];
                        for (const toplevel of Hyprland.toplevels.values) {
                            if (toplevel.lastIpcObject) {
                                toplevels.push(toplevel);
                            }
                        }
                        list.model = toplevels.sort((a, b) => (a.lastIpcObject?.title ?? "").localeCompare(b.lastIpcObject?.title ?? ""));
                    }

                    Connections {
                        target: Hyprland.toplevels
                        function onValuesChanged() {
                            list.updateModel();
                        }
                    }
                }
            }
        }
    }
}
