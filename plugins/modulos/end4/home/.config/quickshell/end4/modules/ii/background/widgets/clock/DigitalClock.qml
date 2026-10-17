pragma ComponentBehavior: Bound

import qs.services
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

ColumnLayout {
    id: clockColumn
    spacing: 4

    readonly property var digitalOptions: Config.options.background.widgets.clock.digital
    property bool isVertical: digitalOptions.vertical
    property color colText: Appearance.colors.colOnSecondaryContainer
    property var textHorizontalAlignment: Text.AlignHCenter

    // Itálico: fontes com eixo slnt (Google Sans Flex) inclinam pelo eixo, as outras pela variante itálica
    readonly property bool italic: digitalOptions.font.italic
    readonly property bool fontHasSlant: digitalOptions.font.family.includes("Flex")

    // Sombra: "none", "raised" (1px), "outline" (contorno), "soft" (sombra desfocada)
    readonly property string shadowStyle: digitalOptions.shadowStyle
    readonly property color colShadow: colText.hslLightness < 0.5
        ? ColorUtils.transparentize(ColorUtils.colorWithLightness(colText, 0.92), 0.25)
        : Appearance.colors.colShadow
    readonly property int textStyle: shadowStyle === "raised" ? Text.Raised : shadowStyle === "outline" ? Text.Outline : Text.Normal

    layer.enabled: shadowStyle === "soft"
    layer.effect: DropShadow {
        radius: clockColumn.digitalOptions.shadowSize
        samples: Math.min(64, radius * 2 + 1)
        verticalOffset: Math.round(radius / 4)
        color: clockColumn.colShadow
        transparentBorder: true
    }

    // Time
    ClockText {
        id: timeTextTop
        text: clockColumn.isVertical ? DateTime.time.split(":")[0].padStart(2, "0") : DateTime.time
        color: clockColumn.colText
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

    Loader {
        Layout.topMargin: -40
        Layout.fillWidth: true
        active: clockColumn.isVertical
        visible: active
        sourceComponent: ClockText {
            id: timeTextBottom
            text: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")
            color: clockColumn.colText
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
        color: clockColumn.colText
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
        visible: Config.options.background.widgets.clock.quote.enable && Config.options.background.widgets.clock.quote.text.length > 0
        font.pixelSize: Appearance.font.pixelSize.normal
        text: Config.options.background.widgets.clock.quote.text
        animateChange: false
        color: clockColumn.colText
        style: clockColumn.textStyle
        styleColor: clockColumn.colShadow
        horizontalAlignment: clockColumn.textHorizontalAlignment
    }
}
