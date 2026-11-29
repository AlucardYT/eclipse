pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.containers
import qs.services
import qs.utils
import qs.i18n

Item {
    id: root

    required property string url
    required property ScreenState screenState
    signal iniciado

    property bool playlist: false
    readonly property bool linkOk: Downloader.ehLink(url)
    readonly property bool temPlaylist: linkOk && Downloader.temPlaylist(url)
    readonly property var formatoAtual: Downloader.formatos.find(f => f.id === Downloader.formato) ?? Downloader.formatos[0]
    readonly property bool ehVideo: formatoAtual.tipo === "video"

    readonly property int count: 1
    readonly property var currentItem: null

    implicitHeight: col.implicitHeight

    function baixar(): void {
        if (!linkOk)
            return;
        Downloader.baixar(url, temPlaylist && playlist);
        playlist = false;
        iniciado();
    }

    function decrementCurrentIndex(): void {
        proximaQualidade(-1);
    }

    function incrementCurrentIndex(): void {
        proximaQualidade(1);
    }

    function proximoFormato(passo: int): void {
        const fs = Downloader.formatos;
        const i = fs.findIndex(f => f.id === Downloader.formato);
        Downloader.formato = fs[(i + passo + fs.length) % fs.length].id;
    }

    function proximaQualidade(passo: int): void {
        if (!ehVideo)
            return;
        const qs = Downloader.qualidades;
        const i = qs.findIndex(q => q.id === Downloader.qualidade);
        Downloader.qualidade = qs[Math.max(0, Math.min(qs.length - 1, i + passo))].id;
    }

    onUrlChanged: consulta.restart()
    Component.onCompleted: consulta.restart()

    Timer {
        id: consulta

        interval: 400
        onTriggered: Downloader.consultar(root.url)
    }

    StyledFlickable {
        id: flick

        anchors.fill: parent
        contentHeight: col.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        ColumnLayout {
            id: col

            width: flick.width
            spacing: Tokens.spacing.medium

            Surface {
                Layout.fillWidth: true
                implicitHeight: infoRow.implicitHeight + Tokens.padding.medium * 2
                radius: Tokens.rounding.large
                level: Surface.High

                RowLayout {
                    id: infoRow

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    StyledClippingRect {
                        Layout.preferredWidth: 144
                        Layout.preferredHeight: 81
                        radius: Tokens.rounding.medium
                        color: Colours.tPalette.m3surfaceContainerHighest

                        MaterialIcon {
                            anchors.centerIn: parent
                            visible: capa.status !== Image.Ready
                            text: !root.linkOk ? "link" : Downloader.infoCarregando ? "hourglass_top" : root.ehVideo ? "movie" : "music_note"
                            color: Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.large
                        }

                        Image {
                            id: capa

                            anchors.fill: parent
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            source: root.linkOk && Downloader.infoUrl === root.url.trim() ? (Downloader.info?.thumbnail ?? "") : ""
                            sourceSize.width: 288
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.extraSmall

                        StyledText {
                            Layout.fillWidth: true
                            text: {
                                if (!root.linkOk)
                                    return Tr.tr("Paste a link to download");
                                if (Downloader.info?.title)
                                    return Downloader.info.title;
                                if (Downloader.infoCarregando)
                                    return Tr.tr("Looking up the video…");
                                return Downloader.infoErro || root.url;
                            }
                            font: Tokens.font.title.small
                            color: Colours.palette.m3onSurface
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: {
                                if (!root.linkOk)
                                    return Tr.tr("YouTube, YouTube Music, TikTok, Instagram, X, Twitch, SoundCloud and over a thousand sites");
                                const i = Downloader.info;
                                if (!i)
                                    return "";
                                return [i.uploader, i.duracao].filter(s => s).join(" · ");
                            }
                            visible: text !== ""
                            font: Tokens.font.body.small
                            color: Colours.palette.m3onSurfaceVariant
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                            maximumLineCount: 2
                        }

                        StyledProgressBar {
                            Layout.fillWidth: true
                            visible: Downloader.infoCarregando
                            implicitHeight: Tokens.rounding.extraSmall
                            indeterminate: true
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                FormatLabel {
                    icone: "music_note"
                    texto: Tr.tr("Audio")
                }

                Repeater {
                    model: Downloader.formatos.filter(f => f.tipo === "audio")

                    delegate: Chip {
                        required property var modelData

                        texto: modelData.nome
                        marcado: Downloader.formato === modelData.id
                        onClicado: Downloader.formato = modelData.id
                    }
                }

                Item {
                    Layout.preferredWidth: Tokens.spacing.medium
                }

                FormatLabel {
                    icone: "movie"
                    texto: Tr.tr("Video")
                }

                Repeater {
                    model: Downloader.formatos.filter(f => f.tipo === "video")

                    delegate: Chip {
                        required property var modelData

                        texto: modelData.nome
                        marcado: Downloader.formato === modelData.id
                        onClicado: Downloader.formato = modelData.id
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small
                visible: root.ehVideo

                FormatLabel {
                    icone: "high_quality"
                    texto: Tr.tr("Quality")
                }

                Repeater {
                    model: Downloader.qualidades

                    delegate: Chip {
                        required property var modelData

                        texto: modelData.nome
                        marcado: Downloader.qualidade === modelData.id
                        onClicado: Downloader.qualidade = modelData.id
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                IconTextButton {
                    visible: root.temPlaylist
                    isToggle: true
                    checked: root.playlist
                    type: IconTextButton.Tonal
                    icon: "playlist_play"
                    text: Tr.tr("Whole playlist")
                    onClicked: root.playlist = !root.playlist
                }

                IconTextButton {
                    type: IconTextButton.Text
                    icon: "folder_open"
                    text: Paths.shortenHome(Downloader.pasta)
                    onClicked: {
                        root.screenState.launcher = false;
                        Quickshell.execDetached(["xdg-open", Downloader.pasta]);
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                StyledText {
                    text: Tr.tr("Tab format · ↑↓ quality")
                    visible: root.linkOk
                    font: Tokens.font.label.small
                    color: Colours.palette.m3outline
                }

                IconTextButton {
                    disabled: !root.linkOk
                    icon: "download"
                    text: Tr.tr("Download %1").arg(root.formatoAtual.nome)
                    onClicked: root.baixar()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                visible: Downloader.jobs.length > 0

                StyledText {
                    Layout.fillWidth: true
                    text: Downloader.ativos > 0 ? Tr.tr("Downloading %1").arg(Downloader.ativos) : Tr.tr("Downloads")
                    font: Tokens.font.label.large
                    color: Colours.palette.m3onSurfaceVariant
                }

                IconTextButton {
                    visible: Downloader.jobs.length > Downloader.ativos
                    type: IconTextButton.Text
                    icon: "clear_all"
                    text: Tr.tr("Clear")
                    onClicked: Downloader.limparTerminados()
                }
            }

            Repeater {
                model: Downloader.jobs.slice(0, 4)

                delegate: Surface {
                    id: jobItem

                    required property QtObject modelData
                    readonly property QtObject job: modelData

                    Layout.fillWidth: true
                    implicitHeight: jobRow.implicitHeight + Tokens.padding.small * 2
                    radius: Tokens.rounding.medium

                    RowLayout {
                        id: jobRow

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.small
                        anchors.leftMargin: Tokens.padding.medium
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: {
                                const s = jobItem.job.status;
                                if (s === "pronto")
                                    return "check_circle";
                                if (s === "erro")
                                    return "error";
                                if (s === "cancelado")
                                    return "cancel";
                                if (s === "convertendo")
                                    return "transform";
                                return jobItem.job.tipo === "video" ? "movie" : "music_note";
                            }
                            color: jobItem.job.status === "erro" ? Colours.palette.m3error : jobItem.job.status === "pronto" ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.medium
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.spacing.extraSmall

                            StyledText {
                                Layout.fillWidth: true
                                text: jobItem.job.titulo
                                font: Tokens.font.body.medium
                                color: Colours.palette.m3onSurface
                                elide: Text.ElideRight
                            }

                            StyledProgressBar {
                                Layout.fillWidth: true
                                visible: jobItem.job.ativo
                                implicitHeight: Tokens.rounding.extraSmall
                                value: jobItem.job.progresso
                                indeterminate: jobItem.job.status === "convertendo" || jobItem.job.progresso <= 0
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: {
                                    const j = jobItem.job;
                                    const fmt = j.formato.toUpperCase() + (j.qualidade && j.qualidade !== "best" ? ` ${j.qualidade}p` : "");
                                    if (j.status === "convertendo")
                                        return `${fmt} · ${Tr.tr("Converting…")}`;
                                    if (j.status === "baixando")
                                        return [fmt, `${Math.round(j.progresso * 100)}%`, j.velocidade, j.eta].filter(s => s).join(" · ");
                                    if (j.status === "pronto")
                                        return j.playlist ? `${fmt} · ${Tr.tr("%1 files").arg(j.arquivos)}` : `${fmt} · ${Paths.shortenHome(j.arquivo)}`;
                                    if (j.status === "cancelado")
                                        return Tr.tr("Canceled");
                                    return j.erro;
                                }
                                font: Tokens.font.label.small
                                color: jobItem.job.status === "erro" ? Colours.palette.m3error : Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideMiddle
                            }
                        }

                        IconButton {
                            visible: jobItem.job.status === "pronto"
                            type: IconButton.Text
                            icon: "play_arrow"
                            onClicked: {
                                root.screenState.launcher = false;
                                jobItem.job.abrir();
                            }
                        }

                        IconButton {
                            visible: jobItem.job.status === "pronto"
                            type: IconButton.Text
                            icon: "folder_open"
                            onClicked: {
                                root.screenState.launcher = false;
                                jobItem.job.abrirPasta();
                            }
                        }

                        IconButton {
                            type: IconButton.Text
                            icon: jobItem.job.ativo ? "stop" : "close"
                            onClicked: jobItem.job.ativo ? jobItem.job.cancelar() : Downloader.remover(jobItem.job)
                        }
                    }
                }
            }
        }
    }

    component FormatLabel: RowLayout {
        property string icone
        property string texto

        spacing: Tokens.spacing.extraSmall

        MaterialIcon {
            text: parent.icone
            color: Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.small
        }

        StyledText {
            text: parent.texto
            font: Tokens.font.label.medium
            color: Colours.palette.m3onSurfaceVariant
        }
    }

    component Chip: StyledRect {
        id: chip

        property string texto
        property bool marcado
        signal clicado

        implicitWidth: chipText.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: marcado ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHigh

        StateLayer {
            radius: Tokens.rounding.full
            color: Colours.palette.m3onSurface
            onClicked: chip.clicado()
        }

        StyledText {
            id: chipText

            anchors.centerIn: parent
            text: chip.texto
            font: Tokens.font.label.medium
            color: chip.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
        }
    }
}
