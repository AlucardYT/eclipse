pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.containers
import qs.services
import qs.utils
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Apps")

    // padrão atual + apps que declaram suporte, por categoria (assets/scripts/apps_padrao.py)
    property var tipos: ({})
    readonly property string script: `${Quickshell.shellDir}/assets/scripts/apps_padrao.py`

    function nomeApp(id: string): string {
        if (!id)
            return Tr.tr("None");
        return DesktopEntries.applications.values.find(a => a.id === id)?.name ?? id;
    }

    function definirTipo(cat: string, app: DesktopEntry): void {
        root.tipos = Object.assign({}, root.tipos, {
            [cat]: Object.assign({}, root.tipos[cat], { padrao: app.id })
        });
        Quickshell.execDetached(["python3", root.script, "definir", cat, app.id]);
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Process {
            running: true
            command: ["python3", root.script, "listar"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        root.tipos = JSON.parse(text);
                    } catch (e) {}
                }
            }
        }

        // Library
        SectionHeader {
            first: true
            text: Tr.trCtx("Library", "app library")
        }

        NavRow {
            first: true
            last: true
            icon: "apps"
            text: Tr.tr("All apps")
            subtext: Tr.tr("Installed apps, favorites and hidden apps")
            onClicked: root.nState.openSubPage(1)
        }

        // Default applications
        SectionHeader {
            text: Tr.tr("Default applications")
        }

        DefaultRow {
            first: true
            icon: "terminal"
            label: Tr.trCtx("Terminal", "default app category")
            status: GlobalConfig.general.apps.terminal.join(" ")
            onSelected: app => GlobalConfig.general.apps.terminal = app.command
        }

        DefaultRow {
            icon: "volume_up"
            label: Tr.trCtx("Audio", "default app category")
            status: GlobalConfig.general.apps.audio.join(" ")
            onSelected: app => GlobalConfig.general.apps.audio = app.command
        }

        DefaultRow {
            icon: "play_circle"
            label: Tr.trCtx("Media playback", "default app category")
            status: GlobalConfig.general.apps.playback.join(" ")
            onSelected: app => GlobalConfig.general.apps.playback = app.command
        }

        DefaultRow {
            icon: "folder"
            label: Tr.trCtx("File manager", "default app category")
            status: GlobalConfig.general.apps.explorer.join(" ")
            onSelected: app => GlobalConfig.general.apps.explorer = app.command
        }

        // por tipo de arquivo (xdg mimeapps.list)
        Repeater {
            id: tiposRep

            model: [
                { id: "navegador", icon: "language", label: Tr.trCtx("Browser (links)", "default app category") },
                { id: "imagem", icon: "image", label: Tr.trCtx("Images", "default app category") },
                { id: "video", icon: "movie", label: Tr.trCtx("Videos", "default app category") },
                { id: "musica", icon: "music_note", label: Tr.trCtx("Music", "default app category") },
                { id: "texto", icon: "description", label: Tr.trCtx("Text files", "default app category") },
                { id: "codigo", icon: "code", label: Tr.trCtx("Code and scripts (HTML, JS, Python, shell…)", "default app category") },
                { id: "pdf", icon: "picture_as_pdf", label: Tr.trCtx("PDF and e-books", "default app category") },
                { id: "office", icon: "article", label: Tr.trCtx("Documents and spreadsheets", "default app category") },
                { id: "compactados", icon: "folder_zip", label: Tr.trCtx("Archives (ZIP, RAR, 7z, tar…)", "default app category") },
                { id: "torrent", icon: "download", label: Tr.trCtx("Torrents and magnet links", "default app category") },
                { id: "email", icon: "mail", label: Tr.trCtx("Email", "default app category") }
            ]

            DefaultRow {
                required property var modelData
                required property int index

                last: index === tiposRep.count - 1
                icon: modelData.icon
                label: modelData.label
                status: root.nomeApp(root.tipos[modelData.id]?.padrao ?? "")
                recomendados: root.tipos[modelData.id]?.suportam ?? []
                onSelected: app => root.definirTipo(modelData.id, app)
            }
        }

    }

    component DefaultRow: PopupRow {
        id: row

        readonly property int popupHeight: root.flickable.height - y + root.flickable.contentY - Tokens.padding.large - Tokens.padding.extraExtraLarge

        // apps que declaram suporte ao tipo vêm primeiro; os outros ficam esmaecidos
        property list<string> recomendados

        signal selected(app: DesktopEntry)

        keepPopupAsChild: {
            if (root.nState.animatingContainer || root.opacity < 1)
                return true;

            let p = root.parent;
            while (p && p.objectName !== "PageContainer")
                p = p.parent;
            return p?.opacity < 1;
        }
        popup.topMovement: Math.max(Tokens.sizes.nexus.minPopupHeight - popupHeight, Tokens.padding.large)

        Loader {
            anchors.centerIn: parent
            active: row.popup.animDriver > 0

            sourceComponent: VerticalFadeListView {
                id: list

                implicitWidth: Tokens.sizes.nexus.popupWidth
                implicitHeight: CUtils.clamp(row.popupHeight, Tokens.sizes.nexus.minPopupHeight, Tokens.sizes.nexus.maxPopupHeight)

                model: {
                    const apps = [...DesktopEntries.applications.values];
                    const favourited = new Set(apps.filter(a => Strings.testRegexList(GlobalConfig.launcher.favouriteApps, a.id)));
                    const rec = new Set(row.recomendados);
                    return apps.sort((a, b) => (rec.has(b.id) - rec.has(a.id)) || (favourited.has(b) - favourited.has(a)) || a.name.localeCompare(b.name));
                }

                delegate: StateLayer {
                    id: appItem

                    required property DesktopEntry modelData
                    required property int index

                    anchors.fill: undefined
                    anchors.left: list.contentItem.left
                    anchors.right: list.contentItem.right
                    implicitHeight: itemLayout.implicitHeight + itemLayout.anchors.margins * 2
                    radius: Tokens.rounding.small
                    opacity: row.recomendados.length === 0 || row.recomendados.includes(modelData.id) ? 1 : 0.55

                    onClicked: {
                        row.popup.open = false;
                        row.selected(modelData);
                    }

                    RowLayout {
                        id: itemLayout

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.medium
                        spacing: Tokens.spacing.medium

                        IconImage {
                            asynchronous: true
                            implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.8)
                            source: Quickshell.iconPath(appItem.modelData.icon, "image-missing")
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: appItem.modelData.name
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                visible: text
                                text: (appItem.modelData.comment || appItem.modelData.genericName) ?? ""
                                color: Colours.palette.m3outline
                                font: Tokens.font.label.small
                                elide: Text.ElideRight
                            }
                        }

                        MaterialIcon {
                            visible: Strings.testRegexList(GlobalConfig.launcher.favouriteApps, appItem.modelData.id)
                            text: "favorite"
                            fill: 1
                            color: Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.small
                        }
                    }
                }
            }
        }
    }
}
