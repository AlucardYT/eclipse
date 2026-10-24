pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// GIF solto em cima do jogo (como a imagem flutuante do end-4; padrão = kuru kuru).
// URLs são baixadas uma vez para ~/.cache/caelestia/painel/gifs. Scroll muda o tamanho.
// Com o painel aberto aparecem as miniaturas, + (colar URL ou caminho) e remover.
ColumnLayout {
    id: root

    readonly property var gifs: PainelConfig.gifs ?? []
    readonly property int index: Math.max(0, Math.min(PainelConfig.gifIndex, gifs.length - 1))
    readonly property string src: gifs[index] ?? ""
    readonly property string cacheDir: `${Quickshell.env("HOME")}/.cache/caelestia/painel/gifs`
    property string shown: ""
    property bool failed: false
    // escala ao vivo durante o scroll; salva no JSON depois de parar
    property real liveScale: PainelConfig.gifScale
    // lado da caixa do GIF: 100% = 300 px
    readonly property real side: Math.round(300 * liveScale)

    function isLocal(s: string): bool {
        return s.startsWith("/") || s.startsWith("file://") || s.startsWith("~/");
    }

    function localPath(s: string): string {
        if (s.startsWith("file://"))
            return decodeURIComponent(s.slice(7));
        if (s.startsWith("~/"))
            return Quickshell.env("HOME") + s.slice(1);
        if (isLocal(s))
            return s;
        return `${cacheDir}/${Qt.md5(s)}.gif`;
    }

    function load(): void {
        shown = "";
        failed = false;
        if (!src)
            return;
        if (isLocal(src)) {
            shown = localPath(src);
            return;
        }
        fetch.command = ["sh", "-c", '[ -s "$2" ] || { mkdir -p "$(dirname "$2")" && curl -fsSL --max-time 30 -o "$2.part" "$1" && mv "$2.part" "$2"; }', "sh", src, localPath(src)];
        fetch.running = true;
    }

    function add(s: string): void {
        s = s.trim();
        if (!s)
            return;
        PainelConfig.gifs = [...gifs, s];
        PainelConfig.gifIndex = PainelConfig.gifs.length - 1;
    }

    function removeCurrent(): void {
        const g = gifs.slice();
        g.splice(index, 1);
        PainelConfig.gifs = g;
        PainelConfig.gifIndex = Math.max(0, Math.min(index, g.length - 1));
    }

    spacing: Tokens.spacing.small
    onSrcChanged: load()
    Component.onCompleted: load()

    Process {
        id: fetch

        onExited: code => {
            if (code === 0)
                root.shown = root.localPath(root.src);
            else
                root.failed = true;
        }
    }

    Timer {
        id: saveScale

        interval: 400
        onTriggered: PainelConfig.gifScale = Math.round(root.liveScale * 100) / 100
    }

    Item {
        // caixa quadrada (1:1); o GIF fica centralizado dentro sem esticar
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: root.side
        implicitHeight: root.side

        Behavior on implicitWidth {
            Anim {}
        }

        Behavior on implicitHeight {
            Anim {}
        }

        AnimatedImage {
            id: gif

            anchors.fill: parent
            fillMode: Image.PreserveAspectFit
            source: root.shown ? `file://${root.shown}` : ""
            playing: visible
            asynchronous: true
            smooth: true
        }

        // carregando / sem GIF (só com o painel aberto; fixado não mostra nada)
        StyledText {
            anchors.centerIn: parent
            visible: Painel.open && gif.status !== AnimatedImage.Ready
            text: !root.src ? Tr.tr("Adicione um GIF") : root.failed || gif.status === AnimatedImage.Error ? Tr.tr("Não deu para carregar o GIF") : Tr.tr("Carregando…")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                root.liveScale = Math.max(0.1, Math.min(3, root.liveScale + (event.angleDelta.y > 0 ? 0.1 : -0.1)));
                saveScale.restart();
            }
        }
    }

    // miniaturas + adicionar/remover: abrem na setinha da janela (só com o painel aberto)
    Expander {
        expanded: Painel.open && !!PainelConfig.win("gif").expanded

        // miniaturas + adicionar/remover (só no painel aberto)
        RowLayout {
            Layout.bottomMargin: Tokens.padding.small
            spacing: Tokens.spacing.small

            Repeater {
                model: root.gifs

                delegate: StyledClippingRect {
                    id: thumb

                    required property string modelData
                    required property int index

                    implicitWidth: 40
                    implicitHeight: 40
                    radius: Tokens.rounding.small
                    color: thumb.index === root.index ? Colours.palette.m3secondaryContainer : Colours.layer(Colours.palette.m3surfaceContainer, 2)
                    border.width: thumb.index === root.index ? 2 : 0
                    border.color: Colours.palette.m3primary

                    Image {
                        id: thumbImg

                        anchors.fill: parent
                        anchors.margins: 3
                        // relê quando um download termina (root.shown muda)
                        source: root.shown === "" ? "" : `file://${root.localPath(thumb.modelData)}`
                        cache: false
                        sourceSize.width: 80
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        visible: thumbImg.status !== Image.Ready
                        text: "gif_box"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.small
                    }

                    StateLayer {
                        radius: thumb.radius
                        color: Colours.palette.m3onSurface
                        onClicked: PainelConfig.gifIndex = thumb.index
                    }
                }
            }

            IconButton {
                icon: "add"
                type: IconButton.Tonal
                isToggle: true
                checked: urlField.visible
                onClicked: {
                    urlField.visible = !urlField.visible;
                    if (urlField.visible)
                        urlField.forceActiveFocus();
                }
            }

            IconButton {
                visible: root.gifs.length > 0
                icon: "delete"
                type: IconButton.Text
                onClicked: root.removeCurrent()
            }
        }

        // tamanho do GIF (o scroll em cima dele também muda)
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: "photo_size_select_large"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.small
            }

            StyledSlider {
                Layout.fillWidth: true
                Layout.preferredWidth: 180
                from: 0.1
                to: 3
                value: root.liveScale
                // o StyledSlider avisa por interaction(posição 0–1)
                onInteraction: v => {
                    root.liveScale = Math.round((0.1 + v * 2.9) * 100) / 100;
                    saveScale.restart();
                }
            }

            StyledText {
                Layout.preferredWidth: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.liveScale * 100) + "%"
                font: Tokens.font.mono.small
            }
        }

        StyledTextField {
            id: urlField

            visible: false
            Layout.preferredWidth: 300
            Layout.bottomMargin: Tokens.padding.small
            placeholderText: Tr.tr("URL ou caminho do GIF")
            onAccepted: {
                root.add(text);
                text = "";
                visible = false;
            }
        }
    }
}
