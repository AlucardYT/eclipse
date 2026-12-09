pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.rows
import qs.components.controls
import qs.services
import qs.i18n

// Every language the shell speaks, how much of each is translated, and the way to fix one
// or start a new one. A translation is one JSON file: each English text as a key and its
// translation as the value. Editing writes it to ~/.config/eclipse/translations with every
// text of the template in it, keeping what is already translated, and opens it.
ColumnLayout {
    id: root

    property var template: ({})
    readonly property var keys: Object.keys(template).filter(k => !k.startsWith("@"))
    readonly property int total: keys.length
    readonly property var codeFormat: /^[a-z]{2,3}(_[A-Z]{2})?$/

    property var pending: null

    function filled(value: var): bool {
        return Array.isArray(value) ? value.some(v => !!v) : !!value;
    }

    function translatedIn(data: var): int {
        let n = 0;
        for (const k of keys)
            if (filled(data[k]))
                n++;
        return n;
    }

    function edit(code: string, shipped: var, user: var): void {
        // Written by hand to keep the template's order (an object would put "1", "2"… first).
        const entries = [["@language", user["@language"] || shipped["@language"] || Tr.languageName(code)], ["@authors", user["@authors"] ?? shipped["@authors"] ?? ""]];
        for (const k of keys)
            entries.push([k, filled(user[k]) ? user[k] : filled(shipped[k]) ? shipped[k] : template[k]]);
        pending = {
            path: `${Tr.userDir}/${code}.json`,
            text: "{\n" + entries.map(([k, v]) => ` ${JSON.stringify(k)}: ${JSON.stringify(v)}`).join(",\n") + "\n}\n"
        };
        makeDir.running = true;
    }

    function open(path: string): void {
        Quickshell.execDetached(["xdg-open", path]);
    }

    Layout.fillWidth: true
    spacing: Tokens.spacing.extraSmall / 2

    FileView {
        path: `${Tr.shippedDir}/template.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.template = Tr.parse(text(), path)
    }

    Process {
        id: makeDir

        command: ["mkdir", "-p", Tr.userDir]
        onExited: {
            if (!root.pending)
                return;
            writer.path = root.pending.path;
            writer.setText(root.pending.text);
            root.open(root.pending.path);
            root.pending = null;
        }
    }

    Process {
        id: openDir

        command: ["mkdir", "-p", Tr.userDir]
        onExited: root.open(Tr.userDir)
    }

    FileView {
        id: writer

        blockWrites: true
        printErrors: false
    }

    Repeater {
        model: Tr.languages

        ConnectedRect {
            id: row

            required property var modelData
            required property int index

            readonly property string code: modelData.code
            readonly property bool source: code === Tr.sourceLanguage
            readonly property bool inUse: code === Tr.language
            property var shipped: ({})
            property var user: ({})
            readonly property var merged: Object.assign({}, shipped, user)
            readonly property int done: source ? root.total : root.translatedIn(merged)
            readonly property real fraction: root.total > 0 ? done / root.total : 0
            readonly property string authors: user["@authors"] || shipped["@authors"] || ""

            first: index === 0
            Layout.fillWidth: true
            implicitHeight: layout.implicitHeight + Tokens.padding.medium * 2

            FileView {
                path: row.modelData.shipped && !row.source ? `${Tr.shippedDir}/${row.code}.json` : ""
                watchChanges: true
                printErrors: false
                onFileChanged: reload()
                onLoaded: row.shipped = Tr.parse(text(), path)
            }

            FileView {
                path: row.modelData.user ? `${Tr.userDir}/${row.code}.json` : ""
                watchChanges: true
                printErrors: false
                onFileChanged: reload()
                onLoaded: row.user = Tr.parse(text(), path)
            }

            RowLayout {
                id: layout

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                anchors.leftMargin: Tokens.padding.largeIncreased
                anchors.rightMargin: Tokens.padding.largeIncreased
                spacing: Tokens.spacing.large

                MaterialIcon {
                    text: row.inUse ? "check_circle" : "translate"
                    color: row.inUse ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                    fontStyle: Tokens.font.icon.small
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall

                    RowLayout {
                        spacing: Tokens.spacing.small

                        StyledText {
                            text: row.user["@language"] || row.shipped["@language"] || Tr.languageName(row.code)
                            font: Tokens.font.body.small
                        }

                        StyledText {
                            text: row.code
                            font: Tokens.font.label.small
                            color: Colours.palette.m3outline
                        }

                        Tag {
                            visible: row.inUse
                            text: Tr.tr("In use")
                            accent: true
                        }

                        Tag {
                            visible: row.source
                            text: Tr.tr("Original texts")
                        }

                        Tag {
                            visible: row.modelData.user
                            text: row.modelData.shipped ? Tr.tr("Edited by you") : Tr.tr("Yours")
                        }
                    }

                    StyledProgressBar {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 420
                        visible: !row.source
                        value: row.fraction
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: row.source ? Tr.tr("The texts every translation starts from") : Tr.tr("%1 of %2 texts translated (%3%)").arg(row.done).arg(root.total).arg(Math.floor(row.fraction * 100)) + (row.authors ? ` · ${row.authors}` : "")
                        font: Tokens.font.label.small
                        color: Colours.palette.m3onSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                TextButton {
                    visible: !row.inUse
                    text: Tr.tr("Use")
                    type: TextButton.Text
                    onClicked: Tr.languageSetting = row.code
                }

                TextButton {
                    visible: !row.source
                    text: row.modelData.user ? Tr.tr("Edit") : Tr.tr("Customize")
                    type: TextButton.Tonal
                    disabled: root.total === 0
                    onClicked: root.edit(row.code, row.shipped, row.user)
                }
            }
        }
    }

    ConnectedRect {
        Layout.fillWidth: true
        implicitHeight: newLayout.implicitHeight + Tokens.padding.medium * 2

        RowLayout {
            id: newLayout

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.large

            MaterialIcon {
                text: "add"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.small
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: Tr.tr("New translation")
                    font: Tokens.font.body.small
                }

                StyledText {
                    Layout.fillWidth: true
                    text: newCode.text && root.codeFormat.test(newCode.text) ? Tr.languageName(newCode.text) : Tr.tr("The language code, like es, fr, de or pt_PT")
                    font: Tokens.font.label.small
                    color: Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                }
            }

            StyledTextField {
                id: newCode

                Layout.preferredWidth: 140
                placeholderText: "es, fr, de…"
                validate: root.codeFormat
                onAccepted: create.clicked()
            }

            TextButton {
                id: create

                text: Tr.tr("Create")
                type: TextButton.Tonal
                disabled: !newCode.text || !newCode.valid || root.total === 0
                onClicked: {
                    if (disabled)
                        return;
                    root.edit(newCode.text, {}, {});
                    newCode.text = "";
                }
            }
        }
    }

    ConnectedRect {
        last: true
        Layout.fillWidth: true
        implicitHeight: folderLayout.implicitHeight + Tokens.padding.medium * 2

        RowLayout {
            id: folderLayout

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.large

            MaterialIcon {
                text: "folder_open"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.small
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("Translation files")
                    font: Tokens.font.body.small
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("Saved changes show up right away. Empty texts stay in English.")
                    font: Tokens.font.label.small
                    color: Colours.palette.m3onSurfaceVariant
                    wrapMode: Text.WordWrap
                }
            }

            TextButton {
                text: Tr.tr("Template")
                type: TextButton.Text
                onClicked: root.open(`${Tr.shippedDir}/template.json`)
            }

            TextButton {
                text: Tr.tr("Open folder")
                type: TextButton.Tonal
                onClicked: openDir.running = true
            }
        }
    }

    component Tag: StyledRect {
        property alias text: tagText.text
        property bool accent

        implicitWidth: tagText.implicitWidth + Tokens.padding.small * 2
        implicitHeight: tagText.implicitHeight + 4
        radius: Tokens.rounding.full
        color: accent ? Colours.palette.m3primaryContainer : Colours.tPalette.m3surfaceContainerHighest

        StyledText {
            id: tagText

            anchors.centerIn: parent
            font: Tokens.font.label.small
            color: parent.accent ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
        }
    }
}
