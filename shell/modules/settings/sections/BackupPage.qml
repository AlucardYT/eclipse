pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.services
import qs.modules.settings
import qs.modules.settings.common
import qs.i18n

// Save every option and the modules that are on into a file, and bring it back:
// from the list of saved backups or from any file (another computer, a dotfiles repo).
PageBase {
    id: root

    property string pendingWrite
    property string pendingName
    property string confirming

    function stamp(): string {
        return Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss");
    }

    function save(suffix: string): void {
        pendingName = `eclipse-${stamp()}${suffix ? "-" + suffix : ""}.json`;
        pendingWrite = JSON.stringify(Settings.snapshot(), null, 2) + "\n";
        mkdir.running = true;
    }

    function restore(path: string): void {
        // Whatever happens, the current state can come back.
        save("before-restore");
        const r = Settings.restoreFile(String(path).replace(/^file:\/\//, ""));
        confirming = "";
        if (!r.ok)
            Toaster.toast(Tr.tr("Backup"), Tr.tr("This file is not an Eclipse backup."), "error");
        else
            Toaster.toast(Tr.tr("Backup restored"), r.changed === 1 ? Tr.tr("1 option changed.") : Tr.tr("%1 options changed.").arg(r.changed), "settings_backup_restore");
    }

    // The name carries the moment it was saved; the file date is the fallback.
    function when(name: string, modified: var): string {
        const m = name.match(/(\d{4})-(\d{2})-(\d{2})_(\d{2})-(\d{2})/);
        return m ? `${m[3]}/${m[2]}/${m[1]} ${m[4]}:${m[5]}` : Qt.formatDateTime(modified, "dd/MM/yyyy HH:mm");
    }

    title: Tr.tr("Backup")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.medium

        Process {
            id: mkdir

            command: ["mkdir", "-p", Settings.backupDir]
            onExited: code => {
                if (code === 0 && CUtils.writeFile(`${Settings.backupDir}/${root.pendingName}`, root.pendingWrite)) {
                    if (!root.pendingName.includes("before-restore"))
                        Toaster.toast(Tr.tr("Backup saved"), root.pendingName, "backup");
                } else {
                    Toaster.toast(Tr.tr("Backup"), Tr.tr("Could not write the backup."), "error");
                }
                root.pendingWrite = "";
            }
        }

        // Arms a restore button for a few seconds: one click to arm, another to do it.
        Timer {
            id: disarm

            interval: 4000
            onTriggered: root.confirming = ""
        }

        FileDialog {
            id: picker

            title: Tr.tr("Choose a backup")
            filterLabel: Tr.tr("Eclipse backups")
            filters: ["json"]
            onAccepted: path => root.restore(path)
        }

        FolderListModel {
            id: backups

            folder: `file://${Settings.backupDir}`
            nameFilters: ["*.json"]
            showDirs: false
            sortField: FolderListModel.Time
        }

        StyledText {
            Layout.fillWidth: true
            text: Tr.tr("A backup keeps every option on these pages and which modules are on. Wallpapers and images stay where they are: only their paths are saved.")
            font: Tokens.font.body.medium
            color: Colours.palette.m3onSurfaceVariant
            wrapMode: Text.WordWrap
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "backup"
                text: Tr.tr("Save a backup now")
                onClicked: root.save("")
            }

            IconTextButton {
                icon: "upload_file"
                text: Tr.tr("Restore from a file…")
                type: TextButton.Tonal
                onClicked: picker.open()
            }

            IconTextButton {
                icon: "folder_open"
                text: Tr.tr("Open the folder")
                type: TextButton.Text
                onClicked: Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && xdg-open \"$1\"", "sh", Settings.backupDir])
            }
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.small
            visible: backups.count === 0
            text: Tr.tr("No backups yet.")
            font: Tokens.font.body.medium
            color: Colours.palette.m3outline
        }

        Repeater {
            model: backups

            StyledRect {
                id: row

                required property string fileName
                required property string filePath
                required property var fileModified
                required property int fileSize
                required property int index

                readonly property bool auto: fileName.includes("before-restore")
                readonly property bool armed: root.confirming === filePath

                Layout.fillWidth: true
                implicitHeight: rowLayout.implicitHeight + Tokens.padding.medium * 2
                radius: index === 0 ? Tokens.rounding.large : Tokens.rounding.small
                color: SettingsUi.cardFill(false)

                RowLayout {
                    id: rowLayout

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    anchors.leftMargin: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: row.auto ? "history" : "draft"
                        color: row.auto ? Colours.palette.m3outline : SettingsUi.accent
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: row.auto ? Tr.tr("Before a restore, %1").arg(root.when(row.fileName, row.fileModified)) : root.when(row.fileName, row.fileModified)
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: `${row.fileName}  ·  ${Math.max(1, Math.round(row.fileSize / 1024))} KB`
                            font: Tokens.font.label.medium
                            color: Colours.palette.m3onSurfaceVariant
                            elide: Text.ElideMiddle
                        }
                    }

                    TextButton {
                        text: row.armed ? Tr.tr("Sure? Restore") : Tr.tr("Restore")
                        type: row.armed ? TextButton.Filled : TextButton.Tonal
                        onClicked: {
                            if (row.armed) {
                                root.restore(row.filePath);
                            } else {
                                root.confirming = row.filePath;
                                disarm.restart();
                            }
                        }
                    }

                    IconButton {
                        icon: "delete"
                        type: IconButton.Text
                        onClicked: CUtils.deleteFile(Qt.resolvedUrl(`file://${row.filePath}`))
                    }
                }
            }
        }
    }
}
