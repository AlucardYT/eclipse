pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// Clipes pelo Vice (replay em memória; salva os últimos segundos no atalho dele ou aqui).
// Consulta o status só ao abrir e depois de cada ação.
ColumnLayout {
    id: root

    spacing: Tokens.spacing.medium
    Component.onCompleted: Vice.refresh()

    RowLayout {
        spacing: Tokens.spacing.small

        StyledRect {
            implicitWidth: 10
            implicitHeight: 10
            radius: Tokens.rounding.full
            color: Vice.ready ? Colours.palette.m3error : Vice.running ? Colours.palette.m3tertiary : Colours.palette.m3outline
        }

        ColumnLayout {
            spacing: 0

            StyledText {
                text: Vice.ready ? Tr.tr("Guardando o replay") : Vice.running ? Tr.tr("Vice iniciando…") : Tr.tr("Vice desligado")
                font: Tokens.font.body.medium
            }

            StyledText {
                text: Vice.running ? Tr.tr("%1 clipes · atalho %2").arg(Vice.clips).arg(Vice.clipKey || "F8") : PainelConfig.autoClips ? Tr.tr("Liga sozinho quando um jogo abre") : Tr.tr("Ligue para guardar os últimos segundos")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }
        }
    }

    RowLayout {
        spacing: Tokens.spacing.small

        IconTextButton {
            icon: "power_settings_new"
            text: Vice.running ? Tr.tr("Desligar") : Tr.tr("Ligar")
            type: IconTextButton.Tonal
            isToggle: true
            checked: Vice.running
            disabled: Vice.busy
            onClicked: Vice.running ? Vice.stop() : Vice.start()
        }

        IconTextButton {
            icon: "save"
            text: Tr.tr("Salvar clipe")
            disabled: !Vice.ready
            onClicked: Vice.clip()
        }

        IconButton {
            icon: "open_in_new"
            type: IconButton.Text
            disabled: !Vice.running
            onClicked: Vice.openUi()
        }
    }

    // últimos clipes da pasta do Vice
    Repeater {
        model: FolderListModel {
            id: files

            folder: `file://${Vice.output}`
            nameFilters: ["*.mp4", "*.mkv", "*.webm"]
            showDirs: false
            sortField: FolderListModel.Time
        }

        delegate: StyledRect {
            id: clipRow

            required property int index
            required property string fileName
            required property string filePath
            required property date fileModified

            visible: index < 4
            Layout.fillWidth: true
            implicitHeight: visible ? clipCol.implicitHeight + Tokens.padding.small * 2 : 0
            radius: Tokens.rounding.medium
            color: Colours.layer(Colours.palette.m3surfaceContainer, 2)

            RowLayout {
                id: clipCol

                anchors.fill: parent
                anchors.margins: Tokens.padding.small
                anchors.leftMargin: Tokens.padding.medium
                spacing: Tokens.spacing.small

                MaterialIcon {
                    text: "movie"
                    color: Colours.palette.m3primary
                    fontStyle: Tokens.font.icon.small
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: clipRow.fileName
                        font: Tokens.font.label.large
                        elide: Text.ElideMiddle
                    }

                    StyledText {
                        text: Qt.formatDateTime(clipRow.fileModified, "dd/MM hh:mm")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.small
                    }
                }
            }

            StateLayer {
                radius: clipRow.radius
                color: Colours.palette.m3onSurface
                onClicked: Quickshell.execDetached(["xdg-open", clipRow.filePath])
            }
        }
    }

    Item {
        implicitHeight: 1
        Layout.preferredWidth: 320
    }
}
