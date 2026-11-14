pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.effects
import qs.services
import qs.i18n

MouseArea {
    id: root

    required property LazyLoader loader
    required property ShellScreen screen

    // region: arrastar livre | window: clica numa janela | circle: recorte redondo | full: tela inteira
    readonly property bool regionOnly: loader.searchMode || loader.textMode
    readonly property string mode: regionOnly ? "region" : loader.mode
    readonly property bool snapWindows: mode === "window"
    readonly property bool hasSelection: Math.abs(sx - ex) > 2 && Math.abs(sy - ey) > 2

    property bool onClient
    property bool editMode

    property real realBorderWidth: onClient ? Math.max(2, Hypr.options["general:border_size"] ?? 2) : 2
    property real realRounding: mode === "circle" ? Math.min(sw, sh) / 2 : onClient ? (Hypr.options["decoration:rounding"] ?? 0) : 0

    property real ssx
    property real ssy

    property real sx: 0
    property real sy: 0
    property real ex: screen.width
    property real ey: screen.height

    property real rsx: Math.min(sx, ex)
    property real rsy: Math.min(sy, ey)
    property real sw: Math.abs(sx - ex)
    property real sh: Math.abs(sy - ey)

    property list<var> clients: {
        const mon = Hypr.monitorFor(screen);
        if (!mon)
            return [];

        const special = mon.lastIpcObject?.specialWorkspace;
        const wsId = special?.name ? special.id : mon.activeWorkspace?.id;
        if (wsId === undefined)
            return [];

        return Hypr.toplevelsForWs(wsId).sort((a, b) => {
            // Pinned first, then fullscreen, then floating, then any other
            const ac = a?.lastIpcObject;
            const bc = b?.lastIpcObject;
            if (!ac || !bc)
                return !ac - !bc; // Missing IPC last
            return (bc.pinned - ac.pinned) || ((bc.fullscreen !== 0) - (ac.fullscreen !== 0)) || (bc.floating - ac.floating);
        });
    }

    function checkClientRects(x: real, y: real): void {
        if (!snapWindows)
            return;
        for (const client of clients) {
            if (!client)
                continue;

            const ipc = client.lastIpcObject;
            if (!ipc?.at || !ipc?.size)
                continue;

            let {
                at: [cx, cy],
                size: [cw, ch]
            } = ipc;
            cx -= screen.x;
            cy -= screen.y;
            if (cx <= x && cy <= y && cx + cw >= x && cy + ch >= y) {
                onClient = true;
                sx = cx;
                sy = cy;
                ex = cx + cw;
                ey = cy + ch;
                break;
            }
        }
    }

    // Seleção inicial de cada modo
    function applyMode(): void {
        onClient = false;
        if (mode === "full") {
            sx = 0;
            sy = 0;
            ex = screen.width;
            ey = screen.height;
        } else if (mode === "window") {
            const ipc = clients[0]?.lastIpcObject;
            if (ipc?.at && ipc?.size) {
                onClient = true;
                sx = ipc.at[0] - screen.x;
                sy = ipc.at[1] - screen.y;
                ex = sx + ipc.size[0];
                ey = sy + ipc.size[1];
            }
            checkClientRects(mouseX, mouseY);
        } else {
            // região/círculo: nada selecionado até arrastar
            sx = ex = mouseX || screen.width / 2;
            sy = ey = mouseY || screen.height / 2;
        }
    }

    function setMode(m: string): void {
        if (closeAnim.running || regionOnly)
            return;
        loader.mode = m;
        applyMode();
        // tela inteira não precisa de mais nada: já captura
        if (m === "full")
            capture();
    }

    function capture(): void {
        if (closeAnim.running || !hasSelection)
            return;
        if (root.loader.freeze) {
            save();
        } else {
            // esconde tudo (sombra, borda, barra) e captura a tela ao vivo
            overlay.visible = border.visible = chrome.visible = false;
            screencopy.visible = false;
            screencopy.active = true;
        }
    }

    function save(): void {
        const isSearch = root.loader.searchMode;
        const isText = root.loader.textMode;
        const circle = mode === "circle" && !isSearch;
        const tmpfile = isSearch
            ? Qt.resolvedUrl("/tmp/eclipse-search.png")
            // Em $XDG_RUNTIME_DIR (só o usuário lê) e apagado depois que o CLI copia
            : Qt.resolvedUrl(`${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/eclipse-picker-${Quickshell.processId}-${Date.now()}.png`);
        // valores finais (rsx/sw podem estar no meio da animação)
        const w = Math.floor(Math.abs(sx - ex));
        const h = Math.floor(Math.abs(sy - ey));
        CUtils.saveItem(screencopy, tmpfile, Qt.rect(Math.ceil(Math.min(sx, ex)), Math.ceil(Math.min(sy, ey)), w, h), path => {
            if (isSearch) {
                Quickshell.execDetached(["touch", "/tmp/eclipse-search.done"]);
            } else if (isText) {
                // OCR da área e copia o texto (o script apaga a imagem)
                Quickshell.execDetached([`${Quickshell.env("HOME")}/.local/bin/copiar-texto-tela`, "--file", path]);
            } else {
                const action = root.editMode ? "--edit" : "--save";
                if (circle) {
                    // recorte redondo: fundo transparente fora do círculo
                    const r = Math.min(w, h) / 2;
                    Quickshell.execDetached(["sh", "-c", 'magick "$1" \\( +clone -alpha off -fill black -colorize 100 -fill white -draw "circle $2,$3 $2,$4" \\) -alpha off -compose CopyOpacity -composite "$1"; eclipse screenshot "$5" --file "$1"; rm -f "$1"', "sh", path, String(w / 2), String(h / 2), String(h / 2 - r), action]);
                } else {
                    Quickshell.execDetached(["sh", "-c", 'eclipse screenshot "$2" --file "$1"; rm -f "$1"', "sh", path, action]);
                }
            }
            if (!isText)
                Audio.playCameraClick();
            closeAnim.start();
        });
    }

    onClientsChanged: checkClientRects(mouseX, mouseY)
    onModeChanged: applyMode()

    anchors.fill: parent
    opacity: 0
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.CrossCursor

    Component.onCompleted: {
        Hypr.extras.refreshOptions();

        // Break binding if frozen
        if (loader.freeze)
            clients = clients;

        opacity = 1;
        applyMode();
    }

    onPressed: event => {
        editMode = event.button === Qt.RightButton;
        ssx = event.x;
        ssy = event.y;
    }

    onReleased: {
        if (closeAnim.running)
            return;
        // clique sem arrastar em região/círculo: não há o que capturar
        if (!hasSelection)
            return;
        capture();
    }

    onPositionChanged: event => {
        const x = event.x;
        const y = event.y;

        if (pressed && mode !== "full") {
            if (mode === "window" && Math.abs(x - ssx) < 4 && Math.abs(y - ssy) < 4)
                return; // só um clique: mantém a janela escolhida
            onClient = false;
            sx = ssx;
            sy = ssy;
            if (mode === "circle") {
                const side = Math.max(Math.abs(x - ssx), Math.abs(y - ssy));
                ex = ssx + (x < ssx ? -side : side);
                ey = ssy + (y < ssy ? -side : side);
            } else {
                ex = x;
                ey = y;
            }
        } else if (!pressed) {
            checkClientRects(x, y);
        }
    }

    focus: true
    Keys.onEscapePressed: closeAnim.start()
    Keys.onPressed: event => {
        const modes = {
            [Qt.Key_1]: "region",
            [Qt.Key_2]: "window",
            [Qt.Key_3]: "circle",
            [Qt.Key_4]: "full"
        };
        if (modes[event.key]) {
            setMode(modes[event.key]);
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            capture();
            event.accepted = true;
        }
    }

    SequentialAnimation {
        id: closeAnim

        PropertyAction {
            target: root.loader
            property: "closing"
            value: true
        }
        ParallelAnimation {
            Anim {
                target: root
                property: "opacity"
                to: 0
                type: Anim.StandardLarge
            }
            Anim {
                target: root
                properties: "rsx,rsy"
                to: 0
            }
            Anim {
                target: root
                property: "sw"
                to: root.screen.width
            }
            Anim {
                target: root
                property: "sh"
                to: root.screen.height
            }
        }
        PropertyAction {
            target: root.loader
            property: "activeAsync"
            value: false
        }
    }

    Process {
        running: true
        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const pos = JSON.parse(text);
                root.checkClientRects(pos.x - root.screen.x, pos.y - root.screen.y);
            }
        }
    }

    Loader {
        id: screencopy

        asynchronous: true
        anchors.fill: parent

        active: root.loader.freeze

        sourceComponent: ScreencopyView {
            captureSource: root.screen

            onHasContentChanged: {
                if (hasContent && !root.loader.freeze) {
                    overlay.visible = border.visible = true;
                    root.save();
                }
            }
        }
    }

    // Escurece bem a tela fora da seleção, pra ficar óbvio que está no modo captura
    Rectangle {
        id: overlay

        anchors.fill: parent
        color: Qt.tint("#000000", Qt.alpha(Colours.palette.m3primary, 0.08))
        opacity: 0.55

        layer.enabled: true
        layer.effect: Mask {
            maskSource: selectionWrapper
            maskInverted: true
        }
    }

    Item {
        id: selectionWrapper

        anchors.fill: parent
        layer.enabled: true
        visible: false

        Rectangle {
            id: selectionRect

            radius: root.realRounding
            x: root.rsx
            y: root.rsy
            implicitWidth: root.sw
            implicitHeight: root.sh
        }
    }

    Rectangle {
        id: border

        visible: root.hasSelection
        color: "transparent"
        radius: root.realRounding > 0 ? root.realRounding + root.realBorderWidth : 0
        border.width: root.realBorderWidth
        border.color: Colours.palette.m3primary

        x: selectionRect.x - root.realBorderWidth
        y: selectionRect.y - root.realBorderWidth
        implicitWidth: selectionRect.implicitWidth + root.realBorderWidth * 2
        implicitHeight: selectionRect.implicitHeight + root.realBorderWidth * 2

        Behavior on border.color {
            CAnim {}
        }
    }

    // Barra de modos, dica e tamanho (some antes da captura)
    Item {
        id: chrome

        anchors.fill: parent

        // tamanho da seleção
        StyledRect {
            visible: root.hasSelection && root.mode !== "full"
            x: Math.min(Math.max(root.rsx, 8), root.width - width - 8)
            y: root.rsy + root.sh + 10 + height < root.height ? root.rsy + root.sh + 10 : root.rsy - height - 10
            implicitWidth: sizeText.implicitWidth + Tokens.padding.medium * 2
            implicitHeight: sizeText.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHigh

            StyledText {
                id: sizeText

                anchors.centerIn: parent
                text: `${Math.round(root.sw)} × ${Math.round(root.sh)}`
                font.pointSize: Tokens.font.body.small.pointSize
                color: Colours.palette.m3onSurface
            }
        }

        Column {
            visible: !root.regionOnly
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Tokens.padding.large * 2
            spacing: Tokens.spacing.small

            StyledRect {
                id: bar

                anchors.horizontalCenter: parent.horizontalCenter
                implicitWidth: barRow.implicitWidth + Tokens.padding.small * 2
                implicitHeight: barRow.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.full
                color: Colours.palette.m3surfaceContainer

                Elevation {
                    anchors.fill: parent
                    radius: parent.radius
                    z: -1
                    level: 3
                }

                Row {
                    id: barRow

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.small / 2

                    Repeater {
                        model: [
                            {
                                id: "region",
                                icon: "crop",
                                label: Tr.tr("Região")
                            },
                            {
                                id: "window",
                                icon: "select_window",
                                label: Tr.tr("Janela")
                            },
                            {
                                id: "circle",
                                icon: "circle",
                                label: Tr.tr("Círculo")
                            },
                            {
                                id: "full",
                                icon: "fullscreen",
                                label: Tr.tr("Tela inteira")
                            }
                        ]

                        StyledRect {
                            id: modeBtn

                            required property var modelData
                            required property int index
                            readonly property bool active: root.mode === modelData.id

                            implicitWidth: modeRow.implicitWidth + Tokens.padding.medium * 2
                            implicitHeight: modeRow.implicitHeight + Tokens.padding.small * 2
                            radius: Tokens.rounding.full
                            color: active ? Colours.palette.m3primary : "transparent"

                            Behavior on color {
                                CAnim {}
                            }

                            StateLayer {
                                radius: Tokens.rounding.full
                                color: modeBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                onClicked: root.setMode(modeBtn.modelData.id)
                            }

                            Row {
                                id: modeRow

                                anchors.centerIn: parent
                                spacing: Tokens.spacing.small

                                MaterialIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modeBtn.modelData.icon
                                    fill: modeBtn.active ? 1 : 0
                                    color: modeBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                    fontStyle: Tokens.font.icon.medium
                                }

                                StyledText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modeBtn.modelData.label
                                    color: modeBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                    font.pointSize: Tokens.font.body.medium.pointSize
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: 1
                        implicitHeight: barRow.height * 0.55
                        color: Colours.palette.m3outlineVariant
                    }

                    StyledRect {
                        implicitWidth: implicitHeight
                        implicitHeight: closeIcon.implicitHeight + Tokens.padding.small * 2
                        radius: Tokens.rounding.full
                        color: "transparent"

                        StateLayer {
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3onSurface
                            onClicked: closeAnim.start()
                        }

                        MaterialIcon {
                            id: closeIcon

                            anchors.centerIn: parent
                            text: "close"
                            color: Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.medium
                        }
                    }
                }
            }

            StyledRect {
                anchors.horizontalCenter: parent.horizontalCenter
                implicitWidth: hint.implicitWidth + Tokens.padding.medium * 2
                implicitHeight: hint.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.full
                color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.85)

                StyledText {
                    id: hint

                    anchors.centerIn: parent
                    color: Colours.palette.m3onSurfaceVariant
                    font.pointSize: Tokens.font.body.small.pointSize
                    text: {
                        const tail = Tr.tr("botão direito: editar · Esc: sair");
                        if (root.mode === "window")
                            return Tr.tr("Clique numa janela · ") + tail;
                        if (root.mode === "circle")
                            return Tr.tr("Arraste para recortar em círculo · ") + tail;
                        if (root.mode === "full")
                            return Tr.tr("Enter ou clique para capturar · ") + tail;
                        return Tr.tr("Arraste para selecionar · ") + tail;
                    }
                }
            }
        }
    }

    Behavior on opacity {
        Anim {
            type: Anim.StandardLarge
        }
    }

    Behavior on rsx {
        enabled: !root.pressed

        Anim {}
    }

    Behavior on rsy {
        enabled: !root.pressed

        Anim {}
    }

    Behavior on sw {
        enabled: !root.pressed

        Anim {}
    }

    Behavior on sh {
        enabled: !root.pressed

        Anim {}
    }
}
