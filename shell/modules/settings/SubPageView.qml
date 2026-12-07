pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

Item {
    id: root

    readonly property string route: SettingsUi.stack.length > 0 ? SettingsUi.stack[SettingsUi.stack.length - 1].route : ""
    readonly property var found: Settings.findRoute(route)

    visible: route !== ""

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: wheel => wheel.accepted = true
    }

    RowLayout {
        id: header

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.extraLarge
        anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
        anchors.rightMargin: Tokens.padding.extraLarge * 2
        spacing: Tokens.spacing.large

        IconButton {
            icon: "arrow_back"
            type: IconButton.Tonal
            isRound: true
            onClicked: SettingsUi.pop()
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                Layout.fillWidth: true
                text: {
                    const path = [SettingsUi.category(root.found.category).label];
                    if (root.found.section)
                        path.push(Tr.tr(root.found.section.title));
                    return path.join("  ›  ");
                }
                font: Tokens.font.body.medium
                color: Colours.palette.m3onSurfaceVariant
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: body.item?.title ?? (root.found.page ? Tr.tr(root.found.page.title) : "")
                font.family: Tokens.font.headline.medium.family
                font.pointSize: Tokens.font.headline.medium.pointSize * 1.15
                elide: Text.ElideRight
            }
        }
    }

    StyledFlickable {
        id: flick

        anchors.top: header.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.large
        clip: true
        flickableDirection: Flickable.VerticalFlick
        contentHeight: holder.implicitHeight + Tokens.padding.extraLarge * 2

        ColumnLayout {
            id: holder

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
            anchors.rightMargin: Tokens.padding.extraLarge * 2

            Loader {
                id: body

                Layout.fillWidth: true
                Layout.maximumWidth: Tokens.sizes.nexus.maxContentWidth
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    onRouteChanged: load()
    Component.onCompleted: load()

    function load(): void {
        flick.contentY = 0;
        const target = Settings.findRoute(route);
        if (!target.page) {
            body.source = "";
            return;
        }
        body.setSource(Quickshell.shellPath(target.page.component), {
            nState: SettingsUi.nav(target.page.legacy?.[0] ?? target.section.legacy[0]),
            viewport: flick
        });
    }
}
