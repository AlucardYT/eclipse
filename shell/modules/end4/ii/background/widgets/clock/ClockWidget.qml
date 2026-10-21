import QtQuick
import QtQuick.Layouts
import qs.modules.end4
import qs.modules.end4.services
import qs.modules.end4.common
import qs.modules.end4.common.functions
import qs.modules.end4.common.widgets
import qs.modules.end4.common.widgets.widgetCanvas
import qs.modules.end4.ii.background.widgets
import qs.modules.background as Cael

AbstractBackgroundWidget {
    id: root

    configEntryName: "clock"

    implicitHeight: contentColumn.implicitHeight
    implicitWidth: contentColumn.implicitWidth

    readonly property string clockStyle: GlobalStates.screenLocked ? Config.options.background.widgets.clock.styleLocked : Config.options.background.widgets.clock.style
    readonly property bool forceCenter: (GlobalStates.screenLocked && Config.options.lock.centerClock)
    readonly property bool shouldShow: (!Config.options.background.widgets.clock.showOnlyWhenLocked || GlobalStates.screenLocked)
    property bool wallpaperSafetyTriggered: false
    // Cor do relógio digital: "auto" segue o wallpaper, "light"/"dark" forçam,
    // "solid" usa uma cor só, "split" uma cor por parte, "gradient" um degradê
    readonly property var digitalOptions: Config.options.background.widgets.clock.digital
    readonly property string digitalColorMode: digitalOptions.colorMode
    readonly property color digitalColText: {
        if (digitalColorMode === "light")
            return ColorUtils.colorWithLightness(Appearance.colors.colPrimary, 0.8);
        if (digitalColorMode === "dark")
            return ColorUtils.colorWithLightness(Appearance.colors.colPrimary, 0.12);
        if (digitalColorMode === "solid")
            return resolveColor(digitalOptions.solidColor);
        return root.colText;
    }
    readonly property bool digitalSplit: digitalColorMode === "split"
    readonly property color digitalColHours: digitalSplit ? resolveColor(digitalOptions.split.hours) : digitalColText
    readonly property color digitalColMinutes: digitalSplit ? resolveColor(digitalOptions.split.minutes) : digitalColText
    readonly property color digitalColDate: digitalSplit ? resolveColor(digitalOptions.split.date) : digitalColText
    readonly property color digitalColQuote: digitalSplit ? resolveColor(digitalOptions.split.quote) : digitalColText

    // "#rrggbb" é cor fixa; "papel@light"/"papel@dark" é a cor do esquema do wallpaper no tom claro ou escuro.
    // Papel sem tom (configs antigas) segue o fundo, como o "auto"
    function resolveColor(spec) {
        if (typeof spec === "string" && /^#[0-9a-fA-F]{6}$/.test(spec))
            return spec;
        const [name, tone] = String(spec).split("@");
        let role;
        switch (name) {
        case "primary": role = Appearance.m3colors.m3primary; break;
        case "secondary": role = Appearance.m3colors.m3secondary; break;
        case "tertiary": role = Appearance.m3colors.m3tertiary; break;
        case "primaryContainer": role = Appearance.m3colors.m3primaryContainer; break;
        case "onSurface": role = Appearance.m3colors.m3onSurface; break;
        default: return root.colText;
        }
        const light = tone === "light" ? true : tone === "dark" ? false : root.dominantColorIsDark;
        // Mantém um pouco da diferença de luminosidade entre os papéis, para o degradê não ficar chapado
        const lightness = (light ? 0.75 : 0.32) + (role.hslLightness - 0.5) * 0.2;
        return ColorUtils.colorWithLightness(role, Math.max(0.05, Math.min(0.95, lightness)));
    }
    needsColText: clockStyle === "digital"
    x: forceCenter ? ((root.screenWidth - root.width) / 2) : placedX
    y: forceCenter ? ((root.screenHeight - root.height) / 2) : placedY
    visibleWhenLocked: true

    property var textHorizontalAlignment: {
        if (!Config.options.background.widgets.clock.digital.adaptiveAlignment || root.forceCenter || Config.options.background.widgets.clock.digital.vertical) 
            return Text.AlignHCenter;
        if (root.x < root.scaledScreenWidth / 3)
            return Text.AlignLeft;
        if (root.x > root.scaledScreenWidth * 2 / 3)
            return Text.AlignRight;
        return Text.AlignHCenter;
    }

    Column {
        id: contentColumn
        anchors.centerIn: parent
        spacing: 10

        FadeLoader {
            id: cookieClockLoader
            anchors.horizontalCenter: parent.horizontalCenter
            shown: root.clockStyle === "cookie" && (root.shouldShow)
            fade: false
            sourceComponent: Column {
                spacing: 10
                CookieClock {
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                FadeLoader {
                    anchors.horizontalCenter: parent.horizontalCenter
                    shown: Config.options.background.widgets.clock.quote.enable && Config.options.background.widgets.clock.quote.text !== ""
                    sourceComponent: CookieQuote {}
                }
            }
        }

        // Relógio do próprio Caelestia, posicionado pelo esquema do end-4 (o loader nativo dele fica desligado)
        FadeLoader {
            id: caelestiaClockLoader
            anchors.horizontalCenter: parent.horizontalCenter
            shown: root.clockStyle === "caelestia" && (root.shouldShow)
            fade: false
            sourceComponent: Column {
                spacing: 10
                Cael.DesktopClock {
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                FadeLoader {
                    anchors.horizontalCenter: parent.horizontalCenter
                    shown: Config.options.background.widgets.clock.quote.enable && Config.options.background.widgets.clock.quote.text !== ""
                    sourceComponent: CookieQuote {}
                }
            }
        }

        FadeLoader {
            id: digitalClockLoader
            anchors.horizontalCenter: parent.horizontalCenter
            shown: root.clockStyle === "digital" && (root.shouldShow)
            fade: false
            sourceComponent: DigitalClock {
                colText: root.digitalColText
                colHours: root.digitalColHours
                colMinutes: root.digitalColMinutes
                colDate: root.digitalColDate
                colQuote: root.digitalColQuote
                splitTime: root.digitalSplit
                gradientMode: root.digitalColorMode === "gradient"
                colGradientFrom: root.resolveColor(root.digitalOptions.gradient.from)
                colGradientTo: root.resolveColor(root.digitalOptions.gradient.to)
                colShadowCustom: root.resolveColor(root.digitalOptions.shadowColor)
                textHorizontalAlignment: root.textHorizontalAlignment
            }
        }
        StatusRow {
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    component StatusRow: Item {
        id: statusText
        implicitHeight: statusTextBg.implicitHeight
        implicitWidth: statusTextBg.implicitWidth
        StyledRectangularShadow {
            target: statusTextBg
            visible: statusTextBg.visible && root.clockStyle === "cookie"
            opacity: statusTextBg.opacity
        }
        Rectangle {
            id: statusTextBg
            anchors.centerIn: parent
            clip: true
            opacity: (safetyStatusText.shown || lockStatusText.shown) ? 1 : 0
            visible: opacity > 0
            implicitHeight: statusTextRow.implicitHeight + 5 * 2
            implicitWidth: statusTextRow.implicitWidth + 5 * 2
            radius: Appearance.rounding.small
            color: ColorUtils.transparentize(Appearance.colors.colSecondaryContainer, root.clockStyle === "cookie" ? 0 : 1)

            Behavior on implicitWidth {
                animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
            }
            Behavior on implicitHeight {
                animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
            }
            Behavior on opacity {
                animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
            }

            RowLayout {
                id: statusTextRow
                anchors.centerIn: parent
                spacing: 14
                Item {
                    Layout.fillWidth: root.textHorizontalAlignment !== Text.AlignLeft
                    implicitWidth: 1
                }
                ClockStatusText {
                    id: safetyStatusText
                    shown: root.wallpaperSafetyTriggered
                    statusIcon: "hide_image"
                    statusText: Translation.tr("Wallpaper safety enforced")
                }
                ClockStatusText {
                    id: lockStatusText
                    shown: GlobalStates.screenLocked && Config.options.lock.showLockedText
                    statusIcon: "lock"
                    statusText: Translation.tr("Locked")
                }
                Item {
                    Layout.fillWidth: root.textHorizontalAlignment !== Text.AlignRight
                    implicitWidth: 1
                }
            }
        }
    }

    component ClockStatusText: Row {
        id: statusTextRow
        property alias statusIcon: statusIconWidget.text
        property alias statusText: statusTextWidget.text
        property bool shown: true
        property color textColor: root.clockStyle === "cookie" ? Appearance.colors.colOnSecondaryContainer : root.digitalColText
        opacity: shown ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
        }
        spacing: 4
        MaterialSymbol {
            id: statusIconWidget
            anchors.verticalCenter: statusTextRow.verticalCenter
            iconSize: Appearance.font.pixelSize.huge
            color: statusTextRow.textColor
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
        }
        ClockText {
            id: statusTextWidget
            color: statusTextRow.textColor
            horizontalAlignment: root.textHorizontalAlignment
            anchors.verticalCenter: statusTextRow.verticalCenter
            font {
                pixelSize: Appearance.font.pixelSize.large
                weight: Font.Normal
            }
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
        }
    }
}
