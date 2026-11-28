pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Eclipse.Components
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.modules.nexus
import qs.modules.bar.popouts as BarPopouts
import "../../background"
import qs.i18n

Surface {
    id: root

    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts

    readonly property var quickToggles: {
        const seenIds = new Set();
        return Config.utilities.quickToggles.values.filter(item => {
            if (!item.enabled)
                return false;
            if (seenIds.has(item.id))
                return false;
            seenIds.add(item.id);

            if (item.id === "vpn") {
                return GlobalConfig.utilities.vpn.selectedProvider.length > 0;
            }
            // Sem o hardware o atalho não faz nada: some (volta sozinho se aparecer um adaptador)
            if (item.id === "bluetooth")
                return !!Bluetooth.defaultAdapter; // qmllint disable unresolved-type
            if (item.id === "wifi")
                return Nmcli.wirelessInterfaces.length > 0;

            return true;
        });
    }

    // embutido em outro cartão (barra lateral): sem fundo, título nem margem
    property bool embedded: false

    readonly property int splitIndex: Math.ceil(quickToggles.length / 2)
    readonly property bool needExtraRow: quickToggles.length > 6

    implicitHeight: layout.implicitHeight + (embedded ? 0 : Tokens.padding.extraLargeIncreased)

    radius: Tokens.rounding.large
    color: embedded ? "transparent" : levelColour(level)
    rim: !embedded && Sunrice.rims

    // Os botões são criados junto com o painel e o ButtonRow só os distribui alguns quadros depois:
    // nesse meio-tempo apareciam empilhados por cima do título. O cartão só aparece já arrumado.
    // Verificado por timer: um binding em itemAt() às vezes era avaliado com o botão ainda nulo
    // e nunca mais reavaliado, deixando o cartão invisível.
    property bool laidOut
    opacity: laidOut ? 1 : 0

    Timer {
        running: !root.laidOut
        interval: 16
        repeat: true
        onTriggered: root.laidOut = row1.isLaidOut() && (!row2.visible || row2.isLaidOut())
    }

    // segurança: nunca deixar o cartão escondido
    Timer {
        running: !root.laidOut
        interval: 1000
        onTriggered: root.laidOut = true
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: root.embedded ? 0 : Tokens.padding.large
        spacing: root.embedded ? Tokens.spacing.small : Tokens.spacing.medium

        StyledText {
            visible: !root.embedded
            text: Tr.tr("Atalhos rápidos")
            font: Tokens.font.body.medium
        }

        QuickToggleRow {
            id: row1

            model: root.needExtraRow ? root.quickToggles.slice(0, root.splitIndex) : root.quickToggles
        }

        QuickToggleRow {
            id: row2

            visible: root.needExtraRow
            model: root.needExtraRow ? root.quickToggles.slice(root.splitIndex) : []
        }
    }

    component QuickToggleRow: ButtonRow {
        property alias model: repeater.model
        // distribuído = o último botão já saiu da posição inicial (x 0) e tem largura
        function isLaidOut(): bool {
            const last = repeater.count > 0 ? repeater.itemAt(repeater.count - 1) : null;
            return repeater.count === 0 || (!!last && last.width > 0 && (repeater.count === 1 || last.x > 0));
        }

        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        Repeater {
            id: repeater

            delegate: DelegateChooser {
                role: "id"

                DelegateChoice {
                    roleValue: "wifi"
                    delegate: Toggle {
                        icon: "wifi"
                        checked: Nmcli.wifiEnabled
                        onClicked: Nmcli.toggleWifi()
                    }
                }
                DelegateChoice {
                    roleValue: "bluetooth"
                    delegate: Toggle {
                        icon: "bluetooth"
                        checked: Bluetooth.defaultAdapter?.enabled ?? false // qmllint disable unresolved-type
                        onClicked: {
                            const adapter = Bluetooth.defaultAdapter; // qmllint disable unresolved-type
                            if (adapter)
                                adapter.enabled = !adapter.enabled;
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "mic"
                    delegate: Toggle {
                        icon: "mic"
                        checked: !Audio.sourceMuted
                        onClicked: {
                            const audio = Audio.source?.audio;
                            if (audio)
                                audio.muted = !audio.muted;
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "settings"
                    delegate: Toggle {
                        icon: "settings"
                        inactiveOnColour: Colours.palette.m3onSurfaceVariant
                        isToggle: false
                        onClicked: {
                            root.screenState.utilities = false;
                            WindowFactory.create();
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "gameMode"
                    // o modo jogo virou bloco na gaveta: aqui o atalho é a luz noturna (hyprsunset)
                    delegate: Toggle {
                        icon: "bedtime"
                        checked: HyprSunset.active
                        onClicked: HyprSunset.toggle(HyprSunset.temperature)
                    }
                }
                DelegateChoice {
                    roleValue: "dnd"
                    delegate: Toggle {
                        icon: "notifications_off"
                        checked: Notifs.dnd
                        onClicked: Notifs.dnd = !Notifs.dnd
                    }
                }
                DelegateChoice {
                    roleValue: "vpn"
                    delegate: Toggle {
                        icon: "vpn_key"
                        checked: VPN.connected && VPN.status.state !== "needs-auth" && VPN.status.state !== "error"
                        enabled: !VPN.connecting && !VPN.disconnecting
                        isToggle: VPN.status.state !== "needs-auth" && VPN.status.state !== "error"
                        inactiveOnColour: Colours.palette.m3onSurfaceVariant
                        onClicked: VPN.toggle()
                    }
                }
                DelegateChoice {
                    roleValue: "quickshare"
                    delegate: Toggle {
                        icon: "near_me"
                        checked: QuickShare.isEnabled
                        onClicked: {
                            const newState = !QuickShare.isEnabled;
                            QuickShare.setEnabled(newState);
                            QuickShare.setVisible(newState);
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "wallpaper"
                    delegate: Toggle {
                        icon: "wallpaper"
                        isToggle: false
                        inactiveOnColour: Colours.palette.m3onSurfaceVariant
                        onClicked: {
                            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}wallpaper `;
                            const visibilities = Visibilities.getForActive();
                            visibilities.launcher = true;
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "pauseWallpaper"
                    delegate: Toggle {
                        id: pauseWallpaperToggle

                        icon: "pause"
                        isToggle: true

                        checked: WallpaperPauser.manualPause || (Config.background && Config.background.videoWallpaperPaused)
                        onClicked: {
                            const newVal = !checked;
                            GlobalConfig.background.videoWallpaperPaused = newVal;
                            WallpaperPauser.manualPause = newVal;
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "pipPause"
                    delegate: Toggle {
                        icon: "picture_in_picture_alt"
                        isToggle: true

                        Component.onCompleted: checked = Qt.binding(() => GlobalConfig.services.pipPaused)
                        onClicked: {
                            GlobalConfig.services.pipPaused = !GlobalConfig.services.pipPaused;
                        }
                    }
                }
            }
        }
    }

    component Toggle: IconButton {
        inactiveColour: Colours.layer(Colours.palette.m3surfaceContainerHighest, 2)
        fillWidth: true
        isToggle: true
        isRound: true
        shapeMorph: true
    }
}
