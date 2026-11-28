pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.effects
import qs.services
import qs.utils
import qs.i18n

Surface {
    id: root

    required property real rootHeight
    readonly property int cBoxSize: Tokens.font.body.medium.pointSize * 2

    implicitHeight: layout.implicitHeight + layout.anchors.topMargin + layout.anchors.margins
    radius: Tokens.rounding.extraLarge

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        anchors.topMargin: Tokens.padding.extraLarge
        anchors.bottomMargin: Tokens.padding.extraLarge

        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false
            spacing: Tokens.spacing.medium

            StyledRect {
                id: promptBox

                implicitWidth: prompt.implicitWidth + Tokens.padding.medium * 2
                implicitHeight: prompt.implicitHeight + Tokens.padding.small * 2

                color: Colours.palette.m3primary
                radius: Tokens.rounding.medium

                MonoText {
                    id: prompt

                    anchors.centerIn: parent
                    text: ">"
                    color: Colours.palette.m3onPrimary
                }
            }

            MonoText {
                Layout.fillWidth: true
                text: "eclipsefetch.sh"
                elide: Text.ElideRight
            }

            // Lado fixo (a altura do prompt). Antes a largura vinha da própria altura numa linha
            // que estica, e o ícone (implicitSize: height) devolvia essa altura para o layout:
            // em certos tamanhos o layout oscilava sem parar e congelava o shell (polish loop)
            WrappedLoader {
                Layout.preferredWidth: promptBox.implicitHeight
                Layout.preferredHeight: promptBox.implicitHeight
                Layout.alignment: Qt.AlignVCenter
                active: !iconLoader.active

                sourceComponent: SysInfo.isDefaultLogo ? eclipseLogo : distroIcon
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tokens.spacing.extraLarge

            // Lado fixo = altura das linhas de texto ao lado, não a altura que o layout dá à linha
            // (mesmo laço de cima: tamanho do logo → altura do fetch → altura da linha → logo)
            WrappedLoader {
                id: iconLoader

                readonly property real lado: infos.implicitHeight + infos.Layout.topMargin + infos.Layout.bottomMargin

                Layout.preferredWidth: lado
                Layout.preferredHeight: lado
                Layout.alignment: Qt.AlignVCenter
                active: root.width > Tokens.sizes.lock.largeLogoWidth

                sourceComponent: SysInfo.isDefaultLogo ? eclipseLogo : distroIcon
            }

            ColumnLayout {
                id: infos

                Layout.fillWidth: true
                Layout.topMargin: Tokens.padding.medium
                Layout.bottomMargin: iconLoader.active || colourRowLoader.active ? Tokens.padding.medium : 0
                spacing: Tokens.spacing.medium

                Repeater {
                    model: {
                        const items = [];
                        const hasBatt = UPower.displayDevice.isLaptopBattery;
                        const rHeight = root.rootHeight;

                        if (!hasBatt && rHeight > Tokens.sizes.lock.fetch4LinesHeight)
                            // TRANSLATORS: keep the label padded to 4 chars so the column stays aligned
                            items.push(Tr.tr("SO  : %1").arg(SysInfo.osPrettyName || SysInfo.osName));

                        if (rHeight > (hasBatt ? Tokens.sizes.lock.fetch4LinesHeight : Tokens.sizes.lock.fetch3LinesHeight))
                            // TRANSLATORS: keep the label padded to 4 chars so the column stays aligned
                            items.push(Tr.tr("WM  : %1").arg(SysInfo.wm));

                        if (!hasBatt || rHeight > Tokens.sizes.lock.fetch3LinesHeight)
                            // TRANSLATORS: keep the label padded to 4 chars so the column stays aligned
                            items.push(Tr.tr("USUÁRIO: %1").arg(SysInfo.user));

                        // TRANSLATORS: keep the label padded to 4 chars so the column stays aligned
                        items.push(Tr.tr("LIG : %1").arg(SysInfo.uptime));

                        if (hasBatt) {
                            const charging = [UPowerDeviceState.Charging, UPowerDeviceState.FullyCharged, UPowerDeviceState.PendingCharge].includes(UPower.displayDevice.state);
                            const pct = Math.round(UPower.displayDevice.percentage * 100);
                            // TRANSLATORS: keep the label padded to 4 chars, (+) marks charging
                            items.push(charging ? Tr.tr("BAT: (+) %1%").arg(pct) : Tr.tr("BAT: %1%").arg(pct));
                        }

                        return items;
                    }

                    MonoText {
                        required property string modelData

                        Layout.fillWidth: true
                        text: modelData
                        elide: Text.ElideRight
                    }
                }
            }
        }

        WrappedLoader {
            id: colourRowLoader

            Layout.topMargin: iconLoader.active ? Tokens.spacing.small : 0
            Layout.alignment: Qt.AlignHCenter
            active: root.rootHeight > Tokens.sizes.lock.showColourBoxRowHeight
            // a quantidade de cores vem da largura: a fileira não pode empurrar essa largura
            // (quantidade → largura → quantidade girava sem parar e congelava o shell)
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0

            sourceComponent: Item {
                implicitHeight: coloursRow.implicitHeight

                RowLayout {
                    id: coloursRow

                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Tokens.spacing.largeIncreased

                    Repeater {
                        model: CUtils.clamp(Math.floor((layout.width + coloursRow.spacing) / (root.cBoxSize + coloursRow.spacing)), 0, 8)

                        StyledRect {
                            required property int index

                            implicitWidth: implicitHeight
                            implicitHeight: root.cBoxSize
                            color: Colours.palette[`term${index}`]
                            radius: Tokens.rounding.medium
                        }
                    }
                }
            }
        }
    }

    Component {
        id: eclipseLogo

        Logo {
            width: height
        }
    }

    Component {
        id: distroIcon

        ColouredIcon {
            source: SysInfo.osLogo
            implicitSize: height
            colour: Colours.palette.m3primary
            layer.enabled: Config.lock.recolourLogo
        }
    }

    component WrappedLoader: Loader {
        asynchronous: true
        visible: active
    }

    component MonoText: StyledText {
        font: root.width > Tokens.sizes.lock.largeFontWidth ? Tokens.font.mono.medium : Tokens.font.mono.small
    }
}
