import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.containers
import qs.components.images
import qs.utils
import qs.services
import qs.modules.nexus.common
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Io
import Eclipse
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Discord Rich Presence")
    isSubPage: true

    function saveToken(token) {
        if (!token) {
            Quickshell.execDetached(["secret-tool", "clear", "service", "eclipse-shell", "account", "steamgriddb"]);
        } else {
            Quickshell.execDetached(["bash", "-c", "secret-tool store --label=\"Eclipse SteamGridDB Key\" service eclipse-shell account steamgriddb <<< \"$1\"", "--", token]);
        }
    }

    property Process readTokenProc: Process {
        id: readTokenProc
        command: ["secret-tool", "lookup", "service", "eclipse-shell", "account", "steamgriddb"]
        stdout: StdioCollector {
            onStreamFinished: {
                tokenInput.text = text.trim();
            }
        }
    }

    Component.onCompleted: readTokenProc.running = true

    ColumnLayout {
        id: layout
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Broadcast settings")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: Tr.tr("Enable rich presence")
            subtext: Tr.tr("Broadcast custom presence to Vesktop")
            checked: GlobalConfig.services.arpcEnabled
            onToggled: GlobalConfig.services.arpcEnabled = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Auto-detect Steam games")
            subtext: Tr.tr("Automatically broadcast running Steam games")
            checked: GlobalConfig.services.arpcSteamAutoDetect
            onToggled: GlobalConfig.services.arpcSteamAutoDetect = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            last: true
            text: Tr.tr("Broadcast Eclipse info")
            subtext: Tr.tr("Broadcast shell uptime and system info")
            checked: GlobalConfig.services.arpcEclipseInfo
            onToggled: GlobalConfig.services.arpcEclipseInfo = checked
        }

        SectionHeader {
            text: Tr.tr("SteamGridDB integration")
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: contentRow.implicitHeight + Tokens.padding.medium * 2

            ConnectedRect {
                id: bg
                anchors.fill: parent
                first: true
                last: true
            }

            RowLayout {
                id: contentRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Tokens.padding.largeIncreased
                anchors.rightMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                Column {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        text: Tr.tr("SteamGridDB API Key")
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        text: Tr.tr("Used to fetch game icons for Steam games")
                        font: Tokens.font.label.small
                        color: Colours.palette.m3outline
                        elide: Text.ElideRight
                    }
                }

                StyledTextField {
                    id: tokenInput
                    Layout.preferredWidth: Tokens.sizes.nexus.textFieldWidth
                    Layout.maximumWidth: contentRow.width / 2
                    Layout.alignment: Qt.AlignVCenter
                    placeholderText: Tr.tr("API key…")
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    onAccepted: root.saveToken(text)
                }

                IconButton {
                    icon: "save"
                    onClicked: root.saveToken(tokenInput.text)
                }

                IconButton {
                    icon: "close"
                    onClicked: {
                        tokenInput.text = ""
                        root.saveToken("")
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Target windows picker")
        }

        AutoEnableRow {
            Layout.fillWidth: true
            first: true
            icon: "touch_app"
            label: Tr.tr("Pick from running windows")
            status: Tr.tr("Select an open window to add to ARPC")
            onSelected: windowClass => {
                let list = Array.from(GlobalConfig.services.arpcTargetWindows);
                if (!list.includes(windowClass)) {
                    list.push(windowClass);
                    GlobalConfig.services.arpcTargetWindows = list;
                    GlobalConfig.save();
                }
            }
        }

        ItemList {
            id: targetList

            showList: true
            last: true
            placeholderIcon: "apps"
            placeholderText: Tr.tr("No target windows")
            model: GlobalConfig.services.arpcTargetWindows

            delegate: Item {
                id: targetListItem

                required property string modelData
                required property int index

                anchors.left: targetList.list.contentItem.left
                anchors.right: targetList.list.contentItem.right
                implicitHeight: targetListLayout.implicitHeight + Tokens.padding.medium * 2

                RowLayout {
                    id: targetListLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    IconImage {
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.5)
                        source: Quickshell.iconPath(targetListItem.modelData, "image-missing")
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: targetListItem.modelData
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: {
                            const list = Array.from(GlobalConfig.services.arpcTargetWindows);
                            list.splice(targetListItem.index, 1);
                            GlobalConfig.services.arpcTargetWindows = list;
                            GlobalConfig.save();
                        }
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Hidden Steam Games")
        }

        AutoEnableRow {
            Layout.fillWidth: true
            first: true
            icon: "visibility_off"
            label: Tr.tr("Hide a running Steam game")
            status: Tr.tr("Select an open Steam game to prevent it from broadcasting")
            onSelected: windowClass => {
                let appId = windowClass.replace("steam_app_", "");
                let list = Array.from(GlobalConfig.services.arpcSteamBlacklist);
                if (!list.includes(appId)) {
                    list.push(appId);
                    GlobalConfig.services.arpcSteamBlacklist = list;
                    GlobalConfig.save();
                }
            }
        }

        ItemList {
            id: blacklistList

            showList: true
            last: true
            placeholderIcon: "visibility"
            placeholderText: Tr.tr("No hidden games")
            model: GlobalConfig.services.arpcSteamBlacklist

            delegate: Item {
                id: blacklistListItem

                required property string modelData
                required property int index

                anchors.left: blacklistList.list.contentItem.left
                anchors.right: blacklistList.list.contentItem.right
                implicitHeight: blacklistListLayout.implicitHeight + Tokens.padding.medium * 2

                RowLayout {
                    id: blacklistListLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "block"
                        color: Colours.palette.m3error
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Steam App ID: %1").arg(blacklistListItem.modelData)
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: {
                            const list = Array.from(GlobalConfig.services.arpcSteamBlacklist);
                            list.splice(blacklistListItem.index, 1);
                            GlobalConfig.services.arpcSteamBlacklist = list;
                            GlobalConfig.save();
                        }
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Manual custom presence")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Enable manual override")
            subtext: Tr.tr("Force broadcast this custom presence and ignore all other apps")
            checked: GlobalConfig.services.arpcManualOverride
            onToggled: GlobalConfig.services.arpcManualOverride = checked
        }

        ConnectedRect {
            Layout.fillWidth: true
            implicitHeight: manualContent.implicitHeight + Tokens.padding.large * 2
            last: true

            ColumnLayout {
                id: manualContent
                anchors.fill: parent
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.medium

                StyledTextField {
                    id: manualAppName
                    Layout.fillWidth: true
                    placeholderText: Tr.tr("App/game name")
                    text: GlobalConfig.services.arpcAppName
                }

                StyledTextField {
                    id: manualDetails
                    Layout.fillWidth: true
                    placeholderText: Tr.tr("Details")
                    text: GlobalConfig.services.arpcDetails
                }

                StyledTextField {
                    id: manualState
                    Layout.fillWidth: true
                    placeholderText: Tr.tr("State")
                    text: GlobalConfig.services.arpcState
                }

                StyledTextField {
                    id: manualLargeImage
                    Layout.fillWidth: true
                    placeholderText: Tr.tr("Large image key/URL")
                    text: GlobalConfig.services.arpcLargeImage
                }

                StyledTextField {
                    id: manualSmallImage
                    Layout.fillWidth: true
                    placeholderText: Tr.tr("Small image key/URL")
                    text: GlobalConfig.services.arpcSmallImage
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: saveBtn.implicitHeight

                    IconTextButton {
                        id: saveBtn

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: Tr.tr("Save status")
                        icon: "save"
                        type: TextButton.Filled
                        onClicked: {
                            GlobalConfig.services.arpcAppName = manualAppName.text;
                            GlobalConfig.services.arpcDetails = manualDetails.text;
                            GlobalConfig.services.arpcState = manualState.text;
                            GlobalConfig.services.arpcLargeImage = manualLargeImage.text;
                            GlobalConfig.services.arpcSmallImage = manualSmallImage.text;
                            GlobalConfig.save();
                        }
                    }
                }
            }
        }
    }

    component AutoEnableRow: PopupRow {
        id: row

        readonly property int popupHeight: root.flickable.height - y + root.flickable.contentY - Tokens.padding.large - Tokens.padding.extraExtraLarge

        signal selected(windowClass: string)

        keepPopupAsChild: {
            if (root.nState.animatingContainer || root.opacity < 1)
                return true;

            let p = root.parent;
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

                        Connections {
                            target: Hyprland.toplevels
                            function onValuesChanged() {
                                list.updateModel();
                            }
                        }

                        function updateModel() {
                            let toplevels = [];
                            for (const toplevel of Hyprland.toplevels.values) {
                                if (toplevel.lastIpcObject) {
                                    toplevels.push(toplevel);
                                }
                            }
                            list.model = toplevels.sort((a, b) => (a.lastIpcObject?.title ?? "").localeCompare(b.lastIpcObject?.title ?? ""));
                        }

                        Component.onCompleted: updateModel()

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
                    }
                }
            }
        }
    }
}
