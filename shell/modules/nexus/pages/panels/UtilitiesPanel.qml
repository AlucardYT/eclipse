pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.modules.nexus.common

PageBase {
    id: root

    function isToggleOn(id: string): bool {
        const item = Config.utilities.quickToggles.values.find(t => t.id === id);
        return item?.enabled ?? false;
    }

    function setToggleOn(id: string, on: bool): void {
        const list = GlobalConfig.utilities.quickToggles;
        for (let i = 0; i < list.count; i++) {
            const item = list.at(i);
            if (item.id === id) {
                item.enabled = on;
                return;
            }
        }
        list.insert({
            id,
            enabled: on
        });
    }

    title: Tr.tr("Utilitários")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // General
        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            last: true
            text: qsTr("Ativado")
            subtext: qsTr("Mostrar o painel de utilitários")
            configNode: root.targetConfig.utilities
            propertyName: "enabled"
            checked: root.targetConfig.utilities.enabled
            onToggled: {
                root.targetConfig.utilities.enabled = checked;
                root.targetConfig.save();
            }
        }

        // Cards
        SectionHeader {
            text: Tr.tr("Cartões")
        }

        ToggleRow {
            first: true
            text: qsTr("Manter acordado")
            subtext: qsTr("Mostrar o cartão de manter acordado")
            configNode: root.targetConfig.utilities.cards
            propertyName: "keepAwake"
            checked: root.targetConfig.utilities.cards.keepAwake
            onToggled: {
                root.targetConfig.utilities.cards.keepAwake = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Gravador de tela")
            subtext: qsTr("Mostrar o cartão do gravador de tela")
            configNode: root.targetConfig.utilities.cards
            propertyName: "recorder"
            checked: root.targetConfig.utilities.cards.recorder
            onToggled: {
                root.targetConfig.utilities.cards.recorder = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: qsTr("Atalhos rápidos")
            subtext: qsTr("Mostrar o cartão de atalhos rápidos")
            configNode: root.targetConfig.utilities.cards
            propertyName: "quickToggles"
            checked: root.targetConfig.utilities.cards.quickToggles
            onToggled: {
                root.targetConfig.utilities.cards.quickToggles = checked;
                root.targetConfig.save();
            }
        }

        // Quick toggles
        SectionHeader {
            text: Tr.tr("Atalhos rápidos")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Wi-Fi")
            subtext: Tr.tr("Ligar/desligar o Wi-Fi")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("wifi")
            onToggled: root.setToggleOn("wifi", checked)
        }

        ToggleRow {
            text: Tr.tr("Bluetooth")
            subtext: Tr.tr("Ligar/desligar o Bluetooth")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("bluetooth")
            onToggled: root.setToggleOn("bluetooth", checked)
        }

        ToggleRow {
            text: Tr.tr("Microfone")
            subtext: Tr.tr("Silenciar ou reativar a entrada padrão")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("mic")
            onToggled: root.setToggleOn("mic", checked)
        }

        ToggleRow {
            text: Tr.tr("Configurações")
            subtext: Tr.tr("Abrir a janela de configurações")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("settings")
            onToggled: root.setToggleOn("settings", checked)
        }

        ToggleRow {
            text: Tr.tr("Modo jogo")
            subtext: Tr.tr("Ligar/desligar modo jogo")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("gameMode")
            onToggled: root.setToggleOn("gameMode", checked)
        }

        ToggleRow {
            text: Tr.tr("Não perturbe")
            subtext: Tr.tr("Silenciar notificações")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("dnd")
            onToggled: root.setToggleOn("dnd", checked)
        }

        ToggleRow {
            last: true
            text: Tr.tr("VPN")
            subtext: Tr.tr("Conectar ou desconectar a VPN")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("vpn")
            onToggled: root.setToggleOn("vpn", checked)
        }

        ToggleRow {
            text: qsTr("Quick Share")
            subtext: qsTr("Enviar e receber arquivos por perto")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("quickshare")
            onToggled: root.setToggleOn("quickshare", checked)
        }

        ToggleRow {
            text: qsTr("Seletor de wallpaper")
            subtext: qsTr("Mostrar o seletor de wallpaper")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("wallpaper")
            onToggled: root.setToggleOn("wallpaper", checked)
        }

        ToggleRow {
            text: qsTr("Bad Apple")
            subtext: qsTr("Tocar a animação Bad Apple")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("badapple")
            onToggled: root.setToggleOn("badapple", checked)
        }

        ToggleRow {
            text: qsTr("Pausar wallpaper de vídeo")
            subtext: qsTr("Pausar ou retomar o wallpaper de vídeo")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("pauseWallpaper")
            onToggled: root.setToggleOn("pauseWallpaper", checked)
        }

        ToggleRow {
            last: true
            text: qsTr("Pausar PiP")
            subtext: qsTr("Pausar ou retomar o picture-in-picture")
            disabled: !Config.utilities.cards.quickToggles
            checked: root.isToggleOn("pipPause")
            onToggled: root.setToggleOn("pipPause", checked)
        }
    }
}
