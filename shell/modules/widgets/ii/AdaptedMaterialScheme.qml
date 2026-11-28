import QtQuick
import qs.services as E
import qs.modules.widgets.ii

// Eclipse: era o esquema tirado da cor da capa; agora devolve as cores do tema (as mesmas
// do resto do shell), pra os widgets de mídia não ficarem com a cor do álbum.
// A cor recebida continua aceita (a API não muda), só não é usada. Original: git/backup.
QtObject {
    id: root
    required property color color
    readonly property bool colorIsDark: Appearance.m3colors.darkmode

    property color colLayer0: WidgetColorScheme.cardBgColor
    property color colLayer1: E.Colours.tPalette.m3surfaceContainer
    property color colOnLayer0: Appearance.colors.colOnSurface
    property color colOnLayer1: Appearance.colors.colOnSurface
    property color colSubtext: Appearance.colors.colOnSurfaceVariant
    property color colPrimary: Appearance.colors.colPrimary
    property color colPrimaryActive: Appearance.colors.colPrimaryActive
    property color colPrimaryContainer: Appearance.colors.colPrimaryContainer
    property color colPrimaryContainerHover: Appearance.colors.colPrimaryContainerHover
    property color colPrimaryContainerActive: Appearance.colors.colPrimaryContainerActive
    property color colPrimaryHover: Appearance.colors.colPrimaryHover
    property color colSecondary: Appearance.colors.colSecondary
    property color colSecondaryContainer: Appearance.colors.colSecondaryContainer
    property color colSecondaryContainerHover: Appearance.colors.colSecondaryContainerHover
    property color colSecondaryContainerActive: Appearance.colors.colSecondaryContainerActive
    property color colTertiary: Appearance.colors.colTertiary
    property color colTertiaryContainer: Appearance.colors.colTertiaryContainer
    property color colTertiaryContainerHover: Appearance.colors.colTertiaryContainerHover
    property color colTertiaryContainerActive: Appearance.colors.colTertiaryContainerActive
    property color colOnPrimary: Appearance.colors.colOnPrimary
    property color colOnPrimaryContainer: Appearance.colors.colOnPrimaryContainer
    property color colOnSecondaryContainer: Appearance.colors.colOnSecondaryContainer
}
