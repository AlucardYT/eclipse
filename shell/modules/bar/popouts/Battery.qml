pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.services
import qs.i18n

ColumnLayout {
    id: root

    function formatSeconds(s: int): string {
        const day = Math.floor(s / 86400);
        const hr = Math.floor(s / 3600) % 24;
        const min = Math.floor(s / 60) % 60;

        let comps = [];
        if (day > 0)
            comps.push(Tr.trN("%n dia", "%n dias", day));
        if (hr > 0)
            comps.push(Tr.trN("%n hora", "%n horas", hr));
        if (min > 0)
            comps.push(Tr.trN("%n min", "%n min", min));

        return comps.join(Tr.trCtx(", ", "duration component separator"));
    }

    function powerProfileToString(p: int): string {
        if (p === PowerProfile.PowerSaver)
            return Tr.tr("Economia");
        if (p === PowerProfile.Performance)
            return Tr.tr("Desempenho");
        return Tr.tr("Equilibrado");
    }

    function perfDegradationToString(r: int): string {
        if (r === PerformanceDegradationReason.LapDetected)
            return Tr.tr("Notebook no colo");
        if (r === PerformanceDegradationReason.HighTemperature)
            return Tr.tr("Temperatura alta");
        return "";
    }

    required property var popouts
    property bool _isSidebarOpen: popouts && popouts.sidebarOpen && popouts.isHorizontal && popouts.currentSection === "end"

    spacing: Tokens.spacing.medium
    implicitWidth: Math.max(Tokens.sizes.bar.batteryWidth, _isSidebarOpen ? Tokens.sizes.sidebar.width - Tokens.padding.extraLargeIncreased : 0)

    PopoutHeader {
        text: UPower.displayDevice.isLaptopBattery ? Tr.tr("Bateria") : Tr.tr("Energia")
    }

    Surface {
        Layout.fillWidth: true
        implicitHeight: infoLayout.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        clip: true

        ColumnLayout {
            id: infoLayout

            width: parent.width - Tokens.padding.medium * 2
            x: Tokens.padding.medium
            y: Tokens.padding.medium
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: UPower.displayDevice.isLaptopBattery ? Tr.trCtx("Restante: %1%", "battery remaining").arg(Math.round(UPower.displayDevice.percentage * 100)) : Tr.tr("Nenhuma bateria detectada")
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: {
                    const dev = UPower.displayDevice;
                    if (!dev.isLaptopBattery)
                        return Tr.tr("Perfil de energia: %1").arg(root.powerProfileToString(PowerProfiles.profile));

                    if (UPower.onBattery) {
                        const time = root.formatSeconds(dev.timeToEmpty);
                        if (time)
                            return Tr.tr("Tempo restante: %1").arg(time);
                        return Tr.tr("Calculando tempo restante de bateria...");
                    }

                    if (dev.timeToFull > 0)
                        return Tr.tr("Tempo até carregar: %1").arg(root.formatSeconds(dev.timeToFull));
                    if (Math.round(dev.percentage * 100) === 100)
                        return Tr.tr("Carga completa!");
                    return Tr.tr("Calculando tempo até carregar...");
                }
                color: Colours.palette.m3onSurfaceVariant
                wrapMode: Text.WordWrap
            }
        }
    }

    Loader {
        Layout.alignment: Qt.AlignHCenter

        active: PowerProfiles.degradationReason !== PerformanceDegradationReason.None
        visible: active

        sourceComponent: StyledRect {
            implicitWidth: child.implicitWidth + Tokens.padding.medium * 2
            implicitHeight: child.implicitHeight + Tokens.padding.large

            color: Colours.palette.m3error
            radius: Tokens.rounding.medium

            Column {
                id: child

                anchors.centerIn: parent

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -font.pointSize / 10

                        text: "warning"
                        color: Colours.palette.m3onError
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        // TRANSLATORS: charger or thermal warning: the battery cannot draw full power
                        text: Tr.tr("Desempenho reduzido")
                        color: Colours.palette.m3onError
                        font: Tokens.font.title.small
                    }

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -font.pointSize / 10

                        text: "warning"
                        color: Colours.palette.m3onError
                    }
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter

                    text: root.perfDegradationToString(PowerProfiles.degradationReason)
                    color: Colours.palette.m3onError
                }
            }
        }
    }

    Surface {
        id: profiles

        Layout.alignment: Qt.AlignHCenter

        property string current: {
            const p = PowerProfiles.profile;
            if (p === PowerProfile.PowerSaver)
                return saver.icon;
            if (p === PowerProfile.Performance)
                return perf.icon;
            return balance.icon;
        }

        implicitWidth: saver.implicitHeight + balance.implicitHeight + perf.implicitHeight + Tokens.padding.medium * 2 + Tokens.spacing.largeIncreased * 2
        implicitHeight: Math.max(saver.implicitHeight, balance.implicitHeight, perf.implicitHeight) + Tokens.padding.small

        radius: Tokens.rounding.full

        StyledRect {
            id: indicator

            color: Colours.palette.m3primary
            radius: Tokens.rounding.full
            state: profiles.current

            states: [
                State {
                    name: saver.icon

                    Fill {
                        item: saver
                    }
                },
                State {
                    name: balance.icon

                    Fill {
                        item: balance
                    }
                },
                State {
                    name: perf.icon

                    Fill {
                        item: perf
                    }
                }
            ]

            transitions: Transition {
                AnchorAnim {}
            }
        }

        Profile {
            id: saver

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: Tokens.padding.extraSmall

            profile: PowerProfile.PowerSaver
            icon: "energy_savings_leaf"
        }

        Profile {
            id: balance

            anchors.centerIn: parent

            profile: PowerProfile.Balanced
            icon: "balance"
        }

        Profile {
            id: perf

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: Tokens.padding.extraSmall

            profile: PowerProfile.Performance
            icon: "rocket_launch"
        }
    }

    component Fill: AnchorChanges {
        required property Item item

        target: indicator
        anchors.left: item.left
        anchors.right: item.right
        anchors.top: item.top
        anchors.bottom: item.bottom
    }

    component Profile: Item {
        required property string icon
        required property int profile

        implicitWidth: icon.implicitHeight + Tokens.padding.small
        implicitHeight: icon.implicitHeight + Tokens.padding.small

        StateLayer {
            radius: Tokens.rounding.full
            color: profiles.current === parent.icon ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            onClicked: PowerProfiles.profile = parent.profile
        }

        MaterialIcon {
            id: icon

            anchors.centerIn: parent

            text: parent.icon
            fontStyle: Tokens.font.icon.large
            color: profiles.current === text ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
            fill: profiles.current === text ? 1 : 0

            Behavior on fill {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }
    }
}
