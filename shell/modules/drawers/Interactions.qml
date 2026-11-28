import QtQuick
import QtQuick.Controls
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.modules.bar as Bar
import qs.modules.bar.popouts as BarPopouts
import qs.services

CustomMouseArea {
    id: root

    required property ShellScreen screen
    Config.screen: screen.name
    required property BarPopouts.Wrapper popouts
    required property ScreenState screenState
    required property Panels panels
    required property Bar.BarWrapper bar
    required property real borderThickness
    required property bool fullscreen

    property point dragStart
    property bool dashboardShortcutActive
    property bool osdShortcutActive
    property bool utilitiesShortcutActive
    property bool dockShortcutActive

    // Abas clicáveis na borda direita: o hover só mostra a aba, o clique abre o painel
    property bool sidebarHandleHovered
    property bool utilitiesHandleHovered
    readonly property alias sidebarHandle: sidebarHandle
    readonly property alias utilitiesHandle: utilitiesHandle

    function inSidebarTrigger(x: real, y: real): bool {
        const sidebarTriggerY = Math.max(Config.sidebar.minHoverThreshold, panels.notifications.y + panels.notifications.height + borderThickness);
        const inStrip = x > Math.min(width - Config.border.minThickness, bar.implicitWidth + panels.sidebar.x) && y <= sidebarTriggerY;
        return inStrip || (sidebarHandle.visible && sidebarHandle.contains(mapToItem(sidebarHandle, x, y)));
    }

    function inUtilitiesTrigger(x: real, y: real): bool {
        if (popouts.hasCurrent || panels.popoutsWrapper.offsetScale <= 0.99)
            return false;
        if (inRecordBar(x, y))
            return false;
        // manter acordado/atalhos foram pra barra lateral: sem gravação/QuickShare a gaveta fica vazia
        if (ShellExtras.sidebarQuick && !ShellExtras.sidebarCalendar && !Recorder.running && Recorder.finishedPath === "" && !QuickShare.isEnabled)
            return false;
        const inStrip = Config.bar.position === "bottom" ? inTopPanel(panels.utilities, x, y) : inBottomPanel(panels.utilities, x, y, true);
        return inStrip || (utilitiesHandle.visible && utilitiesHandle.contains(mapToItem(utilitiesHandle, x, y)));
    }

    // O mini painel de gravação fica no canto do Utilities: em cima dele (e na
    // borda logo abaixo/ao lado) o hover não deve puxar o Utilities
    function inRecordBar(x: real, y: real): bool {
        const rb = panels.recordBar;
        if (!rb.visible)
            return false;
        const left = rb.x + panels.leftMargin - Config.border.rounding;
        const right = rb.x + panels.leftMargin + rb.width + Config.border.rounding;
        if (x < left || x > right)
            return false;
        if (Config.bar.position === "bottom")
            return y < rb.y + panels.topMargin + rb.height + Config.border.rounding;
        return y > rb.y + panels.topMargin - Config.border.rounding;
    }

    Timer {
        id: dockHideTimer
        interval: 100
        // Editando o dock: fica travado aberto até clicar em concluir
        onTriggered: if (!root.panels.dock.editMode) root.screenState.dock = false
    }

    readonly property bool isBarHorizontal: Config.bar.position === "top" || Config.bar.position === "bottom"

    function inBarArea(x: real, y: real): bool {
        if (Config.bar.position === "left")
            return x >= bar.x && x < bar.x + bar.implicitWidth;
        if (Config.bar.position === "right")
            return x > bar.x;
        if (Config.bar.position === "top")
            return y < bar.y + bar.implicitHeight;
        if (Config.bar.position === "bottom")
            return y > bar.y;
        return false;
    }

    function withinPanelHeight(panel: Item, x: real, y: real): bool {
        const panelY = panels.topMargin + panel.y;
        const panelHeight = panel.content ? panel.content.nonAnimHeight : panel.height;
        return y >= panelY - Config.border.rounding && y <= panelY + panelHeight + Config.border.rounding;
    }

    function withinPanelWidth(panel: Item, x: real, y: real): bool {
        const panelX = panels.leftMargin + panel.x;
        const panelWidth = panel.content ? panel.content.nonAnimWidth : panel.width;
        return x >= panelX - Config.border.rounding && x <= panelX + panelWidth + Config.border.rounding;
    }

    function inLeftPanel(panel: Item, x: real, y: real): bool {
        const panelWidth = panel.content ? panel.content.nonAnimWidth : panel.width;
        const panelHeight = panel.content ? panel.content.nonAnimHeight : panel.height;

        if (Config.bar.position === "left")
            return x < panels.leftMargin + panel.x + panelWidth && withinPanelHeight(panel, x, y);
        if (Config.bar.position === "right")
            return x > screen.width - panels.rightMargin - panelWidth && withinPanelHeight(panel, x, y);
        if (Config.bar.position === "top")
            return y < panels.topMargin + panel.y + panelHeight && withinPanelWidth(panel, x, y);
        if (Config.bar.position === "bottom")
            return y > screen.height - panels.bottomMargin - panelHeight && withinPanelWidth(panel, x, y);
        return false;
    }

    function inRightPanel(panel: Item, x: real, y: real): bool {
        if (Config.bar.position === "right")
            return x < Math.max(Config.border.minThickness, panels.leftMargin + panel.x + panel.width) && withinPanelHeight(panel, x, y);
        return x > Math.min(screen.width - Config.border.minThickness, panels.leftMargin + panel.x) && withinPanelHeight(panel, x, y);
    }

    function inTopPanel(panel: Item, x: real, y: real): bool {
        const panelHeight = panel.height * (1 - (panel.offsetScale ?? 0)); // qmllint disable missing-property
        return y < Math.max(Config.border.minThickness, Config.border.thickness + panelHeight) && withinPanelWidth(panel, x, y);
    }

    function inBottomPanel(panel: Item, x: real, y: real, isCorner = false): bool {
        const panelHeight = panel.height * (1 - (panel.offsetScale ?? 0)); // qmllint disable missing-property
        return y > screen.height - Math.max(Config.border.minThickness, Config.border.thickness + panelHeight) - (isCorner ? Config.border.rounding : 0) && withinPanelWidth(panel, x, y);
    }

    function onWheel(event: WheelEvent): void {
        if (fullscreen)
            return;
        if (inBarArea(event.x, event.y)) {
            bar.handleWheel(isBarHorizontal ? event.x : event.y, event.angleDelta);
        }
    }

    anchors.fill: parent
    acceptedButtons: fullscreen ? Qt.NoButton : Qt.AllButtons
    hoverEnabled: true

    onPressed: event => {
        dragStart = Qt.point(event.x, event.y);
        if (fullscreen || event.button !== Qt.LeftButton)
            return;
        // Clique na aba da borda abre o painel
        if (!screenState.sidebar && (sidebarHandleHovered || inSidebarTrigger(event.x, event.y))) {
            sidebarHandleHovered = false;
            screenState.sidebar = true;
        } else if (!screenState.utilities && (utilitiesHandleHovered || inUtilitiesTrigger(event.x, event.y))) {
            utilitiesHandleHovered = false;
            screenState.utilities = true;
        }
    }
    onContainsMouseChanged: {
        if (!containsMouse) {
            // Only hide if not activated by shortcut
            if (!osdShortcutActive) {
                screenState.osd = false;
                root.panels.osd.hovered = false;
            }

            if (!dashboardShortcutActive)
                screenState.dashboard = false;

            if (!utilitiesShortcutActive)
                screenState.utilities = false;

            if (!popouts.currentName.startsWith("traymenu") || ((popouts.current as StackView)?.depth ?? 0) <= 1) {
                popouts.hasCurrent = false;
                bar.closeTray();
            }

            if (Config.bar.showOnHover)
                bar.isHovered = false;

            if (Config.sidebar.showOnHover)
                screenState.sidebar = false;

            sidebarHandleHovered = false;
            utilitiesHandleHovered = false;

            if (DockSettings.showOnHover && !panels.dock.contextMenuOpen && !panels.dock.editMode)
                dockHideTimer.start();
        }
    }

    onPositionChanged: event => {
        if (popouts.isDetached)
            return;

        const x = event.x;
        const y = event.y;
        const dragX = x - dragStart.x;
        const dragY = y - dragStart.y;

        if (fullscreen) {
            root.panels.osd.hovered = inRightPanel(panels.osdWrapper, x, y);
            return;
        }

        // Show bar in non-exclusive mode on hover
        if (!screenState.bar && Config.bar.showOnHover && inBarArea(x, y))
            bar.isHovered = true;

        // Show/hide bar on drag
        if (pressed && inBarArea(dragStart.x, dragStart.y)) {
            if (Config.bar.position === "left") {
                if (dragX > Config.bar.dragThreshold)
                    screenState.bar = true;
                else if (dragX < -Config.bar.dragThreshold)
                    screenState.bar = false;
            } else if (Config.bar.position === "right") {
                if (dragX < -Config.bar.dragThreshold)
                    screenState.bar = true;
                else if (dragX > Config.bar.dragThreshold)
                    screenState.bar = false;
            } else if (Config.bar.position === "top") {
                if (dragY > Config.bar.dragThreshold)
                    screenState.bar = true;
                else if (dragY < -Config.bar.dragThreshold)
                    screenState.bar = false;
            } else if (Config.bar.position === "bottom") {
                if (dragY < -Config.bar.dragThreshold)
                    screenState.bar = true;
                else if (dragY > Config.bar.dragThreshold)
                    screenState.bar = false;
            }
        }

        if (panels.sidebar.offsetScale === 1) {
            // Show osd on hover
            const showOsd = inRightPanel(panels.osdWrapper, x, y);

            // Always update visibility based on hover if not in shortcut mode
            if (!osdShortcutActive) {
                screenState.osd = showOsd;
                root.panels.osd.hovered = showOsd;
            } else if (showOsd) {
                // If hovering over OSD area while in shortcut mode, transition to hover control
                osdShortcutActive = false;
                root.panels.osd.hovered = true;
            }

            const showSidebar = Config.bar.position === "right" ? pressed && dragStart.x < Math.max(Config.border.minThickness, panels.leftMargin + panels.sidebar.x + panels.sidebar.width) : pressed && dragStart.x > Math.min(screen.width - Config.border.minThickness, panels.leftMargin + panels.sidebar.x);

            // Hover no canto de cima à direita só mostra a aba; o clique nela abre o painel
            root.sidebarHandleHovered = !pressed && inSidebarTrigger(x, y);

            // Show/hide session on drag
            if (pressed && inRightPanel(panels.sessionWrapper, dragStart.x, dragStart.y) && withinPanelHeight(panels.sessionWrapper, x, y)) {
                const showThreshold = Config.bar.position === "right" ? Config.session.dragThreshold : -Config.session.dragThreshold;
                const hideThreshold = Config.bar.position === "right" ? -Config.session.dragThreshold : Config.session.dragThreshold;

                if (Config.bar.position === "right" ? dragX > showThreshold : dragX < showThreshold)
                    screenState.session = true;
                else if (Config.bar.position === "right" ? dragX < hideThreshold : dragX > hideThreshold)
                    screenState.session = false;

                // Show sidebar on drag if in session area and session is nearly fully visible
                const showSidebarThreshold = Config.bar.position === "right" ? Config.sidebar.dragThreshold : -Config.sidebar.dragThreshold;
                if (showSidebar && panels.session.offsetScale <= 0 && (Config.bar.position === "right" ? dragX > showSidebarThreshold : dragX < showSidebarThreshold))
                    screenState.sidebar = true;
            } else if (showSidebar && (Config.bar.position === "right" ? dragX > Config.sidebar.dragThreshold : dragX < -Config.sidebar.dragThreshold)) {
                // Show sidebar on drag if not in session area
                screenState.sidebar = true;
            }
        } else {
            const outOfSidebar = Config.bar.position === "right" ? x > panels.leftMargin + panels.sidebar.width * (1 - panels.sidebar.offsetScale) : x < screen.width - panels.sidebar.width * (1 - panels.sidebar.offsetScale);
            // Show osd on hover
            const showOsd = outOfSidebar && inRightPanel(panels.osdWrapper, x, y);

            // Always update visibility based on hover if not in shortcut mode
            if (!osdShortcutActive) {
                screenState.osd = showOsd;
                root.panels.osd.hovered = showOsd;
            } else if (showOsd) {
                // If hovering over OSD area while in shortcut mode, transition to hover control
                osdShortcutActive = false;
                root.panels.osd.hovered = true;
            }

            // Show/hide session on drag
            if (pressed && outOfSidebar && inRightPanel(panels.sessionWrapper, dragStart.x, dragStart.y) && withinPanelHeight(panels.sessionWrapper, x, y)) {
                const showThreshold = Config.bar.position === "right" ? Config.session.dragThreshold : -Config.session.dragThreshold;
                const hideThreshold = Config.bar.position === "right" ? -Config.session.dragThreshold : Config.session.dragThreshold;

                if (Config.bar.position === "right" ? dragX > showThreshold : dragX < showThreshold)
                    screenState.session = true;
                else if (Config.bar.position === "right" ? dragX < hideThreshold : dragX > hideThreshold)
                    screenState.session = false;
            }

            // Show/hide sidebar on hover
            root.sidebarHandleHovered = false;
            if (Config.sidebar.showOnHover && !pressed) {
                const inSidebarArea = inRightPanel(panels.sidebar, x, y) || inRightPanel(panels.sessionWrapper, x, y);
                if (!inSidebarArea)
                    screenState.sidebar = false;
            }

            // Hide sidebar on drag
            if (pressed && inRightPanel(panels.sidebar, dragStart.x, 0) && (Config.bar.position === "right" ? dragX < -Config.sidebar.dragThreshold : dragX > Config.sidebar.dragThreshold))
                screenState.sidebar = false;
        }

        // Gestos e hover na borda de baixo (launcher vs dock)
        if (Config.launcher.showOnHover) {
            // Launcher no hover
            if (!screenState.launcher && inBottomPanel(panels.launcher, x, y)) {
                screenState.launcher = true;
                screenState.dock = false;
                dockHideTimer.stop();
            }

            // Dock arrastando (quando o launcher usa hover)
            if (DockSettings.enabled && pressed && inBottomPanel(panels.dock, dragStart.x, dragStart.y) && !screenState.launcher) {
                if (dragY < -DockSettings.dragThreshold) {
                    dockHideTimer.stop();
                    screenState.dock = true;
                } else if (dragY > DockSettings.dragThreshold && !panels.dock.editMode) {
                    screenState.dock = false;
                }
            }
        } else {
            // Launcher arrastando
            if (pressed && inBottomPanel(panels.launcher, dragStart.x, dragStart.y) && withinPanelWidth(panels.launcher, x, y)) {
                if (dragY < -Config.launcher.dragThreshold) {
                    screenState.launcher = true;
                    screenState.dock = false;
                    dockHideTimer.stop();
                } else if (dragY > Config.launcher.dragThreshold) {
                    screenState.launcher = false;
                }
            }

            // Dock no hover (quando o launcher usa arrastar)
            if (DockSettings.enabled && DockSettings.showOnHover && !pressed) {
                const showDockHover = inBottomPanel(panels.dock, x, y) && !screenState.launcher;
                if (showDockHover) {
                    dockHideTimer.stop();
                    if (!screenState.dock)
                        screenState.dock = true;
                } else if (screenState.dock && !dockHideTimer.running && !panels.dock.contextMenuOpen && !panels.dock.editMode) {
                    dockHideTimer.start();
                }
            }
        }

        // Show dashboard on hover
        const showDashboard = Config.dashboard.showOnHover && inTopPanel(panels.dashboard, x, y);

        // Always update visibility based on hover if not in shortcut mode
        if (!dashboardShortcutActive) {
            screenState.dashboard = showDashboard;
        } else if (showDashboard) {
            // If hovering over dashboard area while in shortcut mode, transition to hover control
            dashboardShortcutActive = false;
        }

        // Show/hide dashboard on drag (for touchscreen devices)
        if (pressed && inTopPanel(panels.dashboard, dragStart.x, dragStart.y) && withinPanelWidth(panels.dashboard, x, y)) {
            if (dragY > Config.dashboard.dragThreshold)
                screenState.dashboard = true;
            else if (dragY < -Config.dashboard.dragThreshold)
                screenState.dashboard = false;
        }

        // Show popouts on hover
        if (inBarArea(x, y)) {
            bar.checkPopout(isBarHorizontal ? x : y);
        } else if ((!popouts.currentName.startsWith("traymenu") || ((popouts.current as StackView)?.depth ?? 0) <= 1) && !inLeftPanel(panels.popoutsWrapper, x, y)) {
            popouts.hasCurrent = false;
            bar.closeTray();
        }

        // Utilities: hover mostra a aba, o clique abre; sair de cima fecha
        const showUtilities = inUtilitiesTrigger(x, y);
        root.utilitiesHandleHovered = showUtilities && !screenState.utilities && !pressed;

        if (!utilitiesShortcutActive) {
            if (!showUtilities && screenState.utilities)
                screenState.utilities = false;
        } else if (showUtilities) {
            // If hovering over utilities area while in shortcut mode, transition to hover control
            utilitiesShortcutActive = false;
        }

        // If in shortcut mode, we only check if cursor is STILL in the area, but we DON'T update visibility
        // Instead, if it leaves the area, we exit shortcut mode
        if (utilitiesShortcutActive) {
            if (!(Config.bar.position === "bottom" ? inTopPanel(panels.utilities, x, y) : inBottomPanel(panels.utilities, x, y, true))) {
                utilitiesShortcutActive = false;
            }
        }
    }

    // Monitor individual visibility changes
    Connections {
        function onLauncherChanged() {
            // If launcher is hidden, clear shortcut flags for dashboard and OSD
            if (!root.screenState.launcher) {
                root.dashboardShortcutActive = false;
                root.osdShortcutActive = false;
                root.utilitiesShortcutActive = false;
                root.dockShortcutActive = false;

                // Also hide dashboard and OSD if they're not being hovered
                const inDashboardArea = root.inTopPanel(root.panels.dashboard, root.mouseX, root.mouseY);
                const inOsdArea = root.inRightPanel(root.panels.osdWrapper, root.mouseX, root.mouseY);

                if (!inDashboardArea) {
                    root.screenState.dashboard = false;
                }
                if (!inOsdArea) {
                    root.screenState.osd = false;
                    root.panels.osd.hovered = false;
                }
            }
        }

        function onDashboardChanged() {
            if (root.screenState.dashboard) {
                // Dashboard became visible, immediately check if this should be shortcut mode
                const inDashboardArea = root.inTopPanel(root.panels.dashboard, root.mouseX, root.mouseY);
                if (!inDashboardArea) {
                    root.dashboardShortcutActive = true;
                }
            } else {
                // Dashboard hidden, clear shortcut flag
                root.dashboardShortcutActive = false;
            }
        }

        function onOsdChanged() {
            if (root.screenState.osd) {
                // OSD became visible, immediately check if this should be shortcut mode
                const inOsdArea = root.inRightPanel(root.panels.osdWrapper, root.mouseX, root.mouseY);
                if (!inOsdArea) {
                    root.osdShortcutActive = true;
                }
            } else {
                // OSD hidden, clear shortcut flag
                root.osdShortcutActive = false;
            }
        }

        function onUtilitiesChanged() {
            if (root.screenState.utilities) {
                // Utilities became visible, immediately check if this should be shortcut mode
                const inUtilitiesArea = Config.bar.position === "bottom" ? root.inTopPanel(root.panels.utilities, root.mouseX, root.mouseY) : root.inBottomPanel(root.panels.utilities, root.mouseX, root.mouseY);
                if (!inUtilitiesArea) {
                    root.utilitiesShortcutActive = true;
                }
            } else {
                // Utilities hidden, clear shortcut flag
                root.utilitiesShortcutActive = false;
            }
        }

        function onDockChanged() {
            if (root.screenState.dock) {
                dockHideTimer.stop();
                const inDockArea = root.inBottomPanel(root.panels.dock, root.mouseX, root.mouseY);
                if (!inDockArea)
                    root.dockShortcutActive = true;
            } else {
                root.dockShortcutActive = false;
            }
        }

        target: root.screenState
    }

    component EdgeHandle: Item {
        id: handle

        required property bool shown
        required property bool vertical
        // Lado da tela em que a aba fica; a pílula é desenhada dentro da faixa da borda
        required property string edge
        readonly property real band: Math.max(Config.border.thickness, 4)
        readonly property real thickness: Math.max(3, Math.round(band * 0.5))
        readonly property real length: shown ? 72 : 32

        visible: opacity > 0
        opacity: shown ? 1 : 0
        z: 100

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }

        // Brilho suave na cor de destaque
        StyledRect {
            anchors.centerIn: pill
            width: pill.width + 6
            height: pill.height + 6
            radius: Tokens.rounding.full
            color: Qt.alpha(Colours.palette.m3primary, 0.3)
        }

        StyledRect {
            id: pill

            width: handle.vertical ? handle.thickness : handle.length
            height: handle.vertical ? handle.length : handle.thickness
            x: handle.edge === "right" ? handle.width - handle.band / 2 - width / 2 : handle.edge === "left" ? handle.band / 2 - width / 2 : (handle.width - width) / 2
            y: handle.edge === "bottom" ? handle.height - handle.band / 2 - height / 2 : handle.edge === "top" ? handle.band / 2 - height / 2 : (handle.height - height) / 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3primary

            Behavior on width {
                Anim {}
            }
            Behavior on height {
                Anim {}
            }
        }
    }

    EdgeHandle {
        id: sidebarHandle

        shown: root.sidebarHandleHovered && !root.screenState.sidebar && !root.fullscreen
        vertical: true
        edge: Config.bar.position === "right" ? "left" : "right"
        width: 22
        height: 96
        x: Config.bar.position === "right" ? 0 : root.width - width
        // Fixa no meio da zona de hover, como a aba do Utilities
        y: {
            const zoneBottom = Math.max(Config.sidebar.minHoverThreshold, root.panels.notifications.y + root.panels.notifications.height);
            return Math.max(Config.border.rounding, zoneBottom / 2 - height / 2);
        }
    }

    EdgeHandle {
        id: utilitiesHandle

        shown: root.utilitiesHandleHovered && !root.screenState.utilities && !root.fullscreen
        vertical: false
        edge: Config.bar.position === "bottom" ? "top" : "bottom"
        width: 110
        height: 22
        x: {
            const u = root.panels.utilities;
            const rb = root.panels.recordBar;
            // Gravando: centraliza na parte da faixa que sobra ao lado do mini painel
            if (rb.visible && Config.bar.position !== "right")
                return root.panels.leftMargin + (u.x + rb.x - Config.border.rounding) / 2 - width / 2;
            if (rb.visible)
                return root.panels.leftMargin + (rb.x + rb.width + Config.border.rounding + u.x + u.width) / 2 - width / 2;
            return root.panels.leftMargin + u.x + u.width / 2 - width / 2;
        }
        y: Config.bar.position === "bottom" ? 0 : root.height - height
    }
}
