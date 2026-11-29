

import QtQuick
import qs.modules.widgets.ii

Item {
    id: root

    property color color: WidgetColorScheme.textColorOnBg
    property string style: Config.options.background.widgets.clock_cookie.dialNumberStyle
    property string dateStyle : Config.options.background.widgets.clock_cookie.dateStyle

    FadeLoader {
        id: dotsLoader
        anchors {
            fill: parent
            margins: 10
        }
        shown: root.style === "dots"
        sourceComponent: Dots {
            color: root.color
            margins: 46 - dotsLoader.opacity * 34
        }
    }

    FadeLoader {
        id: bigHourNumbersLoader
        anchors.fill: parent
        shown: root.style === "numbers"
        sourceComponent: BigHourNumbers {
            numberSize: 80
            color: root.color
            margins: 20 - 10 * bigHourNumbersLoader.opacity
        }
    }

    FadeLoader {
        id: linesLoader
        anchors {
            fill: parent
            margins: 10
        }
        shown: root.style === "full"
        sourceComponent: Lines {
            color: root.color
            margins: 46 - linesLoader.opacity * 34
        }
    }

    FadeLoader {
        id: shapesLoader
        anchors {
            fill: parent
            margins: 10
        }
        shown: root.style === "shapes"
        sourceComponent: Shapes {
            color: root.color
            margins: 46 - shapesLoader.opacity * 34
        }
    }
    
}
