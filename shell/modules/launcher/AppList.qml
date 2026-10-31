pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.launcher.items
import qs.modules.launcher.services

StyledListView {
    id: root

    required property SearchBar search
    required property ScreenState screenState

    property string displayText

    readonly property string requestedState: stateForText(search.text)
    readonly property string displayState: stateForText(displayText)

    function syncDisplayText(): void {
        if (screenState.launcher && requestedState === displayState)
            displayText = search.text;
    }

    function stateForText(text: string): string {
        const prefix = GlobalConfig.launcher.actionPrefix;
        if (text.startsWith(prefix)) {
            const actionPrefixes = ["calc", "scheme", "variant", "emoji", "clipboard", "windows"];
            for (const action of actionPrefixes)
                if (text.startsWith(`${prefix}${action} `))
                    return action;

            return "actions";
        }

        return "apps";
    }

    function resultsForText(text: string): var {
        switch (stateForText(text)) {
        case "actions":
            return Actions.query(text);
        case "calc":
            return [0];
        case "scheme":
            return Schemes.query(text);
        case "variant":
            return M3Variants.query(text);
        case "emoji": {
            const prefix = GlobalConfig.launcher.actionPrefix;
            const queryText = text.slice((prefix + "emoji ").length).toLowerCase();
            if (!queryText)
                return Emojis.getSortedItems();
            return Emojis.items.filter(function (item) {
                return item.name.toLowerCase().includes(queryText);
            });
        }
        case "clipboard": {
            const prefix = GlobalConfig.launcher.actionPrefix;
            const queryText = text.slice((prefix + "clipboard ").length).toLowerCase();
            if (!queryText)
                return Clipboard.getSortedItems();
            return Clipboard.items.filter(function (item) {
                return item.preview.toLowerCase().includes(queryText);
            });
        }
        case "windows":
            return Windows.items;
        default:
            return Apps.searchTab(text);
        }
    }

    model: ScriptModel {
        values: {
            Apps.tab; // reavalia ao trocar de aba
            return root.resultsForText(root.displayText);
        }
        onValuesChanged: {
            root.currentIndex = 0;
            if (root.favGridShown)
                Qt.callLater(root.positionViewAtBeginning);
        }
    }

    spacing: Tokens.spacing.small
    orientation: Qt.Vertical
    // Grade dos favoritos: só na aba Recentes, sem texto digitado
    readonly property bool favGridShown: state === "apps" && Apps.tab === "recentes" && !displayText.trim() && Apps.favourites.length > 0
    readonly property real favGridHeight: favGridShown && headerItem ? headerItem.implicitHeight : 0

    implicitHeight: favGridHeight + Math.max(0, (Tokens.sizes.launcher.itemHeight + spacing) * Math.min(Config.launcher.maxShown, count) - spacing)

    header: Component {
        Item {
            width: root.width
            implicitHeight: root.favGridShown ? favRow.height + (root.count > 0 ? Tokens.spacing.small : 0) : 0
            height: implicitHeight
            visible: root.favGridShown

            // Carrossel de favoritos: uma linha só de ícones, roda do mouse rola para o lado
            StyledListView {
                id: favRow

                width: parent.width
                height: 56
                orientation: ListView.Horizontal
                spacing: Tokens.spacing.small
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.favGridShown ? Apps.favourites : []

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: e => {
                        const d = e.angleDelta.y !== 0 ? e.angleDelta.y : e.angleDelta.x;
                        favRow.contentX = Math.max(favRow.originX, Math.min(favRow.originX + favRow.contentWidth - favRow.width, favRow.contentX - d));
                    }
                }

                delegate: Item {
                    id: tile

                    required property var modelData

                    width: 56
                    height: 56

                    StateLayer {
                        anchors.fill: parent
                        radius: Tokens.rounding.large
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            // Botão direito tira dos favoritos
                            if (mouse.button === Qt.RightButton) {
                                const id = tile.modelData?.id;
                                GlobalConfig.launcher.favouriteApps = (GlobalConfig.launcher.favouriteApps ?? []).filter(f => f !== id);
                                return;
                            }
                            if (root.screenState.launcherPickCallback) {
                                root.screenState.launcherPickCallback(tile.modelData);
                                root.screenState.launcherPickCallback = undefined;
                            } else {
                                Apps.launch(tile.modelData);
                            }
                            root.screenState.launcher = false;
                        }
                    }

                    IconImage {
                        source: Quickshell.iconPath(tile.modelData?.icon, "image-missing")
                        implicitSize: 40
                        anchors.centerIn: parent
                    }
                }
            }
        }
    }

    preferredHighlightBegin: 0
    preferredHighlightEnd: height
    // Com a grade de favoritos o ApplyRange rolaria o item 0 para o topo e esconderia a grade
    highlightRangeMode: favGridShown ? ListView.NoHighlightRange : ListView.ApplyRange

    onCurrentIndexChanged: {
        if (favGridShown) {
            if (currentIndex <= 0)
                positionViewAtBeginning();
            else
                positionViewAtIndex(currentIndex, ListView.Contain);
        }
    }

    onFavGridShownChanged: if (favGridShown) Qt.callLater(positionViewAtBeginning)

    highlightFollowsCurrentItem: false
    highlight: StyledRect {
        radius: Tokens.rounding.large
        color: Colours.palette.m3onSurface
        opacity: 0.08

        y: root.currentItem?.y ?? 0
        implicitWidth: root.width
        implicitHeight: root.currentItem?.implicitHeight ?? 0

        Behavior on y {
            Anim {}
        }
    }

    state: screenState.launcher ? requestedState : displayState

    onStateChanged: {
        if (state === "scheme" || state === "variant")
            Schemes.reload();
        if (state === "emoji")
            Emojis.reload();
        if (state === "clipboard")
            Clipboard.reload();
            
        if (state !== "scheme" && state !== "variant") {
            Colours.showPreview = false;
        }
    }

    onCurrentItemChanged: {
        if (state === "scheme" || state === "variant") {
            if (currentItem && currentItem.modelData)
                previewTimer.restart();
        }
    }

    Component.onDestruction: {
        Colours.showPreview = false;
    }

    Timer {
        id: previewTimer
        interval: 100
        onTriggered: {
            if (!root.currentItem || !root.currentItem.modelData) return;
            if (root.state === "scheme") {
                const schemeData = root.currentItem.modelData;
                Colours.load(JSON.stringify({ name: schemeData.name, flavour: schemeData.flavour, variant: Colours.variant, mode: Colours.light ? "light" : "dark", colours: schemeData.colours }), true);
                Colours.showPreview = true;
            } else if (root.state === "variant") {
                const variantData = root.currentItem.modelData;
                M3Variants.previewVariant(variantData.variant);
            }
        }
    }

    Component.onCompleted: displayText = search.text

    states: [
        State {
            name: "apps"

            PropertyChanges {
                root.delegate: appItem
            }
        },
        State {
            name: "actions"

            PropertyChanges {
                root.delegate: actionItem
            }
        },
        State {
            name: "calc"

            PropertyChanges {
                root.delegate: calcItem
            }
        },
        State {
            name: "scheme"

            PropertyChanges {
                root.delegate: schemeItem
            }
        },
        State {
            name: "variant"

            PropertyChanges {
                root.delegate: variantItem
            }
        },
        State {
            name: "emoji"

            PropertyChanges {
                root.delegate: emojiItem
            }
        },
        State {
            name: "clipboard"

            PropertyChanges {
                root.delegate: clipItem
            }
        },
        State {
            name: "windows"

            PropertyChanges {
                root.delegate: windowsItem
            }
        }
    ]

    transitions: Transition {
        SequentialAnimation {
            ParallelAnimation {
                Anim {
                    target: root
                    property: "opacity"
                    from: 1
                    to: 0
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardAccel
                }
                Anim {
                    target: root
                    property: "scale"
                    from: 1
                    to: 0.9
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardAccel
                }
            }
            PropertyAction {
                target: root
                property: "delegate"
                value: null
            }
            ScriptAction {
                script: root.displayText = root.search.text
            }
            PropertyAction {
                target: root
                property: "delegate"
            }
            ParallelAnimation {
                Anim {
                    target: root
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardDecel
                }
                Anim {
                    target: root
                    property: "scale"
                    from: 0.9
                    to: 1
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardDecel
                }
            }
            PropertyAction {
                targets: [root.add, root.remove]
                property: "enabled"
                value: true
            }
        }
    }

    StyledScrollBar.vertical: StyledScrollBar {
        flickable: root
    }

    add: Transition {
        enabled: !root.state

        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            from: 0
            to: 1
        }
    }

    remove: Transition {
        enabled: !root.state

        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            from: 1
            to: 0
        }
    }

    move: Transition {
        Anim {
            property: "y"
        }
        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            to: 1
        }
    }

    addDisplaced: Transition {
        Anim {
            property: "y"
            type: Anim.StandardSmall
        }
        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            to: 1
        }
    }

    displaced: Transition {
        Anim {
            property: "y"
        }
        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            to: 1
        }
    }

    Component {
        id: appItem

        AppItem {
            screenState: root.screenState
        }
    }

    Component {
        id: actionItem

        ActionItem {
            list: root
        }
    }

    Component {
        id: calcItem

        CalcItem {
            list: root
        }
    }

    Component {
        id: schemeItem

        SchemeItem {
            list: root
        }
    }

    Component {
        id: variantItem

        VariantItem {
            list: root
        }
    }

    Component {
        id: emojiItem

        EmojiItem {
            list: root
        }
    }

    Component {
        id: clipItem

        ClipItem {
            list: root
        }
    }

    Component {
        id: windowsItem

        WindowSwitcherItem {
            list: root
        }
    }

    Connections {
        function onTextChanged() {
            // ">games", ">jogos", ">az"… pula para a aba e limpa a busca
            const prefix = GlobalConfig.launcher.actionPrefix;
            const t = root.search.text;
            if (t.length > prefix.length && t.startsWith(prefix)) {
                const id = Apps.tabFromAlias(t.slice(prefix.length));
                if (id) {
                    Apps.tab = id;
                    root.search.text = "";
                    return;
                }
            }
            root.syncDisplayText();
        }

        target: root.search
    }

    Connections {
        function onLauncherChanged() {
            root.syncDisplayText();
        }

        target: root.screenState
    }
}
