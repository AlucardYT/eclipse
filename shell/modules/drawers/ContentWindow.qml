pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Eclipse.Blobs
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.components.containers
import qs.services
import qs.modules.bar
import qs.modules.emojikb
import qs.modules.cheatsheet

StyledWindow {
    id: root

    Config.screen: screen.name

    readonly property alias bar: bar
    readonly property alias interactionWrapper: interactions

    readonly property ScreenState screenState: ShellState.forScreen(screen)

    readonly property HyprlandMonitor monitor: Hypr.monitorFor(screen)
    readonly property bool hasSpecialWorkspace: (monitor?.lastIpcObject.specialWorkspace?.name.length ?? 0) > 0
    readonly property bool hasFullscreenOnNormalWs: monitor?.activeWorkspace?.toplevels.values.some(t => t.lastIpcObject.fullscreen > 1) ?? false
    readonly property bool hasFullscreen: {
        if (hasSpecialWorkspace) {
            const specialName = monitor?.lastIpcObject.specialWorkspace?.name;
            if (!specialName)
                return false;
            const specialWs = Hypr.workspaces.values.find(ws => ws.name === specialName);
            return specialWs?.toplevels.values.some(t => t.lastIpcObject.fullscreen > 1) ?? false;
        }
        return hasFullscreenOnNormalWs;
    }

    property real fsTransitionProg: hasFullscreen ? 1 : 0
    readonly property real sdfBorderOffset: 2 * fsTransitionProg // SDFs joins are not exact, so offset by 2px to ensure nothing shows
    readonly property real borderThickness: contentItem.Config.border.thickness * (1 - fsTransitionProg)
    readonly property real borderRounding: contentItem.Config.border.rounding * (1 - fsTransitionProg)
    readonly property real shadowOpacity: 0.7 * (1 - fsTransitionProg)
    readonly property real borderLayoutThickness: hasFullscreen ? 0 : contentItem.Config.border.thickness

    property color surfaceColour: Colours.tPalette.m3surface

    readonly property int dragMaskPadding: {
        if (focusGrab.active || panels.popouts.isDetached)
            return 0;

        if (monitor?.lastIpcObject.specialWorkspace?.name || monitor?.activeWorkspace?.toplevels.values.length > 0)
            return 0;

        const thresholds = [];
        for (const panel of ["dashboard", "launcher", "session", "sidebar"])
            if (contentItem.Config[panel].enabled)
                thresholds.push(contentItem.Config[panel].dragThreshold);
        return Math.max(...thresholds);
    }

    onHasFullscreenChanged: {
        screenState.launcher = false;
        screenState.session = false;
        screenState.dashboard = false;
        screenState.assistant = false;
        panels.popouts.close();
    }

    name: "drawers"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: (fsTransitionProg > 0 && contentItem.Config.general.showOverFullscreen) || (hasSpecialWorkspace && hasFullscreenOnNormalWs) ? WlrLayer.Overlay : WlrLayer.Top
    // Teclado de emojis aberto não pega o teclado (o emoji é digitado no app focado), só a busca dele
    WlrLayershell.keyboardFocus: EmojiKb.searchFocus && panels.emojiKb.shouldBeActive ? WlrKeyboardFocus.Exclusive : panels.cheatsheet.shouldBeActive || screenState.launcher || screenState.session || screenState.dashboard || screenState.sidebar || screenState.assistant || panels.popouts.hasCurrent ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // no editor do visual a barra é só prévia: os cliques vão para o cartão (widgets/atalhos)
    mask: hasFullscreen || cartaoEditor.encolhido ? emptyRegion : regions

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true

    Behavior on fsTransitionProg {
        Anim {}
    }

    Behavior on surfaceColour {
        CAnim {}
    }

    Region {
        id: emptyRegion

        x: panels.notifications.x + panels.leftMargin
        y: panels.notifications.y + panels.topMargin
        width: panels.notifications.width
        height: panels.notifications.height

        Region {
            x: root.width - width
            y: panels.osdWrapper.y + panels.topMargin
            width: panels.osdWrapper.width * (1 - panels.osd.offsetScale) + panels.topMargin
            height: panels.osd.height
        }
    }

    Regions {
        id: regions

        bar: bar
        panels: panels
        win: root
    }

    HyprlandFocusGrab {
        id: focusGrab

        active: {
            const s = root.screenState;
            const conf = root.contentItem.Config;
            if (s.workspaceDrawer) return true;
            if (s.assistant) return true;
            if (panels.cheatsheet.shouldBeActive) return true;
            if ((s.launcher && conf.launcher.enabled) || (s.session && conf.session.enabled) || (s.sidebar && conf.sidebar.enabled))
                return true;
            if (!conf.dashboard.showOnHover && s.dashboard && conf.dashboard.enabled)
                return true;
            if (panels.popouts.currentName.startsWith("traymenu") && (panels.popouts.current as StackView)?.depth > 1)
                return true;
            return false;
        }
        windows: [root]
        onCleared: {
            root.screenState.workspaceDrawer = false;
            root.screenState.assistant = false;
            if (panels.cheatsheet.shouldBeActive)
                Cheatsheet.open = false;
            root.screenState.launcher = false;
            root.screenState.session = false;
            root.screenState.sidebar = false;
            root.screenState.dashboard = false;
            panels.popouts.hasCurrent = false;
            bar.closeTray();
        }
    }

    // Atalhos (tela cheia, de borda a borda) e painel do assistente não convivem: com o
    // painel aberto a borda esquerda cresce e o fundo do cheatsheet some
    Connections {
        target: root.screenState
        function onAssistantChanged(): void {
            if (root.screenState.assistant)
                Cheatsheet.open = false;
        }
    }

    Connections {
        target: Cheatsheet
        function onOpenChanged(): void {
            if (Cheatsheet.open)
                root.screenState.assistant = false;
        }
    }

    // Editor do visual aberto nesta tela: a barra, a dock e os painéis encolhem junto com o
    // fundo para o cartão do editor (services/Editor.qml)
    CartaoEditor {
        id: cartaoEditor

        tela: root.screen.name

        StyledRect {
            anchors.fill: parent
            opacity: (root.screenState.session && Config.session.enabled) || panels.popouts.detachedMode !== "" ? 0.5 : 0
            color: Colours.palette.m3scrim

            Behavior on opacity {
                Anim {
                    type: Anim.SlowEffects
                }
            }
        }

        Item {
            id: layoutContainer

            Config.screen: root.screen.name
            anchors.fill: parent
            opacity: GlobalConfig.appearance.pitchBlack ? 1 : (Colours.transparency.enabled ? Colours.transparency.base : root.surfaceColour.a)
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: 15
                shadowColor: Qt.alpha(Colours.palette.m3shadow, Math.max(0, root.shadowOpacity))
            }

            BlobGroup {
                id: blobGroup

                color: GlobalConfig.appearance.pitchBlack ? "#000000" : root.surfaceColour
                // Ilhas: suavização maior que o vão entre a ilha da barra e os painéis, para
                // eles se ligarem à barra com uma "ponte" líquida (o modo fluido) ao abrir
                smoothing: GlobalConfig.appearance.islands ? Math.max(root.contentItem.Config.border.smoothing, Tokens.spacing.extraLarge * 1.5) : root.contentItem.Config.border.smoothing
            }

            BlobInvertedRect {
                Config.screen: root.screen.name
                anchors.fill: parent
                anchors.margins: -50 // Make border thicker to smooth out bulge from closed drawers
                group: GlobalConfig.appearance.islands ? null : blobGroup
                visible: !GlobalConfig.appearance.islands
                radius: root.borderRounding
                borderLeft: (Config.bar.position === "left" ? bar.implicitWidth + root.screenState.assistantShift : root.borderThickness) - anchors.margins - root.sdfBorderOffset
                borderRight: (Config.bar.position === "right" ? bar.implicitWidth : root.borderThickness) - anchors.margins - root.sdfBorderOffset
                borderTop: (Config.bar.position === "top" ? bar.implicitHeight : root.borderThickness) - anchors.margins - root.sdfBorderOffset
                borderBottom: (Config.bar.position === "bottom" ? bar.implicitHeight : root.borderThickness) - anchors.margins - root.sdfBorderOffset
            }

            BlobRect {
                visible: GlobalConfig.appearance.islands
                group: GlobalConfig.appearance.islands ? blobGroup : null
                x: bar.x
                y: bar.y
                implicitWidth: bar.width
                implicitHeight: bar.height
                radius: Tokens.rounding.extraLarge
                deformScale: (0.1 * Config.appearance.deformScale) / 10000
            }

            PanelBg {
                id: dashBg

                panel: panels.dashboard
                deformAmount: 0.1
            }

            PanelBg {
                id: launcherBg

                panel: panels.launcher
                deformAmount: 0.1
            }

            PanelBg {
                id: emojiKbBg

                panel: panels.emojiKb
                deformAmount: 0.1
            }

            PanelBg {
                id: cheatsheetBg

                panel: panels.cheatsheet
                deformAmount: 0.1
            }

            PanelBg {
                id: dockBg

                panel: panels.dock
                deformAmount: 0.25
            }

            PanelBg {
                id: sessionBg

                panel: panels.sessionWrapper
                deformAmount: 0.2
                bx: panels.sessionWrapper.x + panels.leftMargin
                bw: panels.sessionWrapper.width
            }

            PanelBg {
                id: sidebarBg

                panel: panels.sidebar
                deformAmount: 0.03
                bh: panel.height * (1 / rawDeformMatrix.m22) + 2
            
                property bool connectedToPopout: (Config.bar.position === "top" || Config.bar.position === "bottom") && panels.popouts.sidebarOpen && panels.popouts.currentSection === "end" && panels.popouts.implicitWidth <= Tokens.sizes.sidebar.width + 1 && !panels.popouts.isDockPopout
            
                exclude: {
                    let arr = [];
                    if (panels.sidebar.offsetScale <= 0.08) arr.push(utilsBg);
                    if (connectedToPopout) arr.push(popoutBg);
                    return arr;
                }
            
                topLeftRadius: GlobalConfig.appearance.islands ? radius : ((Config.bar.position === "top" && connectedToPopout) ? 0 : (Config.bar.position === "bottom" ? Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius : radius))
                topRightRadius: GlobalConfig.appearance.islands ? radius : ((Config.bar.position === "top" && connectedToPopout) ? 0 : (Config.bar.position === "bottom" ? Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius : radius))
                bottomLeftRadius: GlobalConfig.appearance.islands ? radius : ((Config.bar.position === "bottom" && connectedToPopout) ? 0 : (Config.bar.position === "right" ? radius : Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius))
                bottomRightRadius: GlobalConfig.appearance.islands ? radius : ((Config.bar.position === "bottom" && connectedToPopout) ? 0 : (Config.bar.position === "right" ? Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius : radius))
            }

            PanelBg {
                id: osdBg

                panel: panels.osdWrapper
                deformAmount: 0.25
                bx: panels.osdWrapper.x + panels.leftMargin
                bw: panels.osdWrapper.width
            }

            PanelBg {
                id: workspaceOverviewBg
            
                panel: panels.workspaceOverview
                deformAmount: 0.03
            
                exclude: []
            
                property bool isAnchoredRight: Config.bar.position === "right"
                topRightRadius: GlobalConfig.appearance.islands ? radius : (!isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.workspaceOverview.offsetScale / 0.3)) * radius)
                bottomRightRadius: GlobalConfig.appearance.islands ? radius : (!isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.workspaceOverview.offsetScale / 0.3)) * radius)
                topLeftRadius: GlobalConfig.appearance.islands ? radius : (isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.workspaceOverview.offsetScale / 0.3)) * radius)
                bottomLeftRadius: GlobalConfig.appearance.islands ? radius : (isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.workspaceOverview.offsetScale / 0.3)) * radius)
            }

            PanelBg {
                id: assistantBg

                panel: panels.assistant
                deformAmount: 0.03
                // empurrando a barra o painel fica dentro da borda (borderLeft), sem blob próprio:
                // o blob dele furava a borda na faixa da barra
                visible: panel.visible && !panel.pushesBar
                group: visible ? blobGroup : null

                property bool isAnchoredRight: Config.bar.position === "right"
                topRightRadius: GlobalConfig.appearance.islands ? radius : (!isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.assistant.offsetScale / 0.3)) * radius)
                bottomRightRadius: GlobalConfig.appearance.islands ? radius : (!isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.assistant.offsetScale / 0.3)) * radius)
                topLeftRadius: GlobalConfig.appearance.islands ? radius : (isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.assistant.offsetScale / 0.3)) * radius)
                bottomLeftRadius: GlobalConfig.appearance.islands ? radius : (isAnchoredRight ? radius : Math.max(0, Math.min(1, panels.assistant.offsetScale / 0.3)) * radius)
            }

            PanelBg {
                id: notifsBg

                panel: panels.notifications
            }

            PanelBg {
                id: utilsBg

                panel: panels.utilities
                deformAmount: panels.sidebar.visible ? 0.1 : 0.15
                exclude: panels.sidebar.offsetScale > 0.08 ? [] : [sidebarBg]
                topLeftRadius: GlobalConfig.appearance.islands ? radius : (Config.bar.position === "right" ? radius : (Config.bar.position === "bottom" ? radius : Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius))
                topRightRadius: GlobalConfig.appearance.islands ? radius : (Config.bar.position === "right" ? Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius : (Config.bar.position === "bottom" ? radius : Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius))
                bottomLeftRadius: GlobalConfig.appearance.islands ? radius : (Config.bar.position === "bottom" ? Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius : radius)
                bottomRightRadius: GlobalConfig.appearance.islands ? radius : (Config.bar.position === "bottom" ? Math.max(0, Math.min(1, panels.sidebar.offsetScale / 0.3)) * radius : radius)
            }

            PanelBg {
                id: musicIslandBg

                panel: panels.musicIsland
                deformAmount: 0.15
            }

            PanelBg {
                id: recordBg

                panel: panels.recordBar
                deformAmount: 0.15
            }

            PanelBg {
                id: popoutBg

                // Extra width/height to prevent dynamic movement deformation partially detaching panel from bar
                // nas ilhas o popout é uma ilha solta: sem a sobra, que puxava o fundo dele por
                // baixo do vão até a barra e grudava os dois (o "calombo" e o conteúdo fora do lugar)
                property real extraShift: panels.popouts.isDetached || GlobalConfig.appearance.islands ? 0 : 0.2
                property bool connectedToSidebar: (bar.position === "top" || bar.position === "bottom") && panels.popouts.sidebarOpen && panels.popouts.currentSection === "end" && panels.popouts.implicitWidth <= Tokens.sizes.sidebar.width + 1 && !panels.popouts.isDockPopout

                panel: panels.popoutsWrapper
                deformAmount: connectedToSidebar ? 0.03 : (panels.popouts.isDetached ? 0.05 : panels.popouts.hasCurrent ? 0.15 : 0.1)
                exclude: connectedToSidebar ? [sidebarBg] : []
            
                bx: {
                    const baseX = panels.popoutsWrapper.x + panels.popouts.x + panels.leftMargin;
                    if (bar.position === "left")
                        return baseX - panels.popouts.implicitWidth * extraShift;
                    return baseX;
                }
                bw: {
                    if (bar.position === "left" || bar.position === "right")
                        return panels.popouts.implicitWidth * (1 + extraShift);
                    return panels.popouts.implicitWidth;
                }
            
                bottomLeftRadius: GlobalConfig.appearance.islands ? radius : ((bar.position === "top" && connectedToSidebar) ? 0 : radius)
                bottomRightRadius: GlobalConfig.appearance.islands ? radius : ((bar.position === "top" && connectedToSidebar) ? 0 : radius)
                topLeftRadius: GlobalConfig.appearance.islands ? radius : ((bar.position === "bottom" && connectedToSidebar) ? 0 : radius)
                topRightRadius: GlobalConfig.appearance.islands ? radius : ((bar.position === "bottom" && connectedToSidebar) ? 0 : radius)

                by: {
                    const baseY = panels.popoutsWrapper.y + panels.popouts.y + panels.topMargin;
                    if (bar.position === "top")
                        return baseY - panels.popouts.implicitHeight * extraShift;
                    if (bar.position === "bottom" && connectedToSidebar)
                        return baseY - Tokens.spacing.medium - 10;
                    return baseY;
                }
                bh: {
                    if (bar.position === "top" || bar.position === "bottom") {
                        let h = panels.popouts.implicitHeight * (1 + extraShift);
                        if (connectedToSidebar) h += Tokens.spacing.medium + 10;
                        return h;
                    }
                    return panels.popouts.implicitHeight;
                }

                Behavior on extraShift {
                    Anim {
                        type: Anim.DefaultSpatial
                    }
                }
            }
        }

        Interactions {
            id: interactions

            screen: root.screen
            popouts: panels.popouts
            screenState: root.screenState
            panels: panels
            bar: bar
            borderThickness: root.borderLayoutThickness
            fullscreen: root.hasFullscreen

            states: [
                State {
                    name: "left"
                    Config.screen: root.screen.name
                    when: Config.bar.position === "left"

                    AnchorChanges {
                        target: bar
                        anchors.left: parent.left
                        anchors.right: undefined
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                    }
                    PropertyChanges {
                        target: bar
                        width: bar.implicitWidth
                        height: undefined
                        anchors.topMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.bottomMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.leftMargin: (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0) + root.screenState.assistantShift
                        anchors.rightMargin: 0
                    }
                },

                State {
                    name: "right"
                    Config.screen: root.screen.name
                    when: Config.bar.position === "right"

                    AnchorChanges {
                        target: bar
                        anchors.left: undefined
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                    }
                    PropertyChanges {
                        target: bar
                        width: bar.implicitWidth
                        height: undefined
                        anchors.topMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.bottomMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.leftMargin: 0
                        anchors.rightMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                    }
                },

                State {
                    name: "top"
                    Config.screen: root.screen.name
                    when: Config.bar.position === "top"

                    AnchorChanges {
                        target: bar
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: undefined
                    }
                    PropertyChanges {
                        target: bar
                        width: undefined
                        height: bar.implicitHeight
                        anchors.leftMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.rightMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.topMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.bottomMargin: 0
                    }
                },

                State {
                    name: "bottom"
                    Config.screen: root.screen.name
                    when: Config.bar.position === "bottom"

                    AnchorChanges {
                        target: bar
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: undefined
                        anchors.bottom: parent.bottom
                    }
                    PropertyChanges {
                        target: bar
                        width: undefined
                        height: bar.implicitHeight
                        anchors.leftMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.rightMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.bottomMargin: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0
                        anchors.topMargin: 0
                    }
                }
            ]

            Panels {
                id: panels

                screen: root.screen
                screenState: root.screenState
                bar: bar
                borderThickness: root.borderThickness

                utilities.horizontalStretch: (sidebarBg.rawDeformMatrix.m11 - 1) / 2 + 1
                utilities.deformMatrix: utilsBg.rawDeformMatrix

                dashboard.transform: Matrix4x4 {
                    matrix: dashBg.deformMatrix
                }
                launcher.transform: Matrix4x4 {
                    matrix: launcherBg.deformMatrix
                }
                dock.transform: Matrix4x4 {
                    matrix: dockBg.deformMatrix
                }
                emojiKb.transform: Matrix4x4 {
                    matrix: emojiKbBg.deformMatrix
                }
                cheatsheet.transform: Matrix4x4 {
                    matrix: cheatsheetBg.deformMatrix
                }
                session.transform: Matrix4x4 {
                    matrix: sessionBg.deformMatrix
                }
                sidebar.transform: Matrix4x4 {
                    matrix: sidebarBg.deformMatrix
                }
                osd.transform: Matrix4x4 {
                    matrix: osdBg.deformMatrix
                }
                notifications.transform: Matrix4x4 {
                    matrix: notifsBg.deformMatrix
                }
                workspaceOverview.transform: Matrix4x4 {
                    matrix: workspaceOverviewBg.deformMatrix
                }
                assistant.transform: Matrix4x4 {
                    matrix: assistantBg.deformMatrix
                }
                utilities.transform: Matrix4x4 {
                    matrix: utilsBg.deformMatrix
                }
                popouts.transform: Matrix4x4 {
                    matrix: popoutBg.deformMatrix
                }
                musicIsland.transform: Matrix4x4 {
                    matrix: musicIslandBg.deformMatrix
                }
                recordBar.transform: Matrix4x4 {
                    matrix: recordBg.deformMatrix
                }
            }

            BarWrapper {
                id: bar

                screen: root.screen
                screenState: root.screenState
                popouts: panels.popouts

                fullscreen: root.hasFullscreen
            }
        }
    }

    ShellState.ComponentRef {
        screen: root.screen
        slot: "rootWindow"
        component: root
    }

    ShellState.ComponentRef {
        screen: root.screen
        slot: "interactionWrapper"
        component: interactions
    }

    ShellState.ComponentRef {
        screen: root.screen
        slot: "bar"
        component: bar
    }

    ShellState.ComponentRef {
        screen: root.screen
        slot: "panels"
        component: panels
    }

    component PanelBg: BlobRect {
        id: fundoPainel

        required property Item panel
        property real deformAmount: 0.15
        Config.screen: root.screen.name

        // retângulo do painel (as instâncias mudam estes, não x/y/tamanho direto)
        property real bx: panel.x + panels.leftMargin
        property real by: panel.y + panels.topMargin
        property real bw: panel.width
        property real bh: panel.height
        // Ilhas: o fundo não passa da margem das ilhas. Fechando, o painel desliza para trás
        // da barra e sobrava um pedaço no vão entre a borda da tela e a ilha (a "sombra"
        // grudada na barra); cortado na margem, ele some dentro da barra, que é o efeito fluido.
        readonly property real margemIlha: GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : -100000
        readonly property real x1: Math.max(bx, margemIlha)
        readonly property real y1: Math.max(by, margemIlha)
        readonly property real x2: Math.min(bx + bw, root.width - margemIlha)
        readonly property real y2: Math.min(by + bh, root.height - margemIlha)

        visible: panel.visible && x2 - x1 > 1 && y2 - y1 > 1
        group: visible ? blobGroup : null
        x: x1
        y: y1
        implicitWidth: Math.max(0, x2 - x1)
        implicitHeight: Math.max(0, y2 - y1)
        radius: Tokens.rounding.extraLarge
        deformScale: (deformAmount * Config.appearance.deformScale) / 10000
    }
}
