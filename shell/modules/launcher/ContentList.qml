pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.components.containers
import qs.modules.launcher.services
import qs.services
import qs.utils
import Quickshell.Io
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
    // Abre sempre em "Todos", com o wallpaper atual no centro do carrossel
    onShowWallpapersChanged: {
        if (showWallpapers) {
            currentWallpaperTab = "Todos";
            currentColor = "";
        }
    }
    readonly property bool showWindowSwitcher: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}windows `) || search.text === `${GlobalConfig.launcher.actionPrefix}windows`
    readonly property bool showKeybinds: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}keybinds `) || search.text === `${GlobalConfig.launcher.actionPrefix}keybinds`
    readonly property bool showAnimations: search.text.startsWith(`${GlobalConfig.launcher.actionPrefix}animations `) || search.text === `${GlobalConfig.launcher.actionPrefix}animations`
    // Baixador: ">yt" ou um link colado direto na busca
    readonly property string downloaderPrefix: {
        const t = search.text;
        const p = GlobalConfig.launcher.actionPrefix;
        return t === `${p}yt` || t.startsWith(`${p}yt `) ? `${p}yt` : "";
    }
    readonly property bool showDownloader: downloaderPrefix !== "" || /^https?:\/\/\S/i.test(search.text.trim())
    readonly property string downloaderUrl: showDownloader ? search.text.slice(downloaderPrefix.length).trim() : ""
    readonly property var currentList: showDownloader ? downloaderView.item : (showWallpapers ? wallpaperList.item : (showWindowSwitcher ? windowSwitcherList.item : (showAnimations ? animationsList.item : (showKeybinds ? keybindsList.item : appList.item))))

    // "Todos" | "Main" (estáticos, pastas de cor) | "Wallpaper Engine" (animados)
    property string currentWallpaperTab: "Todos"
    property string currentColor: ""
    readonly property var wallpaperModes: ["Todos", "Main", "Wallpaper Engine"]

    function cycleWallpaperMode(step: int): void {
        const i = wallpaperModes.indexOf(currentWallpaperTab);
        currentWallpaperTab = wallpaperModes[(i + step + wallpaperModes.length) % wallpaperModes.length];
    }

    // Cor escolhida na barra; os do Wallpaper Engine não têm pasta de cor, então sai dessa aba
    function selectColor(folder: string): void {
        currentColor = currentColor === folder ? "" : folder;
        if (currentColor && currentWallpaperTab === "Wallpaper Engine")
            currentWallpaperTab = "Main";
    }

    function cycleColor(): void {
        const opts = [""].concat(Wallpapers.colorFolders);
        currentColor = opts[(opts.indexOf(currentColor) + 1) % opts.length];
        if (currentColor && currentWallpaperTab === "Wallpaper Engine")
            currentWallpaperTab = "Main";
    }

    property real lastRandomTime: 0

    function randomWallpaper(): void {
        const list = wallpaperList.item;
        const now = Date.now();
        if (!list || list.count < 2 || now - lastRandomTime < 80)
            return;
        lastRandomTime = now;
        let idx = list.currentIndex;
        while (idx === list.currentIndex)
            idx = Math.floor(Math.random() * list.count);
        list.currentIndex = idx;
    }

    // Atualizar = gera as capas que faltam do Wallpaper Engine (a lista já se atualiza sozinha)
    function refreshWallpapers(): void {
        if (!refreshProc.running)
            refreshProc.running = true;
    }

    Process {
        id: refreshProc
        command: ["eclipse-we-capas"]
    }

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
    readonly property string activeColor: currentWallpaperTab !== "Wallpaper Engine" ? (searchColor || currentColor) : ""
    // Buscar uma cor sai da aba do Wallpaper Engine (eles não têm pasta de cor)
    onSearchColorChanged: {
        if (searchColor && currentWallpaperTab === "Wallpaper Engine")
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

    property string animState: showDownloader ? "baixador" : showAnimations ? "animations" : (showWindowSwitcher ? "windowSwitcher" : (showKeybinds ? "keybinds" : (showWallpapers ? "wallpapers" : "apps")))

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
                implicitHeight: Math.min(root.maxHeight, (appTabs.visible ? appTabs.height + Tokens.spacing.small : 0) + (appList.implicitHeight > 0 ? appList.implicitHeight : empty.implicitHeight))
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
                implicitWidth: Math.max(root.Tokens.sizes.launcher.itemWidth * 1.2, wallpaperList.implicitWidth, wallpaperFilterBar.implicitWidth + root.padding * 2, wallpaperChips.implicitWidth + root.padding * 2)
                // + spacing.large: espaço pro título do card central (Wallpaper Engine) não encostar nos botões
                implicitHeight: wallpaperFilterBar.implicitHeight + Tokens.spacing.small + root.Tokens.sizes.launcher.wallpaperHeight + Tokens.spacing.large + wallpaperChips.implicitHeight + Tokens.spacing.small + Tokens.padding.medium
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
            name: "baixador"

            PropertyChanges {
                target: root
                implicitWidth: Math.round(root.Tokens.sizes.launcher.itemWidth * 1.15)
                implicitHeight: Math.min(root.maxHeight, downloaderView.implicitHeight + Tokens.padding.medium)
            }
            PropertyChanges {
                target: downloaderView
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

    // Abas da lista de apps: Recentes | A–Z | categorias
    StyledFlickable {
        id: appTabs

        visible: root.state === "apps" && Apps.tabs.length > 0
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: visible ? tabsRow.implicitHeight : 0
        contentWidth: tabsRow.implicitWidth
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        // Roda do mouse rola as abas para o lado
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => {
                const d = e.angleDelta.y !== 0 ? e.angleDelta.y : e.angleDelta.x;
                appTabs.contentX = Math.max(0, Math.min(appTabs.contentWidth - appTabs.width, appTabs.contentX - d));
            }
        }

        Row {
            id: tabsRow

            spacing: Tokens.spacing.small

            Repeater {
                model: root.state === "apps" ? Apps.tabs : []

                delegate: IconTextButton {
                    required property var modelData

                    internalChecked: Apps.tab === modelData.id
                    inactiveColour: Colours.tPalette.m3surfaceContainerHigh
                    inactiveOnColour: Colours.palette.m3onSurface
                    icon: modelData.icon
                    // Sem nome: só o ícone (Nexus › Launcher › Mostrar nomes)
                    text: ShellExtras.launcherTabNames ? modelData.text : ""
                    spacing: ShellExtras.launcherTabNames ? Tokens.spacing.small : 0
                    onClicked: Apps.tab = modelData.id
                }
            }
        }
    }

    Loader {
        id: appList

        active: false
        visible: active

        anchors.top: appTabs.bottom
        anchors.topMargin: appTabs.visible ? Tokens.spacing.small : 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        // A lista rola por baixo das abas sem isso
        clip: true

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

        anchors.top: wallpaperFilterBar.bottom
        anchors.topMargin: Tokens.spacing.small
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

    // Barra de cima (como no Caelestia-Live-Wallpapers-Integration): pasta de cor ativa,
    // bolinhas das pastas de cor e atalho pra Oficina
    StyledRect {
        id: wallpaperFilterBar

        anchors.top: parent.top
        anchors.topMargin: Tokens.padding.medium
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.state === "wallpapers"

        color: Qt.alpha(Colours.palette.m3surfaceContainerHigh, 0.9)
        radius: Tokens.rounding.large
        implicitWidth: filterRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 38

        Row {
            id: filterRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.medium

            // Pasta ativa (clique limpa)
            StyledRect {
                id: activeBadge

                readonly property bool on: root.activeColor !== ""

                anchors.verticalCenter: parent.verticalCenter
                color: on ? Colours.palette.m3secondaryContainer : "transparent"
                radius: Tokens.rounding.medium
                implicitWidth: badgeRow.implicitWidth + (on ? Tokens.padding.medium : Tokens.padding.small)
                implicitHeight: 26

                Row {
                    id: badgeRow

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "palette"
                        fontStyle: Tokens.font.icon.small
                        color: activeBadge.on ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3outline
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: activeBadge.on ? root.activeColor : Tr.tr("Todas as cores")
                        font: Tokens.font.label.small
                        color: activeBadge.on ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    }

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: activeBadge.on
                        text: "close"
                        fontStyle: Tokens.font.icon.small
                        color: Colours.palette.m3onSecondaryContainer
                    }
                }

                StateLayer {
                    radius: parent.radius
                    disabled: !activeBadge.on
                    onClicked: {
                        root.currentColor = "";
                        if (root.searchColor)
                            root.search.text = `${GlobalConfig.launcher.actionPrefix}wallpaper `;
                    }
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 18
                color: Colours.palette.m3outlineVariant
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spacing.small

                Repeater {
                    model: Wallpapers.colorFolders

                    delegate: Item {
                        id: pill

                        required property string modelData

                        readonly property bool current: root.activeColor === modelData
                        readonly property string swatch: root.colorSwatches[modelData.toLowerCase()] ?? "#9ca3af"

                        width: current ? 30 : 22
                        height: 22

                        Behavior on width {
                            Anim {
                                duration: 150
                                type: Anim.DefaultEffects
                            }
                        }

                        StyledClippingRect {
                            anchors.fill: parent
                            radius: Tokens.rounding.small
                            color: pill.swatch === "bw" ? "#111111" : pill.swatch
                            border.width: pill.current ? 2 : 1
                            border.color: pill.current ? Colours.palette.m3onSurface : Qt.alpha(Colours.palette.m3outline, 0.6)
                            scale: pillState.containsMouse ? 1.15 : (pill.current ? 1.08 : 1)

                            // metade branca da Black and White
                            Rectangle {
                                visible: pill.swatch === "bw"
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: parent.width / 2
                                color: "#f5f5f5"
                            }

                            Behavior on scale {
                                Anim {
                                    duration: 150
                                    type: Anim.DefaultEffects
                                }
                            }

                            StateLayer {
                                id: pillState

                                radius: Tokens.rounding.small
                                onClicked: root.selectColor(pill.modelData)
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 18
                color: Colours.palette.m3outlineVariant
            }

            // Oficina do Wallpaper Engine
            StyledRect {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 26
                implicitHeight: 26
                radius: Tokens.rounding.full
                color: oficinaState.containsMouse ? Colours.palette.m3secondaryContainer : "transparent"

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "storefront"
                    fontStyle: Tokens.font.icon.small
                    color: oficinaState.containsMouse ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                }

                StateLayer {
                    id: oficinaState

                    radius: parent.radius
                    onClicked: {
                        root.screenState.launcher = false;
                        Quickshell.execDetached(["eclipse-wallpapers", "--categoria", "oficina"]);
                    }
                }
            }
        }
    }

    // Embaixo do carrossel: tipo (Todos / Estáticos / Animados), aleatório e atualizar
    Row {
        id: wallpaperChips

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Tokens.padding.medium
        spacing: Tokens.spacing.medium
        visible: root.state === "wallpapers"

        Repeater {
            model: [
                { id: "Todos", icon: "collections", text: Tr.tr("Todos") },
                { id: "Main", icon: "image", text: Tr.tr("Estáticos") },
                { id: "Wallpaper Engine", icon: "smart_display", text: Tr.tr("Animados") }
            ]

            delegate: IconTextButton {
                required property var modelData

                // Só o selecionado fica colorido (sem isToggle o botão Filled seria sempre primary)
                internalChecked: root.currentWallpaperTab === modelData.id
                inactiveColour: Colours.tPalette.m3surfaceContainerHigh
                inactiveOnColour: Colours.palette.m3onSurface
                icon: modelData.icon
                text: modelData.text
                onClicked: root.currentWallpaperTab = modelData.id
            }
        }

        IconTextButton {
            inactiveColour: Colours.tPalette.m3surfaceContainerHigh
            inactiveOnColour: Colours.palette.m3onSurface
            icon: "shuffle"
            text: Tr.tr("Aleatório")
            onClicked: root.randomWallpaper()
        }

        IconTextButton {
            id: refreshBtn

            inactiveColour: Colours.tPalette.m3surfaceContainerHigh
            inactiveOnColour: Colours.palette.m3onSurface
            property int phase: 0
            readonly property var frames: ["hourglass_empty", "hourglass_top", "hourglass_bottom", "hourglass_full"]

            icon: refreshProc.running ? frames[phase] : "refresh"
            text: refreshProc.running ? Tr.tr("Atualizando") : Tr.tr("Atualizar")
            onClicked: root.refreshWallpapers()

            Timer {
                running: refreshProc.running
                repeat: true
                interval: 300
                onTriggered: refreshBtn.phase = (refreshBtn.phase + 1) % 4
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
        id: downloaderView

        active: false
        visible: active

        anchors.top: parent.top
        anchors.topMargin: Tokens.padding.medium
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        sourceComponent: BaixadorView {
            url: root.downloaderUrl
            screenState: root.screenState
            // depois de começar, deixa a busca pronta pro próximo link
            onIniciado: root.search.text = `${GlobalConfig.launcher.actionPrefix}yt `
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

        opacity: root.currentList?.count === 0 && !root.currentList?.favGridShown ? 1 : 0
        scale: root.currentList?.count === 0 && !root.currentList?.favGridShown ? 1 : 0.5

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
                        return Tr.tr("Tente adicionar arquivos .lua em\n~/.config/eclipse/animations/");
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
