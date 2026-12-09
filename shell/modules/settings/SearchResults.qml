pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services
import qs.i18n

StyledFlickable {
    id: root

    signal picked

    readonly property string eyebrow: SettingsUi.results.length === 1 ? Tr.tr("1 result") : Tr.tr("%1 results").arg(SettingsUi.results.length)
    readonly property string title: `“${SettingsUi.query.trim()}”`

    contentHeight: column.implicitHeight + Tokens.padding.extraLarge * 2
    flickableDirection: Flickable.VerticalFlick

    function keep(item: Item): void {
        const y = item.mapToItem(column, 0, 0).y + column.y;
        const pad = Tokens.padding.large;
        if (y - pad < contentY)
            contentY = Math.max(0, y - pad);
        else if (y + item.height + pad > contentY + height)
            contentY = Math.min(contentHeight - height, y + item.height + pad - height);
    }

    ColumnLayout {
        id: column

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.extraLarge
        anchors.topMargin: Tokens.padding.small
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        spacing: Tokens.spacing.small


        StyledText {
            visible: SettingsUi.results.length > 1
            text: Tr.tr("↑ ↓ to choose · Enter to open · Esc to clear")
            font: Tokens.font.label.medium
            color: Colours.palette.m3outline
        }

        StyledText {
            visible: SettingsUi.results.length === 0
            text: Tr.tr("Nothing here. Try another word, in Portuguese or English.")
            font: Tokens.font.body.large
            color: Colours.palette.m3onSurfaceVariant
        }

        Repeater {
            model: SettingsUi.results

            StyledRect {
                id: result

                required property var modelData
                required property int index

                readonly property var feature: Features.byId[modelData.feature]
                readonly property bool on: !modelData.feature || Features.on(modelData.feature)
                readonly property bool place: modelData.kind === "section" || modelData.kind === "text"

                readonly property bool lit: index === SettingsUi.hit

                onLitChanged: if (lit)
                    root.keep(result)

                Layout.fillWidth: true
                Layout.maximumWidth: 900
                implicitHeight: row.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large
                color: lit ? Qt.alpha(SettingsUi.accent, 0.16) : Colours.tPalette.m3surfaceContainer
                border.width: lit ? 2 : 0
                border.color: Qt.alpha(SettingsUi.accent, 0.6)

                StateLayer {
                    radius: result.radius
                    color: Colours.palette.m3onSurface
                    onClicked: {
                        SettingsUi.openResult(result.index);
                        root.picked();
                    }
                }

                RowLayout {
                    id: row

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.large

                    StyledRect {
                        implicitWidth: 40
                        implicitHeight: 40
                        radius: Tokens.rounding.medium
                        color: result.modelData.kind === "feature" ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHighest

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: result.modelData.kind === "feature" ? (result.feature?.icon ?? "extension") : result.place ? (result.modelData.icon ?? "tune") : "tune"
                            color: result.modelData.kind === "feature" ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            Layout.fillWidth: true
                            text: Tr.tr(result.modelData.label)
                            font: Tokens.font.body.large
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: {
                                const path = [SettingsUi.category(result.modelData.category).label];
                                if (result.modelData.kind === "setting") {
                                    const name = Tr.tr(result.feature?.name ?? "");
                                    if (name !== path[0])
                                        path.push(name);
                                    if (result.modelData.group)
                                        path.push(Tr.tr(result.modelData.group));
                                } else if (result.place) {
                                    if (result.modelData.group)
                                        path.push(Tr.tr(result.modelData.group));
                                    if (result.modelData.page)
                                        path.push(Tr.tr(result.modelData.page));
                                } else {
                                    path.push(Tr.tr("Module"));
                                }
                                return path.filter((x, i) => x && x !== path[i - 1]).join("  ›  ");
                            }
                            font: Tokens.font.body.small
                            color: Colours.palette.m3onSurfaceVariant
                            elide: Text.ElideRight
                        }
                    }

                    StyledText {
                        visible: !result.on
                        text: Tr.tr("module off")
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3outline
                    }

                    StyledText {
                        visible: result.modelData.kind === "setting" && result.on
                        text: {
                            const e = Settings.byId[result.modelData.id];
                            const v = Settings.get(result.modelData.id);
                            return e ? SettingsUi.format(e, v) : "";
                        }
                        font: Tokens.font.label.large
                        color: Colours.palette.m3primary
                    }

                    MaterialIcon {
                        text: "chevron_right"
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }
            }
        }
    }
}
