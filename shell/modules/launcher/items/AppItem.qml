import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.components.effects
import qs.services
import qs.utils
import qs.modules.launcher.services

Item {
    id: root

    required property DesktopEntry modelData
    required property ScreenState screenState

    implicitHeight: Tokens.sizes.launcher.itemHeight

    anchors.left: parent?.left
    anchors.right: parent?.right

    StateLayer {
        id: stateLayer

        radius: Tokens.rounding.large
        acceptedButtons: Qt.LeftButton
        onClicked: {
            // Dock pediu para escolher um app para fixar
            if (root.screenState.launcherPickCallback) {
                root.screenState.launcherPickCallback(root.modelData);
                root.screenState.launcherPickCallback = undefined;
            } else {
                Apps.launch(root.modelData);
            }
            root.screenState.launcher = false;
        }
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        anchors.margins: Tokens.padding.small

        IconImage {
            id: icon

            asynchronous: false
            source: Quickshell.iconPath(root.modelData?.icon, "image-missing")
            implicitSize: Math.max(1, parent.height * 0.8)

            anchors.verticalCenter: parent.verticalCenter
        }

        Item {
            anchors.left: icon.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: favIcon.visible ? favIcon.left : hideIcon.visible ? hideIcon.left : parent.right
            anchors.rightMargin: favIcon.visible || hideIcon.visible ? Tokens.spacing.small : 0
            anchors.verticalCenter: icon.verticalCenter

            implicitHeight: name.implicitHeight + comment.implicitHeight

            StyledText {
                id: name

                width: parent.width
                text: root.modelData?.name ?? ""
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            StyledText {
                id: comment

                width: parent.width
                text: (root.modelData?.comment || root.modelData?.genericName || root.modelData?.name) ?? ""
                font: Tokens.font.body.small
                color: Colours.palette.m3outline
                elide: Text.ElideRight

                anchors.top: name.bottom
            }
        }

        IconButton {
            id: hideIcon

            readonly property bool hidden: Strings.testRegexList(GlobalConfig.launcher.hiddenApps, root.modelData?.id)

            // Olho só na Recentes (ocultar) e na Ocultos (mostrar de novo)
            visible: Apps.tab === "recentes" || Apps.tab === "ocultos"
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            type: IconButton.Text
            icon: hidden ? "visibility_off" : "visibility"
            label.fill: 0
            onClicked: {
                const appId = root.modelData?.id;
                if (!appId)
                    return;
                const hiddenApps = GlobalConfig.launcher.hiddenApps ? [...GlobalConfig.launcher.hiddenApps] : [];
                if (Strings.testRegexList(hiddenApps, appId)) {
                    const idx = hiddenApps.indexOf(appId);
                    if (idx !== -1)
                        hiddenApps.splice(idx, 1);
                } else {
                    hiddenApps.push(appId);
                }
                GlobalConfig.launcher.hiddenApps = hiddenApps;
            }
        }

        IconButton {
            id: favIcon

            readonly property bool favourite: Strings.testRegexList(GlobalConfig.launcher.favouriteApps, root.modelData?.id)

            visible: Apps.tab === "recentes"
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: hideIcon.left
            anchors.rightMargin: Tokens.spacing.small
            type: IconButton.Text
            icon: "favorite"
            label.fill: favourite ? 1 : 0
            inactiveOnColour: favourite ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            onClicked: {
                const appId = root.modelData?.id;
                if (!appId)
                    return;
                const favApps = GlobalConfig.launcher.favouriteApps ? [...GlobalConfig.launcher.favouriteApps] : [];
                if (Strings.testRegexList(favApps, appId)) {
                    const idx = favApps.indexOf(appId);
                    if (idx !== -1)
                        favApps.splice(idx, 1);
                } else {
                    favApps.push(appId);
                }
                GlobalConfig.launcher.favouriteApps = favApps;
            }
        }
    }
}
