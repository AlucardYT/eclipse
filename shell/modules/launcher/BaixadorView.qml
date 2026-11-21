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

// Modo ">yt" do launcher (ou colar um link direto na busca): baixa vídeo/áudio
// do YouTube e dos outros sites do yt-dlp. Enter baixa, Tab troca o formato,
// ↑/↓ trocam a qualidade (vídeo).
Item {
    id: root

    required property string url
    required property ScreenState screenState
    // Vira "" depois de começar um download (o launcher limpa o link)
    signal iniciado

    property bool playlist: false
    readonly property bool linkOk: Baixador.ehLink(url)
    readonly property bool temPlaylist: linkOk && Baixador.temPlaylist(url)
    readonly property var formatoAtual: Baixador.formatos.find(f => f.id === Baixador.formato) ?? Baixador.formatos[0]
    readonly property bool ehVideo: formatoAtual.tipo === "video"

    // a lista do ContentList espera isso (sem itens = não mostra "Nenhum resultado")
    readonly property int count: 1
    readonly property var currentItem: null

    implicitHeight: col.implicitHeight

    function baixar(): void {
        if (!linkOk)
            return;
        Baixador.baixar(url, temPlaylist && playlist);
        playlist = false;
        iniciado();
    }

    // ↑/↓ do launcher (ele chama como se fosse uma lista): ↑ = mais qualidade
    function decrementCurrentIndex(): void {
        proximaQualidade(-1);
    }

    function incrementCurrentIndex(): void {
        proximaQualidade(1);
    }

    function proximoFormato(passo: int): void {
        const fs = Baixador.formatos;
        const i = fs.findIndex(f => f.id === Baixador.formato);
        Baixador.formato = fs[(i + passo + fs.length) % fs.length].id;
    }

    function proximaQualidade(passo: int): void {
        if (!ehVideo)
            return;
        const qs = Baixador.qualidades;
        const i = qs.findIndex(q => q.id === Baixador.qualidade);
        Baixador.qualidade = qs[Math.max(0, Math.min(qs.length - 1, i + passo))].id;
    }

    onUrlChanged: consulta.restart()
    Component.onCompleted: consulta.restart()

    Timer {
        id: consulta

        interval: 400
        onTriggered: Baixador.consultar(root.url)
    }

    // rola quando a lista de downloads passa da altura do launcher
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

            // ---------- o link: capa + título ----------
            StyledRect {
                Layout.fillWidth: true
                implicitHeight: infoRow.implicitHeight + Tokens.padding.medium * 2
                radius: Tokens.rounding.large
                color: Colours.tPalette.m3surfaceContainerHigh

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
                            text: !root.linkOk ? "link" : Baixador.infoCarregando ? "hourglass_top" : root.ehVideo ? "movie" : "music_note"
                            color: Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.large
                        }

                        Image {
                            id: capa

                            anchors.fill: parent
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            source: root.linkOk && Baixador.infoUrl === root.url.trim() ? (Baixador.info?.thumbnail ?? "") : ""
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
                                    return Tr.tr("Cole um link para baixar");
                                if (Baixador.info?.title)
                                    return Baixador.info.title;
                                if (Baixador.infoCarregando)
                                    return Tr.tr("Procurando o vídeo…");
                                return Baixador.infoErro || root.url;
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
                                    return Tr.tr("YouTube, YouTube Music, TikTok, Instagram, X, Twitch, SoundCloud e mais de mil sites");
                                const i = Baixador.info;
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
                            visible: Baixador.infoCarregando
                            implicitHeight: Tokens.rounding.extraSmall
                            indeterminate: true
                        }
                    }
                }
            }

            // ---------- formato ----------
            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Rotulo {
                    icone: "music_note"
                    texto: Tr.tr("Áudio")
                }

                Repeater {
                    model: Baixador.formatos.filter(f => f.tipo === "audio")

                    delegate: Chip {
                        required property var modelData

                        texto: modelData.nome
                        marcado: Baixador.formato === modelData.id
                        onClicado: Baixador.formato = modelData.id
                    }
                }

                Item {
                    Layout.preferredWidth: Tokens.spacing.medium
                }

                Rotulo {
                    icone: "movie"
                    texto: Tr.tr("Vídeo")
                }

                Repeater {
                    model: Baixador.formatos.filter(f => f.tipo === "video")

                    delegate: Chip {
                        required property var modelData

                        texto: modelData.nome
                        marcado: Baixador.formato === modelData.id
                        onClicado: Baixador.formato = modelData.id
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            // ---------- qualidade (só vídeo) ----------
            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small
                visible: root.ehVideo

                Rotulo {
                    icone: "high_quality"
                    texto: Tr.tr("Qualidade")
                }

                Repeater {
                    model: Baixador.qualidades

                    delegate: Chip {
                        required property var modelData

                        texto: modelData.nome
                        marcado: Baixador.qualidade === modelData.id
                        onClicado: Baixador.qualidade = modelData.id
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            // ---------- baixar ----------
            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                IconTextButton {
                    visible: root.temPlaylist
                    isToggle: true
                    checked: root.playlist
                    type: IconTextButton.Tonal
                    icon: "playlist_play"
                    text: Tr.tr("Playlist inteira")
                    onClicked: root.playlist = !root.playlist
                }

                IconTextButton {
                    type: IconTextButton.Text
                    icon: "folder_open"
                    text: Paths.shortenHome(Baixador.pasta)
                    onClicked: {
                        root.screenState.launcher = false;
                        Quickshell.execDetached(["xdg-open", Baixador.pasta]);
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                StyledText {
                    text: Tr.tr("Tab formato · ↑↓ qualidade")
                    visible: root.linkOk
                    font: Tokens.font.label.small
                    color: Colours.palette.m3outline
                }

                IconTextButton {
                    disabled: !root.linkOk
                    icon: "download"
                    text: Tr.tr("Baixar %1").arg(root.formatoAtual.nome)
                    onClicked: root.baixar()
                }
            }

            // ---------- downloads ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                visible: Baixador.jobs.length > 0

                StyledText {
                    Layout.fillWidth: true
                    text: Baixador.ativos > 0 ? Tr.tr("Baixando %1").arg(Baixador.ativos) : Tr.tr("Downloads")
                    font: Tokens.font.label.large
                    color: Colours.palette.m3onSurfaceVariant
                }

                IconTextButton {
                    visible: Baixador.jobs.length > Baixador.ativos
                    type: IconTextButton.Text
                    icon: "clear_all"
                    text: Tr.tr("Limpar")
                    onClicked: Baixador.limparTerminados()
                }
            }

            Repeater {
                model: Baixador.jobs.slice(0, 4)

                delegate: StyledRect {
                    id: jobItem

                    required property QtObject modelData
                    readonly property QtObject job: modelData

                    Layout.fillWidth: true
                    implicitHeight: jobRow.implicitHeight + Tokens.padding.small * 2
                    radius: Tokens.rounding.medium
                    color: Colours.tPalette.m3surfaceContainer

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
                                        return `${fmt} · ${Tr.tr("Convertendo…")}`;
                                    if (j.status === "baixando")
                                        return [fmt, `${Math.round(j.progresso * 100)}%`, j.velocidade, j.eta].filter(s => s).join(" · ");
                                    if (j.status === "pronto")
                                        return j.playlist ? `${fmt} · ${Tr.tr("%1 arquivos").arg(j.arquivos)}` : `${fmt} · ${Paths.shortenHome(j.arquivo)}`;
                                    if (j.status === "cancelado")
                                        return Tr.tr("Cancelado");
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
                            onClicked: jobItem.job.ativo ? jobItem.job.cancelar() : Baixador.remover(jobItem.job)
                        }
                    }
                }
            }
        }
    }

    component Rotulo: RowLayout {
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
