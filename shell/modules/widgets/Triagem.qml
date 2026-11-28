pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n

// "Tinder" dos widgets: mostra um widget do catálogo por vez e você diz sim (→, arrastar pra
// direita) ou não (←, arrastar pra esquerda). Os votos ficam em
// ~/.config/eclipse/widgets-triagem.json { votos: { <id>: "sim" | "nao" } }.
// Abre com `qs -c eclipse ipc call triagem abrir`.
Singleton {
    id: root

    property var janela: null

    function abrir(): void {
        if (janela) {
            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ window = "title:^Widgets: sim ou não$" })` : "focuswindow title:^Widgets: sim ou não$");
            return;
        }
        janela = comp.createObject(dummy);
    }

    function fechar(): void {
        janela?.destroy();
        janela = null;
    }

    QtObject {
        id: dummy
    }

    FileView {
        id: arquivo

        path: `${Paths.config}/widgets-triagem.json`
        watchChanges: false
        printErrors: false
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: dados

            property var votos: ({})
        }
    }

    readonly property var votos: dados.votos
    readonly property int sins: Object.values(dados.votos).filter(v => v === "sim").length
    readonly property int naos: Object.values(dados.votos).filter(v => v === "nao").length

    function votar(id: string, voto: string): void {
        const v = Object.assign({}, dados.votos);
        if (voto)
            v[id] = voto;
        else
            delete v[id];
        dados.votos = v;
    }

    Component {
        id: comp

        FloatingWindow {
            id: win

            // ordem: primeiro os que ainda não têm voto
            readonly property var fila: Widgets.catalogo
            property int indice: 0
            Component.onCompleted: indice = proximo(0)
            readonly property var atual: indice < fila.length ? fila[indice] : null
            property var historico: []

            function decidir(voto: string): void {
                if (!atual)
                    return;
                historico = [...historico, indice];
                root.votar(atual.id, voto);
                indice = proximo(indice + 1);
            }

            function proximo(de: int): int {
                for (let i = de; i < fila.length; i++)
                    if (!root.votos[fila[i].id])
                        return i;
                return fila.length;
            }

            function voltar(): void {
                if (!historico.length)
                    return;
                const i = historico[historico.length - 1];
                historico = historico.slice(0, -1);
                root.votar(fila[i].id, "");
                indice = i;
            }

            title: "Widgets: sim ou não"
            color: Colours.tPalette.m3surface
            surfaceFormat.opaque: false
            implicitWidth: 760
            implicitHeight: 760
            minimumSize.width: 600
            minimumSize.height: 640

            onVisibleChanged: if (!visible)
                root.fechar()
            onAtualChanged: carta.carregar()

            Item {
                anchors.fill: parent
                focus: true
                Keys.onLeftPressed: carta.jogar(-1)
                Keys.onRightPressed: carta.jogar(1)
                Keys.onPressed: ev => {
                    if (ev.key === Qt.Key_Backspace || ev.key === Qt.Key_Z)
                        win.voltar();
                    else if (ev.key === Qt.Key_Escape)
                        root.fechar();
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.large

                // ---------- cabeçalho ----------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "widgets"
                        color: Colours.palette.m3primary
                        fontStyle: Tokens.font.icon.large
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Widgets: sim ou não")
                        font: Tokens.font.title.large
                    }

                    Chip {
                        icone: "favorite"
                        texto: root.sins
                        cor: Colours.palette.m3primary
                    }

                    Chip {
                        icone: "close"
                        texto: root.naos
                        cor: Colours.palette.m3error
                    }
                }

                // progresso
                StyledRect {
                    Layout.fillWidth: true
                    implicitHeight: 6
                    radius: 3
                    color: Colours.tPalette.m3surfaceContainerHigh

                    StyledRect {
                        width: parent.width * Math.min(1, (root.sins + root.naos) / Math.max(1, win.fila.length))
                        height: parent.height
                        radius: 3
                        color: Colours.palette.m3primary

                        Behavior on width {
                            Anim {}
                        }
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Tr.tr("%1 de %2 · ← não · → sim · Backspace volta").arg(Math.min(root.sins + root.naos + 1, win.fila.length)).arg(win.fila.length)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                }

                // ---------- carta ----------
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Surface {
                        id: carta

                        readonly property real arraste: x - baseX
                        readonly property real baseX: (parent.width - width) / 2

                        function carregar(): void {
                            x = baseX;
                            opacity = 1;
                            rotation = 0;
                            if (win.atual)
                                previa.setSource(Qt.resolvedUrl(`tipos/${win.atual.arquivo}`), {
                                    isPreview: true
                                });
                            else
                                previa.source = "";
                        }

                        function jogar(lado: int): void {
                            if (!win.atual || voo.running)
                                return;
                            voo.lado = lado;
                            voo.start();
                        }

                        visible: !!win.atual
                        width: Math.min(parent.width, 560)
                        height: parent.height
                        x: baseX
                        radius: Tokens.rounding.extraLarge
                        level: Surface.High
                        rotation: arraste / 30
                        Component.onCompleted: carregar()

                        // sim/não aparecendo conforme arrasta
                        StyledRect {
                            anchors.fill: parent
                            radius: parent.radius
                            color: carta.arraste > 0 ? Colours.palette.m3primary : Colours.palette.m3error
                            opacity: Math.min(0.35, Math.abs(carta.arraste) / 400)
                            z: 2
                        }

                        MaterialIcon {
                            anchors.top: parent.top
                            anchors.margins: Tokens.padding.extraLarge
                            anchors.left: carta.arraste > 0 ? parent.left : undefined
                            anchors.right: carta.arraste < 0 ? parent.right : undefined
                            z: 3
                            text: carta.arraste > 0 ? "favorite" : "close"
                            fill: 1
                            color: carta.arraste > 0 ? Colours.palette.m3primary : Colours.palette.m3error
                            fontStyle: Tokens.font.icon.size(64).build()
                            opacity: Math.min(1, Math.abs(carta.arraste) / 120)
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Tokens.padding.large
                            spacing: Tokens.spacing.medium

                            // palco da prévia (sobre o wallpaper, como na área de trabalho)
                            StyledClippingRect {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: Tokens.rounding.large
                                color: Colours.palette.m3surfaceContainerLowest

                                Image {
                                    anchors.fill: parent
                                    source: Wallpapers.getThumbnailPath(Wallpapers.actualCurrent) ? Qt.resolvedUrl(Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    opacity: 0.8
                                }

                                Item {
                                    id: palco

                                    anchors.fill: parent
                                    anchors.margins: Tokens.padding.extraLarge

                                    Loader {
                                        id: previa

                                        readonly property real caber: item ? Math.min(1.4, palco.width / Math.max(1, item.implicitWidth), palco.height / Math.max(1, item.implicitHeight)) : 1

                                        anchors.centerIn: parent
                                        width: item?.implicitWidth ?? 0
                                        height: item?.implicitHeight ?? 0
                                        scale: caber
                                        enabled: false
                                    }

                                    StyledText {
                                        anchors.centerIn: parent
                                        visible: previa.status === Loader.Error
                                        text: Tr.tr("Não carregou")
                                        color: Colours.palette.m3error
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Tokens.spacing.small

                                StyledText {
                                    Layout.fillWidth: true
                                    text: win.atual?.nome ?? ""
                                    font: Tokens.font.title.medium
                                    elide: Text.ElideRight
                                }

                                Chip {
                                    texto: win.atual?.categoria ?? ""
                                    cor: Colours.palette.m3secondary
                                }

                                Chip {
                                    visible: (win.atual?.id ?? "").startsWith("cael_") || (win.atual?.id ?? "").startsWith("eclipse_")
                                    texto: "Caelestia"
                                    cor: Colours.palette.m3tertiary
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: win.atual?.descricao ?? ""
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.medium
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }

                        DragHandler {
                            id: puxar

                            yAxis.enabled: false
                            onActiveChanged: {
                                if (active)
                                    return;
                                if (carta.arraste > 140)
                                    carta.jogar(1);
                                else if (carta.arraste < -140)
                                    carta.jogar(-1);
                                else
                                    volta.start();
                            }
                        }

                        NumberAnimation {
                            id: volta

                            target: carta
                            property: "x"
                            to: carta.baseX
                            duration: 250
                            easing.type: Easing.OutBack
                        }

                        ParallelAnimation {
                            id: voo

                            property int lado: 1

                            onFinished: win.decidir(lado > 0 ? "sim" : "nao")

                            NumberAnimation {
                                target: carta
                                property: "x"
                                to: carta.baseX + voo.lado * 700
                                duration: 260
                                easing.type: Easing.InCubic
                            }

                            NumberAnimation {
                                target: carta
                                property: "opacity"
                                to: 0
                                duration: 260
                            }
                        }
                    }

                    // fim
                    ColumnLayout {
                        anchors.centerIn: parent
                        visible: !win.atual
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            Layout.alignment: Qt.AlignHCenter
                            text: "task_alt"
                            color: Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.size(72).build()
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Tr.tr("Acabou! %1 sim · %2 não").arg(root.sins).arg(root.naos)
                            font: Tokens.font.title.large
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Tr.tr("Pode fechar: os votos já estão salvos.")
                            color: Colours.palette.m3onSurfaceVariant
                        }
                    }
                }

                // ---------- botões ----------
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Tokens.spacing.large

                    IconButton {
                        icon: "close"
                        isRound: true
                        shapeMorph: true
                        font: Tokens.font.icon.large
                        padding: Tokens.padding.large
                        inactiveColour: Colours.palette.m3errorContainer
                        inactiveOnColour: Colours.palette.m3onErrorContainer
                        disabled: !win.atual
                        onClicked: carta.jogar(-1)
                    }

                    IconButton {
                        type: IconButton.Tonal
                        icon: "undo"
                        isRound: true
                        shapeMorph: true
                        disabled: win.historico.length === 0
                        onClicked: win.voltar()
                    }

                    IconButton {
                        icon: "favorite"
                        isRound: true
                        shapeMorph: true
                        font: Tokens.font.icon.large
                        padding: Tokens.padding.large
                        disabled: !win.atual
                        onClicked: carta.jogar(1)
                    }
                }
            }
        }
    }

    component Chip: StyledRect {
        id: chip

        property string icone: ""
        property var texto: ""
        property color cor

        implicitWidth: chipRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: chipRow.implicitHeight + Tokens.padding.small
        radius: Tokens.rounding.full
        color: Qt.alpha(cor, 0.18)

        Row {
            id: chipRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                visible: chip.icone !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: chip.icone
                fill: 1
                color: chip.cor
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.texto
                color: chip.cor
                font: Tokens.font.label.large
            }
        }
    }
}
