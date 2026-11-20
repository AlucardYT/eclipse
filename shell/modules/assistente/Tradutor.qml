pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Aba Tradutor do painel do assistente: traduz enquanto digita com o translate-shell
// (`trans -b`), sem chave nem conta.
Item {
    id: root

    readonly property var languages: [
        { code: "auto", name: Tr.tr("Detectar") },
        { code: "pt", name: Tr.tr("Português") },
        { code: "en", name: Tr.tr("Inglês") },
        { code: "es", name: Tr.tr("Espanhol") },
        { code: "fr", name: Tr.tr("Francês") },
        { code: "de", name: Tr.tr("Alemão") },
        { code: "it", name: Tr.tr("Italiano") },
        { code: "ja", name: Tr.tr("Japonês") },
        { code: "ko", name: Tr.tr("Coreano") },
        { code: "zh-CN", name: Tr.tr("Chinês") },
        { code: "ru", name: Tr.tr("Russo") },
        { code: "ar", name: Tr.tr("Árabe") }
    ]

    property string source: "auto"
    property string target: "pt"
    // "src" ou "dst" enquanto escolhe idioma
    property string picking: ""

    property string result: ""
    property string error: ""
    property string lastRequest: ""

    function langName(code: string): string {
        return languages.find(l => l.code === code)?.name ?? code;
    }

    function translate(): void {
        const text = input.text.trim();
        if (!text) {
            proc.running = false;
            result = "";
            error = "";
            return;
        }
        const req = `${source}|${target}|${text}`;
        if (req === lastRequest && !error)
            return;
        lastRequest = req;
        proc.running = false;
        proc.command = ["trans", "-b", "-no-autocorrect", "-s", source, "-t", target, "--", text];
        proc.running = true;
    }

    function swap(): void {
        if (source === "auto")
            return;
        const s = source;
        source = target;
        target = s;
        const r = result;
        if (r) {
            input.text = r;
            input.cursorPosition = input.length;
        }
    }

    onSourceChanged: debounce.restart()
    onTargetChanged: debounce.restart()

    Timer {
        id: debounce

        interval: 600
        onTriggered: root.translate()
    }

    Process {
        id: proc

        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.trim();
                if (out) {
                    root.result = out;
                    root.error = "";
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() && !root.result)
                    root.error = Tr.tr("Não deu para traduzir (sem internet?)");
            }
        }
        onExited: code => {
            if (code !== 0) {
                root.error = Tr.tr("Não deu para traduzir (sem internet?)");
                root.lastRequest = "";
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.medium

        // ---------- idiomas ----------
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            LangButton {
                which: "src"
                code: root.source
            }

            IconButton {
                type: IconButton.Text
                icon: "swap_horiz"
                disabled: root.source === "auto"
                onClicked: root.swap()
            }

            LangButton {
                which: "dst"
                code: root.target
            }
        }

        // lista de idiomas (abre ao clicar num dos botões acima)
        Flow {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small
            visible: root.picking !== ""

            Repeater {
                model: root.languages.filter(l => root.picking === "src" || l.code !== "auto")

                delegate: StyledRect {
                    id: chip

                    required property var modelData
                    readonly property bool selected: (root.picking === "src" ? root.source : root.target) === modelData.code

                    implicitWidth: chipText.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                    radius: Tokens.rounding.full
                    color: selected ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHigh

                    StateLayer {
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3onSurface
                        onClicked: {
                            if (root.picking === "src")
                                root.source = chip.modelData.code;
                            else
                                root.target = chip.modelData.code;
                            root.picking = "";
                        }
                    }

                    StyledText {
                        id: chipText

                        anchors.centerIn: parent
                        text: chip.modelData.name
                        font: Tokens.font.label.medium
                        color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    }
                }
            }
        }

        // ---------- texto de entrada ----------
        Card {
            Layout.fillHeight: true

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true

                TextArea {
                    id: input

                    placeholderText: Tr.tr("Digite ou cole o texto")
                    color: Colours.palette.m3onSurface
                    placeholderTextColor: Colours.palette.m3outline
                    font: Tokens.font.body.medium
                    wrapMode: Text.Wrap
                    selectByMouse: true
                    background: null
                    focus: true
                    onTextChanged: debounce.restart()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                StyledText {
                    Layout.fillWidth: true
                    text: input.length > 0 ? Tr.tr("%1 caracteres").arg(input.length) : ""
                    font: Tokens.font.label.small
                    color: Colours.palette.m3outline
                }

                IconButton {
                    type: IconButton.Text
                    icon: "content_paste"
                    onClicked: {
                        input.text = "";
                        input.paste();
                    }
                }

                IconButton {
                    type: IconButton.Text
                    icon: "close"
                    disabled: input.length === 0
                    onClicked: input.text = ""
                }
            }
        }

        // ---------- tradução ----------
        Card {
            Layout.fillHeight: true

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true

                TextArea {
                    readOnly: true
                    selectByMouse: true
                    wrapMode: Text.Wrap
                    background: null
                    text: root.error || root.result
                    placeholderText: Tr.tr("A tradução aparece aqui")
                    placeholderTextColor: Colours.palette.m3outline
                    color: root.error ? Colours.palette.m3error : Colours.palette.m3onSurface
                    font: Tokens.font.body.medium
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                StyledText {
                    Layout.fillWidth: true
                    text: proc.running ? Tr.tr("Traduzindo…") : root.result ? root.langName(root.target) : ""
                    font: Tokens.font.label.small
                    color: Colours.palette.m3outline
                }

                IconButton {
                    type: IconButton.Text
                    icon: "content_copy"
                    disabled: !root.result
                    onClicked: Quickshell.execDetached(["wl-copy", "--", root.result])
                }
            }
        }
    }

    component LangButton: StyledRect {
        id: lang

        required property string which
        required property string code
        readonly property bool open: root.picking === which

        Layout.fillWidth: true
        implicitHeight: langRow.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.full
        color: open ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer

        StateLayer {
            radius: Tokens.rounding.full
            color: Colours.palette.m3onSurface
            onClicked: root.picking = lang.open ? "" : lang.which
        }

        RowLayout {
            id: langRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            StyledText {
                text: root.langName(lang.code)
                font: Tokens.font.label.large
                color: lang.open ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
            }

            MaterialIcon {
                text: "expand_more"
                rotation: lang.open ? 180 : 0
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.small

                Behavior on rotation {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }
        }
    }

    component Card: StyledRect {
        default property alias content: cardLayout.data

        Layout.fillWidth: true
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainer

        ColumnLayout {
            id: cardLayout

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            spacing: Tokens.spacing.small
        }
    }
}
