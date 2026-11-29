import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n

// Previsão (ex-"Weather Strip/Forecast" do ii): agora + os próximos 5 dias, no jeito da aba Clima.
Cartao {
    id: root

    implicitWidth: 460
    implicitHeight: col.implicitHeight + Tokens.padding.large * 2

    ColumnLayout {
        id: col

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: Weather.icon
                color: Colours.palette.m3secondary
                fontStyle: Tokens.font.icon.extraLarge
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: Weather.temp
                    color: Colours.palette.m3primary
                    font: Tokens.font.headline.small
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Weather.city ? `${Weather.description} · ${Weather.city}` : Weather.description
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }

            ColumnLayout {
                spacing: 0

                StyledText {
                    Layout.alignment: Qt.AlignRight
                    text: Tr.tr("Feels like %1").arg(Weather.feelsLike)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                }

                StyledText {
                    Layout.alignment: Qt.AlignRight
                    text: Tr.tr("Humidity %1%").arg(Weather.humidity)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            Repeater {
                model: Weather.forecast.slice(0, 5)

                Surface {
                    id: dia

                    required property int index
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: diaCol.implicitHeight + Tokens.padding.medium * 2
                    radius: Tokens.rounding.large
                    level: Surface.High

                    ColumnLayout {
                        id: diaCol

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.extraSmall

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: dia.index === 0 ? Tr.trCtx("Today", "forecast column") : new Date(dia.modelData.date).toLocaleDateString(Tr.locale, "ddd")
                            color: Colours.palette.m3primary
                            font: Tokens.font.label.large
                        }

                        MaterialIcon {
                            Layout.alignment: Qt.AlignHCenter
                            text: dia.modelData.icon
                            color: Colours.palette.m3secondary
                            fontStyle: Tokens.font.icon.large
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: `${Weather.formatTemp(dia.modelData.maxTempC, true)}`
                            font: Tokens.font.label.large
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: -Tokens.spacing.extraSmall
                            text: `${Weather.formatTemp(dia.modelData.minTempC, true)}`
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                        }
                    }
                }
            }
        }
    }
}
