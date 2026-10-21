pragma ComponentBehavior: Bound

import qs.modules.end4.services
import qs.modules.end4.common
import qs.modules.end4.common.functions
import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

ColumnLayout {
    id: clockColumn
    spacing: 4

    readonly property var digitalOptions: Config.options.background.widgets.clock.digital
    readonly property var quoteOptions: Config.options.background.widgets.clock.quote
    property bool isVertical: digitalOptions.vertical
    property color colText: Appearance.colors.colOnSecondaryContainer
    property var textHorizontalAlignment: Text.AlignHCenter

    // Cores por parte (ClockWidget manda todas iguais a colText fora do modo "split")
    property color colHours: colText
    property color colMinutes: colText
    property color colDate: colText
    property color colQuote: colText
    property bool splitTime: false
    property bool gradientMode: false
    property color colGradientFrom: colText
    property color colGradientTo: colText
    readonly property string gradientDirection: digitalOptions.gradient.direction

    readonly property bool showQuote: quoteOptions.enable && quoteOptions.text.length > 0
    readonly property bool quoteInBox: showQuote && quoteOptions.background

    // Itálico: fontes com eixo slnt (Google Sans Flex) inclinam pelo eixo, as outras pela variante itálica
    readonly property bool italic: digitalOptions.font.italic
    readonly property bool fontHasSlant: digitalOptions.font.family.includes("Flex")

    // Sombra: "none", "raised" (dura), "outline" (contorno), "soft" (desfocada)
    readonly property string shadowStyle: digitalOptions.shadowStyle
    readonly property string shadowColorMode: digitalOptions.shadowColorMode
    property color colShadowCustom: "black"
    readonly property color colShadowBase: shadowColorMode === "dark" ? "black"
        : shadowColorMode === "light" ? "white"
        : shadowColorMode === "custom" ? colShadowCustom
        : colHours.hslLightness < 0.5 ? ColorUtils.colorWithLightness(colHours, 0.92) : "black"
    readonly property color colShadow: Qt.rgba(colShadowBase.r, colShadowBase.g, colShadowBase.b, digitalOptions.shadowOpacity)
    readonly property real shadowRadians: digitalOptions.shadowAngle * Math.PI / 180
    // Só o contorno é estilo de texto; no degradê o texto vira máscara e o contorno seria pintado junto
    readonly property int textStyle: shadowStyle === "outline" && !gradientMode ? Text.Outline : Text.Normal

    readonly property int timeSplitIndex: DateTime.time.indexOf(":")

    // Sombra (dura ou suave) fica num layer de fora e o degradê num de dentro, para os dois efeitos não brigarem
    Item {
        id: shadowBox
        Layout.fillWidth: true
        implicitWidth: textColumn.implicitWidth
        implicitHeight: textColumn.implicitHeight

        layer.enabled: clockColumn.shadowStyle === "soft" || clockColumn.shadowStyle === "raised"
        layer.effect: DropShadow {
            readonly property bool soft: clockColumn.shadowStyle === "soft"
            radius: soft ? clockColumn.digitalOptions.shadowSize : 0
            samples: soft ? Math.min(64, radius * 2 + 1) : 1
            spread: soft ? clockColumn.digitalOptions.shadowSpread : 0
            horizontalOffset: Math.round(Math.cos(clockColumn.shadowRadians) * clockColumn.digitalOptions.shadowDistance)
            verticalOffset: Math.round(Math.sin(clockColumn.shadowRadians) * clockColumn.digitalOptions.shadowDistance)
            color: clockColumn.colShadow
            transparentBorder: true
        }

        ColumnLayout {
            id: textColumn
            width: parent.width
            spacing: clockColumn.spacing

            layer.enabled: clockColumn.gradientMode
            layer.effect: LinearGradient {
                start: Qt.point(0, 0)
                end: clockColumn.gradientDirection === "vertical" ? Qt.point(0, height)
                    : clockColumn.gradientDirection === "diagonal" ? Qt.point(width, height)
                    : Qt.point(width, 0)
                gradient: Gradient {
                    GradientStop { position: 0; color: clockColumn.colGradientFrom }
                    GradientStop { position: 1; color: clockColumn.colGradientTo }
                }
            }

            // Time
            ClockText {
                id: timeTextTop
                visible: !(clockColumn.splitTime && !clockColumn.isVertical)
                text: clockColumn.isVertical ? DateTime.time.split(":")[0].padStart(2, "0") : DateTime.time
                color: clockColumn.colHours
                style: clockColumn.textStyle
                styleColor: clockColumn.colShadow
                horizontalAlignment: Text.AlignHCenter
                font {
                    pixelSize: clockColumn.digitalOptions.font.size
                    weight: clockColumn.digitalOptions.font.weight
                    family: clockColumn.digitalOptions.font.family
                    italic: clockColumn.italic && !clockColumn.fontHasSlant
                    variableAxes: ({
                            "wght": clockColumn.digitalOptions.font.weight,
                            "wdth": clockColumn.digitalOptions.font.width,
                            "ROND": clockColumn.digitalOptions.font.roundness,
                            "slnt": (clockColumn.italic && clockColumn.fontHasSlant) ? -10 : 0
                        })
                }
            }

            // Horizontal com cores divididas: "HH:" na cor das horas, "MM" na dos minutos
            Loader {
                Layout.alignment: Qt.AlignHCenter
                active: clockColumn.splitTime && !clockColumn.isVertical
                visible: active
                sourceComponent: Row {
                    ClockText {
                        text: DateTime.time.slice(0, clockColumn.timeSplitIndex + 1)
                        color: clockColumn.colHours
                        style: clockColumn.textStyle
                        styleColor: clockColumn.colShadow
                        font: timeTextTop.font
                    }
                    ClockText {
                        text: DateTime.time.slice(clockColumn.timeSplitIndex + 1)
                        color: clockColumn.colMinutes
                        style: clockColumn.textStyle
                        styleColor: clockColumn.colShadow
                        font: timeTextTop.font
                    }
                }
            }

            Loader {
                Layout.topMargin: -40
                Layout.fillWidth: true
                active: clockColumn.isVertical
                visible: active
                sourceComponent: ClockText {
                    id: timeTextBottom
                    text: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")
                    color: clockColumn.colMinutes
                    style: clockColumn.textStyle
                    styleColor: clockColumn.colShadow
                    horizontalAlignment: clockColumn.textHorizontalAlignment
                    font {
                        pixelSize: timeTextTop.font.pixelSize
                        weight: timeTextTop.font.weight
                        family: timeTextTop.font.family
                        italic: timeTextTop.font.italic
                        variableAxes: timeTextTop.font.variableAxes
                    }
                }
            }

            // Date
            ClockText {
                visible: clockColumn.digitalOptions.showDate
                Layout.topMargin: -20
                Layout.fillWidth: true
                text: DateTime.longDate
                color: clockColumn.colDate
                style: clockColumn.textStyle
                styleColor: clockColumn.colShadow
                horizontalAlignment: clockColumn.textHorizontalAlignment
                font {
                    family: clockColumn.digitalOptions.font.family
                    italic: timeTextTop.font.italic
                    variableAxes: ({
                            "ROND": clockColumn.digitalOptions.font.roundness,
                            "slnt": (clockColumn.italic && clockColumn.fontHasSlant) ? -10 : 0
                        })
                }
            }

            // Quote
            ClockText {
                visible: clockColumn.showQuote && !clockColumn.quoteInBox
                // Frases compridas quebram linha em vez de alargar o relógio
                Layout.maximumWidth: Math.max(320, timeTextTop.implicitWidth)
                wrapMode: Text.Wrap
                font.pixelSize: Appearance.font.pixelSize.normal
                text: clockColumn.quoteOptions.text
                animateChange: false
                color: clockColumn.colQuote
                style: clockColumn.textStyle
                styleColor: clockColumn.colShadow
                horizontalAlignment: clockColumn.textHorizontalAlignment
            }
        }
    }

    // Frase na caixa arredondada do cookie (fora dos efeitos, que já tem sombra própria)
    Loader {
        Layout.topMargin: 6
        Layout.alignment: clockColumn.textHorizontalAlignment === Text.AlignLeft ? Qt.AlignLeft
            : clockColumn.textHorizontalAlignment === Text.AlignRight ? Qt.AlignRight : Qt.AlignHCenter
        active: clockColumn.quoteInBox
        visible: active
        sourceComponent: CookieQuote {
            maxTextWidth: Math.max(320, timeTextTop.implicitWidth)
        }
    }
}
