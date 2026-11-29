import QtQuick
import qs.services
import qs.modules.widgets.ii

QtObject {
    function fill(fam) {
        switch (fam) {
        case "clear": return WidgetColorScheme.accentColor;
        case "partly": return WidgetColorScheme.highlightCircleColor;
        case "cloud": return WidgetColorScheme.innerShapeColor;
        case "fog": return WidgetColorScheme.surfaceVariantColor;
        case "rain": return WidgetColorScheme.pillFillColor;
        case "snow": return WidgetColorScheme.subtextColorOnBg;
        case "storm": return Appearance.colors.colTertiary;
        }
        return WidgetColorScheme.innerShapeColor;
    }

    function on(fam) {
        switch (fam) {
        case "clear": return WidgetColorScheme.onAccentColor;
        case "partly": return WidgetColorScheme.highlightTextColor;
        case "rain": return WidgetColorScheme.textColorOnPillFill;
        case "snow": return WidgetColorScheme.cardBgColor;
        case "storm": return Appearance.m3colors.m3onTertiary;
        }
        return WidgetColorScheme.textColorOnBg;
    }
}
