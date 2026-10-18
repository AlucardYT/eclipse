pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n

Item {
    id: root

    required property var content
    required property ScreenState screenState
    required property var panels
    required property real maxHeight
    required property SearchBar search
    required property int padding
    required property int rounding

    readonly property bool showWallpapers: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}wallpaper `) || search.text === `${GlobalConfig.launcher.actionPrefix}wallpaper`
    onShowWallpapersChanged: {
        if (showWallpapers) {
            for (let category of Wallpapers.categories) {
                let walls = Wallpapers.grouped[category] || [];
                let cur = walls.find(w => w.path === Wallpapers.actualCurrent);
                if (cur) {
                    currentWallpaperTab = category;
                    currentColor = category === "Main" ? Wallpapers.colorFolderFor(cur) : "";
                    break;
                }
            }
        }
    }
    readonly property bool showWindowSwitcher: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}windows `) || search.text === `${GlobalConfig.launcher.actionPrefix}windows`
    readonly property bool showKeybinds: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}keybinds `) || search.text === `${GlobalConfig.launcher.actionPrefix}keybinds`
    readonly property bool showAnimations: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}animations `) || search.text === `${GlobalConfig.launcher.actionPrefix}animations`
    readonly property var currentList: showWallpapers ? wallpaperList.item : (showWindowSwitcher ? windowSwitcherList.item : (showAnimations ? animationsList.item : (showKeybinds ? keybindsList.item : appList.item)))

    property string currentWallpaperTab: "Main"
    property string currentColor: ""

    // Nomes que a busca entende como cor (pasta em minúsculas → apelidos sem acento)
    readonly property var colorAliases: ({
        "black and white": ["preto e branco", "preto", "branco", "cinza", "black and white", "black", "white", "gray", "grey", "bw", "pb"],
        "blue": ["azul", "blue"],
        "orange": ["laranja", "orange"],
        "red": ["vermelho", "red"],
        "green": ["verde", "green"],
        "pink": ["rosa", "pink"],
        "purple": ["roxo", "lilas", "violeta", "purple"],
        "yellow": ["amarelo", "yellow"]
    })

    // Texto digitado depois de ">wallpaper " (ex.: "azul")
    readonly property string wallpaperQuery: showWallpapers ? search.text.split(" ").slice(1).join(" ").trim() : ""
    // Pasta de cor que a busca escolheu ("" se o texto não for uma cor)
    readonly property string searchColor: {
        const q = wallpaperQuery.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
        if (q.length < 2)
            return "";
        for (const folder of Wallpapers.colorFolders) {
            const aliases = colorAliases[folder.toLowerCase()] ?? [folder.toLowerCase()];
            if (aliases.some(a => a.startsWith(q)))
                return folder;
        }
        return "";
    }
    // Cor efetiva: a da busca tem prioridade sobre a bolinha clicada
    readonly property string activeColor: currentWallpaperTab === "Main" ? (searchColor || currentColor) : ""
    // Buscar uma cor leva pra aba Main (os do Wallpaper Engine não têm pasta de cor)
    onSearchColorChanged: {
        if (searchColor)
            currentWallpaperTab = "Main";
    }

    // Cor de cada bolinha (nome da pasta em minúsculas); pasta desconhecida fica cinza
    readonly property var colorSwatches: ({
        "black and white": "bw",
        "blue": "#3b82f6",
        "orange": "#f97316",
        "red": "#ef4444",
        "green": "#22c55e",
        "pink": "#ec4899",
        "purple": "#a855f7",
        "yellow": "#eab308"
    })

    readonly property var wallpaperTabs: {
        const res = [];
        for (let dir of Wallpapers.categories) {
            res.push({ id: dir, text: dir });
        }
        return res;
    }
    property string animState: showAnimations ? "animations" : (showWindowSwitcher ? "windowSwitcher" : (showKeybinds ? "keybinds" : (showWallpapers ? "wallpapers" : "apps")))

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom

    width: implicitWidth
    height: implicitHeight

    clip: true
    state: animState

    Behavior on animState {
        SequentialAnimation {
            Anim {
                target: root
                property: "opacity"
                from: 1
                to: 0
                type: Anim.DefaultEffects
            }
            PropertyAction {}
            Anim {
                target: root
                property: "opacity"
                from: 0
                to: 1
                type: Anim.DefaultEffects
            }
        }
    }

    onStateChanged: {
        if (state === "keybinds") {
            keybindsList.active = true;
        } else {
            keybindsList.active = false;
        }
        if (state === "animations") {
            animationsList.active = true;
        } else {
            animationsList.active = false;
        }
    }

    states: [
        State {
            name: "apps"

            PropertyChanges {
                target: root
                implicitWidth: root.Tokens.sizes.launcher.itemWidth
                implicitHeight: Math.min(root.maxHeight, appList.implicitHeight > 0 ? appList.implicitHeight : empty.implicitHeight)
            }
            PropertyChanges {
                target: appList
                active: true
            }

        },
        State {
            name: "wallpapers"

            PropertyChanges {
                target: root
                implicitWidth: Math.max(root.Tokens.sizes.launcher.itemWidth * 1.2, wallpaperList.implicitWidth)
                implicitHeight: root.Tokens.sizes.launcher.wallpaperHeight + 56 + wallpaperExtras.implicitHeight + Tokens.spacing.small
            }
            PropertyChanges {
                target: wallpaperList
                active: true
            }
        },
        State {
            name: "windowSwitcher"

            PropertyChanges {
                target: root
                implicitWidth: Math.max(root.Tokens.sizes.launcher.itemWidth * 1.2, windowSwitcherList.implicitWidth)
                implicitHeight: root.Tokens.sizes.launcher.windowSwitcherHeight
            }
            PropertyChanges {
                target: windowSwitcherList
                active: true
            }
        },
        State {
            name: "keybinds"

            PropertyChanges {
                target: root
                implicitWidth: root.Tokens.sizes.launcher.itemWidth
                implicitHeight: Math.min(root.maxHeight, root.Tokens.sizes.launcher.itemHeight * 7)
            }
            PropertyChanges {
                target: keybindsList
                active: true
            }

        },
        State {
            name: "animations"

            PropertyChanges {
                target: root
                implicitWidth: root.Tokens.sizes.launcher.itemWidth
                implicitHeight: Math.min(root.maxHeight, root.Tokens.sizes.launcher.itemHeight * 7)
            }
            PropertyChanges {
                target: animationsList
                active: true
            }

        }
    ]

    Timer {
        id: keybindsTimer

        interval: 50
        onTriggered: {
            if (state === "keybinds" && keybindsList.item) {
                keybindsList.item.refreshModel();
            }
        }
    }

    Loader {
        id: appList

        active: false
        visible: active

        anchors.fill: parent

        sourceComponent: AppList {
            objectName: "launcherAppList"

            search: root.search
            screenState: root.screenState
        }
    }

    Loader {
        id: wallpaperList

        asynchronous: true
        active: false
        visible: active

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        height: root.Tokens.sizes.launcher.wallpaperHeight

        sourceComponent: WallpaperList {
            objectName: "launcherWallpaperList"

            search: root.search
            screenState: root.screenState
            panels: root.panels
            content: root.content
            contentList: root
        }
    }

    Item {
        id: wallpaperTabsWrapper

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: wallpaperExtras.top
        anchors.bottomMargin: Tokens.spacing.small
        implicitWidth: Math.min(parent.width - Tokens.padding.large * 2, tabsRow.implicitWidth)
        implicitHeight: tabsRow.implicitHeight + indicator.implicitHeight + 5

        visible: root.state === "wallpapers"

        Flickable {
            id: tabsFlickable
            anchors.fill: parent
            contentWidth: tabsRow.implicitWidth
            contentHeight: parent.height
            flickableDirection: Flickable.HorizontalFlick
            clip: true
            
            ScrollBar.horizontal: StyledScrollBar {
                flickable: tabsFlickable
                active: tabsFlickable.moving || tabsFlickable.dragging
            }

            Row {
                id: tabsRow
                spacing: Tokens.spacing.large

                Repeater {
                    id: tabsRepeater
                    model: root.wallpaperTabs

                    delegate: Item {
                        id: tab
                        required property var modelData
                        required property int index

                        readonly property bool current: root.currentWallpaperTab === tab.modelData.id

                        implicitWidth: label.implicitWidth + Tokens.padding.medium * 2
                        implicitHeight: label.implicitHeight + Tokens.padding.small * 2

                        CustomMouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            function onWheel(event: WheelEvent): void {
                                let idx = root.wallpaperTabs.findIndex(t => t.id === root.currentWallpaperTab);
                                if (event.angleDelta.y < 0 || event.angleDelta.x < 0)
                                    idx = Math.min(idx + 1, root.wallpaperTabs.length - 1);
                                else if (event.angleDelta.y > 0 || event.angleDelta.x > 0)
                                    idx = Math.max(idx - 1, 0);
                                
                                root.currentWallpaperTab = root.wallpaperTabs[idx].id;
                            }

                            StateLayer {
                                anchors.fill: parent
                                radius: Tokens.rounding.medium
                                color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                onClicked: root.currentWallpaperTab = tab.modelData.id
                            }
                        }

                        StyledText {
                            id: label
                            anchors.centerIn: parent
                            text: tab.modelData.text
                            color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.large
                        }
                    }
                }
            }

            Item {
                id: indicator

                anchors.top: tabsRow.bottom
                anchors.topMargin: 5

                property int currentIndex: Math.max(0, root.wallpaperTabs.findIndex(t => t.id === root.currentWallpaperTab))
                property Item currentTab: tabsRepeater.count > 0 ? tabsRepeater.itemAt(currentIndex) : null

                implicitWidth: currentTab ? currentTab.implicitWidth : 0
                implicitHeight: 3
                x: currentTab ? tabsRow.x + currentTab.x : 0

                onCurrentIndexChanged: {
                    if (currentTab) {
                        const targetX = currentTab.x;
                        const targetWidth = currentTab.implicitWidth;
                        if (targetX < tabsFlickable.contentX)
                            tabsFlickable.contentX = targetX;
                        else if (targetX + targetWidth > tabsFlickable.contentX + tabsFlickable.width)
                            tabsFlickable.contentX = targetX + targetWidth - tabsFlickable.width;
                    }
                }

                clip: true

                StyledRect {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    implicitHeight: parent.implicitHeight * 2
                    color: Colours.palette.m3primary
                    radius: Tokens.rounding.full
                }

                Behavior on x {
                    Anim {}
                }
                Behavior on implicitWidth {
                    Anim {}
                }
            }
        }
    }

    // Embaixo das abas: bolinhas de cor (Main) ou botão da Oficina (Wallpaper Engine)
    Item {
        id: wallpaperExtras

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Tokens.padding.medium
        implicitWidth: root.currentWallpaperTab === "Main" ? colorDots.implicitWidth : oficinaBtn.implicitWidth
        implicitHeight: 36

        visible: root.state === "wallpapers"

        Row {
            id: colorDots

            anchors.centerIn: parent
            spacing: Tokens.spacing.medium
            visible: root.currentWallpaperTab === "Main"

            Repeater {
                model: [""].concat(Wallpapers.colorFolders)

                delegate: Item {
                    id: dot

                    required property string modelData

                    readonly property bool current: root.activeColor === modelData
                    readonly property string swatch: modelData === "" ? "all" : (root.colorSwatches[modelData.toLowerCase()] ?? "#9ca3af")

                    implicitWidth: 30
                    implicitHeight: 30

                    // anel da selecionada
                    StyledRect {
                        anchors.fill: parent
                        radius: Tokens.rounding.full
                        color: "transparent"
                        border.width: 2
                        border.color: dot.current ? Colours.palette.m3primary : "transparent"

                        Behavior on border.color {
                            CAnim {}
                        }
                    }

                    StyledClippingRect {
                        anchors.centerIn: parent
                        implicitWidth: dot.current ? 20 : 22
                        implicitHeight: implicitWidth
                        radius: Tokens.rounding.full
                        color: dot.swatch === "bw" ? "#111111" : (dot.swatch === "all" ? Colours.palette.m3surfaceContainerHighest : dot.swatch)
                        border.width: 1
                        border.color: Qt.alpha(Colours.palette.m3outline, 0.6)

                        // metade branca da Black and White
                        Rectangle {
                            visible: dot.swatch === "bw"
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: parent.width / 2
                            color: "#f5f5f5"
                        }

                        MaterialIcon {
                            visible: dot.swatch === "all"
                            anchors.centerIn: parent
                            text: "apps"
                            color: Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.small
                        }

                        Behavior on implicitWidth {
                            Anim {}
                        }
                    }

                    StateLayer {
                        anchors.fill: parent
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3onSurface
                        onClicked: root.currentColor = dot.current ? "" : dot.modelData
                    }
                }
            }
        }

        IconTextButton {
            id: oficinaBtn

            anchors.centerIn: parent
            visible: root.currentWallpaperTab === "Wallpaper Engine"
            inactiveColour: Colours.palette.m3primaryContainer
            inactiveOnColour: Colours.palette.m3onPrimaryContainer
            verticalPadding: Tokens.padding.small
            text: Tr.tr("Oficina")
            icon: "storefront"
            onClicked: {
                root.screenState.launcher = false;
                Quickshell.execDetached(["wallpaper-engine-gui", "--oficina"]);
            }
        }
    }

    Loader {
        id: windowSwitcherList

        asynchronous: true
        active: false
        visible: active

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter

        sourceComponent: WindowSwitcherList {
            search: root.search
            screenState: root.screenState
            panels: root.panels
            content: root.content
        }
    }

    Loader {
        id: keybindsList

        active: false
        visible: active

        anchors.fill: parent

        sourceComponent: KeybindsList {
            search: root.search
            screenState: root.screenState
        }
    }

    Loader {
        id: animationsList

        active: false
        visible: active

        anchors.fill: parent

        sourceComponent: AnimationsList {
            search: root.search
            screenState: root.screenState
        }
    }

    Row {
        id: empty

        opacity: root.currentList?.count === 0 ? 1 : 0
        scale: root.currentList?.count === 0 ? 1 : 0.5

        spacing: Tokens.spacing.medium
        padding: Tokens.padding.large

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        MaterialIcon {
            text: {
                if (root.state === "wallpapers")
                    return "wallpaper_slideshow";
                if (root.state === "keybinds")
                    return "keyboard";
                if (root.state === "animations")
                    return "animation";
                return "manage_search";
            }
            color: Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.extraLarge

            anchors.verticalCenter: parent.verticalCenter
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            StyledText {
                text: {
                    if (root.state === "wallpapers")
                        return Tr.tr("Nenhum wallpaper encontrado");
                    if (root.state === "keybinds")
                        return Tr.tr("Nenhum atalho encontrado");
                    if (root.state === "animations")
                        return Tr.tr("Nenhuma animação encontrada");
                    return Tr.tr("Nenhum resultado");
                }
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.builders.large.weight(Font.Medium).build()
            }

            StyledText {
                text: {
                    if (root.state === "wallpapers")
                        return Wallpapers.list.length === 0 ? Tr.tr("Tente colocar alguns wallpapers em %1").arg(Paths.shortenHome(Paths.wallsdir)) : Tr.tr("Tente buscar outra coisa");
                    if (root.state === "keybinds")
                        return Tr.tr("Nenhum atalho corresponde à busca");
                    if (root.state === "animations")
                        return Tr.tr("Tente adicionar arquivos .lua em\n~/.config/caelestia/animations/");
                    return Tr.tr("Tente buscar outra coisa");
                }
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.medium
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }

        Behavior on scale {
            Anim {}
        }
    }

    Behavior on implicitWidth {
        enabled: root.screenState.launcher

        Anim {}
    }

    Behavior on implicitHeight {
        enabled: root.screenState.launcher

        Anim {}
    }
}
