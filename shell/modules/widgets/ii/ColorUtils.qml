pragma Singleton
import Quickshell
import qs.modules.widgets.ii

Singleton {
    id: root

    function colorWithHueOf(color1, color2) {
        var c1 = Qt.color(color1);
        var c2 = Qt.color(color2);
        var hue = c2.hsvHue;
        var sat = c1.hsvSaturation;
        var val = c1.hsvValue;
        var alpha = c1.a;
        return Qt.hsva(hue, sat, val, alpha);
    }

    function colorWithSaturationOf(color1, color2) {
        var c1 = Qt.color(color1);
        var c2 = Qt.color(color2);
        var hue = c1.hsvHue;
        var sat = c2.hsvSaturation;
        var val = c1.hsvValue;
        var alpha = c1.a;
        return Qt.hsva(hue, sat, val, alpha);
    }

    function colorWithLightness(color, lightness) {
        var c = Qt.color(color);
        return Qt.hsla(c.hslHue, c.hslSaturation, lightness, c.a);
    }

    function colorWithLightnessOf(color1, color2) {
        var c2 = Qt.color(color2);
        return colorWithLightness(color1, c2.hslLightness);
    }

    function adaptToAccent(color1, color2) {
        var c1 = Qt.color(color1);
        var c2 = Qt.color(color2);
        var hue = c2.hslHue;
        var sat = c2.hslSaturation;
        var light = c1.hslLightness;
        var alpha = c1.a;
        return Qt.hsla(hue, sat, light, alpha);
    }

    function mix(color1, color2, percentage = 0.5) {
        var c1 = Qt.color(color1);
        var c2 = Qt.color(color2);
        return Qt.rgba(percentage * c1.r + (1 - percentage) * c2.r, percentage * c1.g + (1 - percentage) * c2.g, percentage * c1.b + (1 - percentage) * c2.b, percentage * c1.a + (1 - percentage) * c2.a);
    }

    function transparentize(color, percentage = 1) {
        var c = Qt.color(color);
        return Qt.rgba(c.r, c.g, c.b, c.a * (1 - percentage));
    }

    function applyAlpha(color, alpha) {
        var c = Qt.color(color);
        var a = Math.max(0, Math.min(1, alpha));
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function stringToColor(str) {
        let hash = 0;
        if (str.length === 0)
            return hash;

        for (var i = 0; i < str.length; i++) {
            hash = str.charCodeAt(i) + ((hash << 5) - hash);
            hash = hash & hash;
        }
        let color = '#';
        for (var i = 0; i < 3; i++) {
            let value = (hash >> (i * 8)) & 255;
            color += ('00' + value.toString(16)).substr(-2);
        }
        return color;
    }

    function getContrastingTextColor(bgColor) {
        let color = Qt.color(bgColor);
        let r = color.r <= 0.03928 ? color.r / 12.92 : Math.pow((color.r + 0.055) / 1.055, 2.4);
        let g = color.g <= 0.03928 ? color.g / 12.92 : Math.pow((color.g + 0.055) / 1.055, 2.4);
        let b = color.b <= 0.03928 ? color.b / 12.92 : Math.pow((color.b + 0.055) / 1.055, 2.4);
        let luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b;
        return luminance < 0.5 ? "#FFFFFF" : "#000000";
    }

    function relativeLuminance(color) {
        const c = Qt.color(color);
        const channel = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
    }

    function contrastRatio(foreground, background) {
        const a = relativeLuminance(foreground);
        const b = relativeLuminance(background);
        const lighter = Math.max(a, b);
        const darker = Math.min(a, b);
        return (lighter + 0.05) / (darker + 0.05);
    }

    function mostReadable(background, candidates, minimumRatio = 4.5) {
        let best = null;
        let bestRatio = -1;
        for (const candidate of (candidates ?? [])) {
            const ratio = contrastRatio(candidate, background);
            if (ratio >= minimumRatio)
                return candidate;
            if (ratio > bestRatio) {
                bestRatio = ratio;
                best = candidate;
            }
        }
        const fallback = getContrastingTextColor(background);
        if (best === null)
            return fallback;
        return contrastRatio(fallback, background) > bestRatio ? fallback : best;
    }

    function isDark(color) {
        var c = Qt.color(color);
        return c.hslLightness < 0.5;
    }

    function clamp01(x) {
        return Math.min(1, Math.max(0, x));
    }

    function solveOverlayColor(baseColor, targetColor, overlayOpacity) {
        const bc = Qt.color(baseColor);
        const tc = Qt.color(targetColor);
        let invA = 1.0 - overlayOpacity;

        let r = (tc.r - bc.r * invA) / overlayOpacity;
        let g = (tc.g - bc.g * invA) / overlayOpacity;
        let b = (tc.b - bc.b * invA) / overlayOpacity;

        return Qt.rgba(clamp01(r), clamp01(g), clamp01(b), overlayOpacity);
    }

    function calculateDistance(color1, color2) {
        let c1 = Qt.color(color1);
        let c2 = Qt.color(color2);

        let dr = c1.r - c2.r;
        let dg = c1.g - c2.g;
        let db = c1.b - c2.b;

        return Math.sqrt(dr * dr * 0.3 + dg * dg * 0.59 + db * db * 0.11);
    }

    function categoryContainer(hueDegrees, themeColor, saturation) {
        var t = Qt.color(themeColor);
        var h = ((hueDegrees % 360) + 360) % 360 / 360;
        var s = Math.min(1, Math.max(0, saturation));
        return Qt.hsla(h, s, t.hslLightness, 1);
    }

    function categoryAccent(hueOffset, shade, themeColor) {
        var t = Qt.color(themeColor);
        var h = ((t.hslHue * 360 + hueOffset) % 360 + 360) % 360 / 360;
        var s = Math.min(0.9, Math.max(0.5, t.hslSaturation)) - shade * 0.13;
        var base = 0.5 + (t.hslLightness - 0.5) * 0.3;
        var l = base + (base >= 0.5 ? 1 : -1) * shade * 0.1;
        return Qt.hsla(h, Math.min(0.95, Math.max(0.3, s)), Math.min(0.86, Math.max(0.22, l)), 1);
    }

    function categoryOnColor(containerColor, hueDegrees = -1) {
        var c = Qt.color(containerColor);
        var h = hueDegrees < 0 ? c.hslHue : ((hueDegrees % 360) + 360) % 360 / 360;
        var lightness = c.hslLightness < 0.5 ? 0.92 : 0.14;
        return Qt.hsla(h, 0.35, lightness, 1);
    }

    function categoryTint(hueDegrees, baseColor, lightnessRef, saturation, ratio) {
        var tint = root.categoryContainer(hueDegrees, lightnessRef, saturation);
        return root.mix(tint, baseColor, Math.min(1, Math.max(0, ratio)));
    }
}
