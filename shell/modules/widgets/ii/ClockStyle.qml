pragma Singleton

import QtQuick
import Quickshell
import qs.modules.widgets.ii

Singleton {
    id: root

    readonly property color colBackground: Appearance.colors.colLayer0
    readonly property color colOnBackground: Appearance.colors.colOnLayer0
    readonly property color colSurfaceHighest: Appearance.colors.colSurfaceContainerHighest
    readonly property color colOnSurface: Appearance.colors.colOnSurface
    readonly property color colOnSurfaceVariant: Appearance.colors.colOnSurfaceVariant
    readonly property color colSubtext: Appearance.colors.colSubtext
    readonly property color colScrim: Appearance.colors.colScrim
    readonly property color colOutline: Appearance.colors.colOutlineVariant

    readonly property color colPrimary: Appearance.colors.colPrimary
    readonly property color colPrimaryHover: Appearance.colors.colPrimaryHover
    readonly property color colPrimaryActive: Appearance.colors.colPrimaryActive
    readonly property color colOnPrimary: Appearance.colors.colOnPrimary
    readonly property color colPrimaryContainer: Appearance.colors.colPrimaryContainer
    readonly property color colPrimaryContainerHover: Appearance.colors.colPrimaryContainerHover
    readonly property color colPrimaryContainerActive: Appearance.colors.colPrimaryContainerActive
    readonly property color colOnPrimaryContainer: Appearance.colors.colOnPrimaryContainer
    readonly property color colSecondaryContainer: Appearance.colors.colSecondaryContainer
    readonly property color colSecondaryContainerHover: Appearance.colors.colSecondaryContainerHover
    readonly property color colSecondaryContainerActive: Appearance.colors.colSecondaryContainerActive
    readonly property color colOnSecondaryContainer: Appearance.colors.colOnSecondaryContainer
    readonly property color colTertiary: Appearance.colors.colTertiary
    readonly property color colOnTertiary: Appearance.colors.colOnTertiary
    readonly property color colTertiaryContainer: Appearance.colors.colTertiaryContainer
    readonly property color colTertiaryContainerHover: Appearance.colors.colTertiaryContainerHover
    readonly property color colTertiaryContainerActive: Appearance.colors.colTertiaryContainerActive
    readonly property color colOnTertiaryContainer: Appearance.colors.colOnTertiaryContainer
    readonly property color colError: Appearance.colors.colError
    readonly property color colOnError: Appearance.colors.colOnError
    readonly property color colErrorContainer: Appearance.colors.colErrorContainer
    readonly property color colErrorContainerHover: Appearance.colors.colErrorContainerHover
    readonly property color colOnErrorContainer: Appearance.colors.colOnErrorContainer

    readonly property real radiusSmall: Appearance.rounding.small
    readonly property real radiusFull: Appearance.rounding.full

    function pill(height) {
        return Math.min(height / 2, root.radiusFull);
    }

    readonly property var morphs: ({
        [MaterialShape.Shape.Circle]: MaterialShape.Shape.Cookie4Sided,
        [MaterialShape.Shape.Cookie4Sided]: MaterialShape.Shape.Cookie6Sided,
        [MaterialShape.Shape.Cookie6Sided]: MaterialShape.Shape.Cookie9Sided,
        [MaterialShape.Shape.Cookie7Sided]: MaterialShape.Shape.Cookie12Sided,
        [MaterialShape.Shape.Cookie9Sided]: MaterialShape.Shape.Cookie12Sided,
        [MaterialShape.Shape.Cookie12Sided]: MaterialShape.Shape.Sunny,
        [MaterialShape.Shape.Sunny]: MaterialShape.Shape.VerySunny,
        [MaterialShape.Shape.VerySunny]: MaterialShape.Shape.Sunny,
        [MaterialShape.Shape.Clover4Leaf]: MaterialShape.Shape.Clover8Leaf,
        [MaterialShape.Shape.Clover8Leaf]: MaterialShape.Shape.Flower,
        [MaterialShape.Shape.Flower]: MaterialShape.Shape.Clover8Leaf,
        [MaterialShape.Shape.Burst]: MaterialShape.Shape.SoftBurst,
        [MaterialShape.Shape.SoftBurst]: MaterialShape.Shape.Burst,
        [MaterialShape.Shape.Boom]: MaterialShape.Shape.SoftBoom,
        [MaterialShape.Shape.SoftBoom]: MaterialShape.Shape.Boom,
        [MaterialShape.Shape.Puffy]: MaterialShape.Shape.PuffyDiamond,
        [MaterialShape.Shape.PuffyDiamond]: MaterialShape.Shape.Puffy
    })

    readonly property string fontMain: Appearance.font.family.main
    readonly property var axesDigitsBold: ({ "wght": 760, "wdth": 40, "ROND": 100 })

    readonly property int gap: 12
    readonly property int cardPadding: 20

    readonly property int iconButton: 40
    readonly property int chipHeight: 36
    readonly property int rowHeight: 52
    readonly property int paneGap: 12
    readonly property int emptyShape: 136

    readonly property var motionFast: Appearance.animation.elementMoveFast
    readonly property var motionDefault: Appearance.animation.elementMove
    readonly property bool reducedMotion: Appearance.reducedMotion
}
