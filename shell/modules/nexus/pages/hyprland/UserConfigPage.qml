import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Editor do ~/.config/caelestia/hypr-user.lua. Antes de salvar confere a sintaxe com luac
// (o Hyprland ignora o arquivo inteiro em silêncio se o Lua quebrar); depois recarrega
// o Hyprland e, se ele reclamar, deixa voltar pra versão anterior.
PageBase {
    id: root

    title: Tr.tr("Configuração do usuário")
    isSubPage: true
    scrollable: false

    readonly property string configPath: Quickshell.env("HOME") + "/.config/caelestia/hypr-user.lua"
    readonly property string backupPath: configPath + ".bak-nexus"
    readonly property string checkPath: Quickshell.env("XDG_RUNTIME_DIR") + "/nexus-hypr-user-check.lua"
    property string pending: ""
    property bool syntaxError: false

    property string savedText: ""
    property string errors: ""
    property bool applying: false
    property bool hasBackup: false
    readonly property bool dirty: editor.text !== savedText

    function load(): void {
        savedText = CUtils.fileExists(configPath) ? CUtils.readFile(configPath) : "";
        editor.text = savedText;
        hasBackup = CUtils.fileExists(backupPath);
    }

    function apply(content: string, backup: bool): void {
        if (backup && savedText !== "")
            CUtils.writeFile(backupPath, savedText);
        CUtils.writeFile(configPath, content);
        savedText = content;
        hasBackup = CUtils.fileExists(backupPath);
        errors = "";
        applying = true;
        reloadProc.running = true;
    }

    function save(): void {
        if (!dirty || applying)
            return;
        pending = editor.text;
        CUtils.writeFile(checkPath, pending);
        errors = "";
        syntaxError = false;
        applying = true;
        checkProc.running = true;
    }

    function restoreBackup(): void {
        if (!hasBackup)
            return;
        const old = CUtils.readFile(backupPath);
        editor.text = old;
        apply(old, false);
    }

    Component.onCompleted: load()

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.cappedWidth
        height: root.flickable.height
        spacing: Tokens.spacing.medium

        Process {
            id: checkProc

            command: ["sh", "-c", "luac -p \"$1\" 2>&1; rc=$?; rm -f \"$1\"; exit $rc", "sh", root.checkPath]
            stdout: StdioCollector {
                id: checkOut
            }
            onExited: code => {
                root.applying = false;
                if (code === 0) {
                    root.apply(root.pending, true);
                } else {
                    root.syntaxError = true;
                    // "luac: /caminho:12: msg" -> "Linha 12: msg"
                    root.errors = checkOut.text.trim().split("\n").map(l => l.replace(/^luac:\s*[^:]*:(\d+):\s*/, (m, n) => Tr.tr("Linha %1: ").arg(n))).join("\n") + "\n" + Tr.tr("Nada foi salvo.");
                }
            }
        }

        Process {
            id: reloadProc

            command: ["sh", "-c", "hyprctl reload >/dev/null; sleep 0.4; hyprctl configerrors"]
            stdout: StdioCollector {
                onStreamFinished: {
                    root.errors = text.trim();
                    root.applying = false;
                }
            }
        }

        // Barra de ações
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: root.applying ? "hourglass_top" : root.errors !== "" ? "error" : root.dirty ? "edit" : "check_circle"
                color: root.errors !== "" ? Colours.palette.m3error : root.dirty ? Colours.palette.m3tertiary : Colours.palette.m3primary
                fontStyle: Tokens.font.icon.medium
            }

            Column {
                Layout.fillWidth: true

                StyledText {
                    width: parent.width
                    text: root.applying ? Tr.tr("Aplicando...") : root.errors !== "" ? Tr.tr("Erro na configuração") : root.dirty ? Tr.tr("Alterações não salvas") : Tr.tr("Salvo e aplicado")
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }

                StyledText {
                    width: parent.width
                    text: "~/.config/caelestia/hypr-user.lua"
                    color: Colours.palette.m3outline
                    font: Tokens.font.label.small
                    elide: Text.ElideRight
                }
            }

            IconButton {
                icon: "open_in_new"
                type: IconButton.Text
                onClicked: Quickshell.execDetached(["xdg-open", root.configPath])
            }

            IconTextButton {
                icon: "undo"
                text: Tr.tr("Descartar")
                type: TextButton.Tonal
                disabled: !root.dirty || root.applying
                onClicked: root.load()
            }

            IconTextButton {
                icon: "save"
                text: Tr.tr("Salvar e aplicar")
                disabled: !root.dirty || root.applying
                onClicked: root.save()
            }
        }

        // Erros do Hyprland depois de aplicar
        StyledRect {
            Layout.fillWidth: true
            visible: root.errors !== ""
            implicitHeight: errRow.implicitHeight + Tokens.padding.medium * 2
            radius: Tokens.rounding.medium
            color: Colours.palette.m3errorContainer

            RowLayout {
                id: errRow

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                StyledText {
                    Layout.fillWidth: true
                    text: root.errors
                    color: Colours.palette.m3onErrorContainer
                    font: Tokens.font.mono.small
                    wrapMode: Text.Wrap
                    maximumLineCount: 6
                    elide: Text.ElideRight
                }

                IconTextButton {
                    visible: root.hasBackup && !root.syntaxError
                    icon: "history"
                    text: Tr.tr("Voltar versão anterior")
                    type: TextButton.Tonal
                    onClicked: root.restoreBackup()
                }
            }
        }

        // Editor
        StyledRect {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Tokens.rounding.medium
            color: Colours.tPalette.m3surfaceContainer
            clip: true

            TextMetrics {
                id: gutterMetrics

                font: editor.font
                text: "0"
            }

            // Números das linhas fora da área rolável: acompanham só a rolagem vertical
            Item {
                id: gutter

                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: Tokens.padding.small
                width: gutterMetrics.advanceWidth * Math.max(3, String(editor.lineCount).length + 1)
                clip: true

                Column {
                    y: editor.topPadding - editorFlick.contentY

                    Repeater {
                        model: editor.lineCount

                        StyledText {
                            required property int index

                            width: gutter.width
                            height: editor.lineHeight
                            horizontalAlignment: Text.AlignRight
                            text: index + 1
                            color: Colours.palette.m3outline
                            font: editor.font
                        }
                    }
                }
            }

            StyledFlickable {
                id: editorFlick

                anchors.left: gutter.right
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: Tokens.padding.small
                anchors.leftMargin: Tokens.padding.medium
                contentWidth: Math.max(width, editor.contentWidth + Tokens.padding.large)
                contentHeight: editor.implicitHeight
                flickableDirection: Flickable.AutoFlickIfNeeded

                StyledScrollBar.vertical: StyledScrollBar {
                    flickable: editorFlick
                }

                // Mantém o cursor visível enquanto digita
                function ensureVisible(r: rect): void {
                    if (contentX > r.x)
                        contentX = r.x;
                    else if (contentX + width <= r.x + r.width + Tokens.padding.large)
                        contentX = r.x + r.width + Tokens.padding.large - width;
                    if (contentY >= r.y)
                        contentY = r.y;
                    else if (contentY + height <= r.y + r.height)
                        contentY = r.y + r.height - height;
                }

                TextEdit {
                    id: editor

                    readonly property real lineHeight: lineCount > 0 ? (contentHeight / lineCount) : font.pixelSize

                    width: Math.max(editorFlick.width, contentWidth + Tokens.padding.large)
                    topPadding: Tokens.padding.small
                    bottomPadding: Tokens.padding.small
                    wrapMode: TextEdit.NoWrap
                    selectByMouse: true
                    persistentSelection: true
                    tabStopDistance: gutterMetrics.advanceWidth * 4
                    font: Tokens.font.mono.small
                    color: Colours.palette.m3onSurface
                    selectionColor: Colours.palette.m3primary
                    selectedTextColor: Colours.palette.m3onPrimary

                    onCursorRectangleChanged: editorFlick.ensureVisible(cursorRectangle)

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_S && (event.modifiers & Qt.ControlModifier)) {
                            root.save();
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Tab) {
                            editor.insert(editor.cursorPosition, "    ");
                            event.accepted = true;
                        }
                    }
                }
            }
        }
    }
}
