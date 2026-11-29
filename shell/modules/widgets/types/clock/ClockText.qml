

import QtQuick
import QtQuick.Layouts
import qs.modules.widgets.ii

StyledText {
    Layout.fillWidth: true
    font {
        family: Appearance.font.family.expressive
        pixelSize: 20
        weight: 350
        styleName: ""
        variableAxes: ({})
        features: ({ "tnum": 1 })
    }
    renderType: Text.CurveRendering
    style: Text.Raised
    styleColor: Appearance.colors.colShadow
    animateChange: Config.options.background.widgets.clock_digital.animateChange
}