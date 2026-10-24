pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.nexus.common
import qs.modules.painel
import qs.i18n

// Painel de jogo (Super+G / Guide): liga, aparência, métricas e janelas.
// Edita ~/.config/caelestia/painel.json pelo singleton PainelConfig (o mesmo do `qs ipc call painel`).
PageBase {
    id: root

    title: Tr.tr("Painel de jogo")

    property string daemonState: ""

    function checkDaemon(): void {
        daemonProc.running = true;
    }

    Component.onCompleted: checkDaemon()

    component Chips: ConnectedRect {
        id: chips

        property string label
        property list<string> values
        property list<string> labels
        property string current
        signal picked(string value)

        Layout.fillWidth: true
        implicitHeight: chipCol.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: chipCol

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                text: chips.label
                font: Tokens.font.body.small
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: chips.labels

                    delegate: StyledRect {
                        id: chip

                        required property string modelData
                        required property int index
                        readonly property bool selected: chips.values[index] === chips.current

                        implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        StateLayer {
                            radius: chip.radius
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: chips.picked(chips.values[chip.index])
                        }

                        StyledText {
                            id: chipText

                            anchors.centerIn: parent
                            text: chip.modelData
                            font: Tokens.font.body.small
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Process {
            id: daemonProc

            command: ["systemctl", "--user", "is-active", "painel-daemon"]
            stdout: StdioCollector {
                onStreamFinished: root.daemonState = text.trim()
            }
        }

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Painel de jogo")
            subtext: PainelConfig.enabled ? Tr.tr("Super + G abre e fecha; Esc também fecha") : Tr.tr("Desativado: o atalho não faz nada")
            checked: PainelConfig.enabled
            onToggled: PainelConfig.enabled = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Botão Guide do controle")
            subtext: Tr.tr("Guide/PS/Xbox abre e fecha o painel (precisa do painel-daemon)")
            checked: PainelConfig.guideButton
            onToggled: PainelConfig.guideButton = checked
        }

        RowButton {
            Layout.fillWidth: true
            icon: root.daemonState === "active" ? "check_circle" : "error"
            text: Tr.tr("painel-daemon")
            subtext: root.daemonState === "active" ? Tr.tr("Rodando (controle, métricas e encerrar jogo)") : Tr.tr("Parado: clique para iniciar")
            onClicked: {
                Quickshell.execDetached(["systemctl", "--user", "restart", "painel-daemon"]);
                restartCheck.restart();
            }

            Timer {
                id: restartCheck

                interval: 800
                onTriggered: root.checkDaemon()
            }
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "sports_esports"
            text: Tr.tr("Abrir o painel agora")
            onClicked: Painel.show()
        }

        SectionHeader {
            text: Tr.tr("Aparência")
        }

        SliderRow {
            first: true
            Layout.fillWidth: true
            icon: "contrast"
            label: Tr.tr("Escurecer o jogo")
            property real live: -1
            value: live >= 0 ? live : PainelConfig.dim / 0.9
            valueLabel: Math.round((live >= 0 ? live * 0.9 : PainelConfig.dim) * 100) + "%"
            onMoved: v => live = v
            onReleased: {
                PainelConfig.dim = Math.round(live * 0.9 * 100) / 100;
                live = -1;
            }
        }

        SliderRow {
            last: true
            Layout.fillWidth: true
            icon: "gif_box"
            label: Tr.tr("Tamanho do GIF")
            property real live: -1
            value: live >= 0 ? live : (PainelConfig.gifScale - 0.1) / 2.9
            valueLabel: Math.round((live >= 0 ? 0.1 + live * 2.9 : PainelConfig.gifScale) * 100) + "%"
            onMoved: v => live = v
            onReleased: {
                PainelConfig.gifScale = Math.round((0.1 + live * 2.9) * 100) / 100;
                live = -1;
            }
        }

        SectionHeader {
            text: Tr.tr("Desempenho")
        }

        Chips {
            first: true
            last: true
            label: Tr.tr("Intervalo das métricas (só com a janela visível)")
            values: ["250", "500", "1000", "2000"]
            labels: ["250 ms", "500 ms", "1 s", "2 s"]
            current: String(PainelConfig.metricsInterval)
            onPicked: v => PainelConfig.metricsInterval = parseInt(v)
        }

        SectionHeader {
            text: Tr.tr("Quando um jogo abre")
        }

        InfoRow {
            first: true
            Layout.fillWidth: true
            icon: Painel.gameRunning ? "sports_esports" : "videogame_asset_off"
            label: Tr.tr("Jogo agora")
            value: Painel.gameRunning ? (Painel.gameName || Tr.tr("registrado no gamemode")) : Tr.tr("nenhum")
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Não perturbe automático")
            subtext: Tr.tr("Liga ao abrir o jogo e desliga ao fechar")
            checked: PainelConfig.autoDnd
            onToggled: PainelConfig.autoDnd = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Clipes automáticos (Vice)")
            subtext: Tr.tr("Liga o replay do Vice quando o jogo abre")
            checked: PainelConfig.autoClips
            onToggled: PainelConfig.autoClips = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            enabled: PainelConfig.autoClips
            text: Tr.tr("Desligar o Vice ao fechar o jogo")
            subtext: Tr.tr("Só se foi o painel que ligou")
            checked: PainelConfig.stopClipsOnExit
            onToggled: PainelConfig.stopClipsOnExit = checked
        }

        // lista de apps: regex da classe da janela (hyprctl clients mostra a classe)
        Repeater {
            model: PainelConfig.games ?? []

            delegate: TextFieldRow {
                id: gameRow

                required property string modelData
                required property int index

                Layout.fillWidth: true
                label: Tr.tr("Jogo %1").arg(index + 1)
                subtext: Tr.tr("Classe da janela (regex); vazio remove")
                value: modelData
                onEditingFinished: v => {
                    const g = (PainelConfig.games ?? []).slice();
                    if (v.trim() === "")
                        g.splice(gameRow.index, 1);
                    else
                        g[gameRow.index] = v.trim();
                    PainelConfig.games = g;
                }
            }
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "add"
            text: Tr.tr("Adicionar o app focado agora")
            subtext: Painel.lastClass ? Painel.lastClass : Tr.tr("Foque o jogo e volte aqui")
            disabled: !Painel.lastClass
            onClicked: {
                const re = "^" + Painel.lastClass.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + "$";
                if (!(PainelConfig.games ?? []).includes(re))
                    PainelConfig.games = [...(PainelConfig.games ?? []), re];
            }
        }

        SectionHeader {
            text: Tr.tr("Janelas")
        }

        Repeater {
            model: Object.keys(Painel.windowDefs)

            delegate: ToggleRow {
                id: winRow

                required property string modelData
                required property int index

                first: index === 0
                Layout.fillWidth: true
                text: Painel.windowDefs[modelData].title
                subtext: PainelConfig.win(modelData).pinned ? Tr.tr("Aberta e fixada") : Tr.tr("Aberta no painel")
                checked: Painel.winOpen(modelData)
                onToggled: PainelConfig.setWin(modelData, { open: checked })
            }
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "restart_alt"
            text: Tr.tr("Restaurar posições")
            subtext: Tr.tr("Volta todas as janelas para o lugar padrão")
            onClicked: PainelConfig.resetPositions()
        }
    }
}
