pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string sourceLanguage: "en"
    readonly property list<string> supportedLanguages: ["pt_BR", "en"]

    property alias languageSetting: adapter.language
    property alias regionSetting: adapter.region

    readonly property string systemLanguage: Qt.locale().name.startsWith("pt") ? "pt_BR" : "en"
    readonly property string language: supportedLanguages.includes(languageSetting) ? languageSetting : systemLanguage

    readonly property var regionLocale: regionSetting ? Qt.locale(regionSetting) : Qt.locale()
    readonly property string country: (regionSetting || Qt.locale().name).split("_")[1] ?? "BR"
    readonly property var locale: Qt.locale(`${language.split("_")[0]}_${country}`)

    property int rev: 0
    property var catalog: ({})

    function _tr(text: string, context: string): string {
        rev;
        if (!text)
            return text;
        if (text.charAt(0) === "\x01")
            return _trMarked(text);
        const t = catalog[context ? `${context}\x04${text}` : text];
        return typeof t === "string" && t ? t : text;
    }

    function _trN(text: string, plural: string, n: int, context: string): string {
        rev;
        const forms = catalog[context ? `${context}\x04${text}` : text];
        let result;
        if (Array.isArray(forms) && forms.length >= 2)
            result = n === 0 || n === 1 ? forms[0] : forms[1];
        else
            result = n === 1 ? text : plural;
        return result.replace(/%L?n/g, String(n));
    }

    function _trMarked(text: string): string {
        const parts = text.slice(1).split("\x02");
        let rest = parts.pop();
        let context = "";
        const ctxEnd = rest.indexOf("\x04");
        if (ctxEnd >= 0) {
            context = rest.slice(0, ctxEnd);
            rest = rest.slice(ctxEnd + 1);
        }
        const pl = rest.split("\x03");
        let result = pl.length >= 3 ? _trN(pl[0], pl[1], parseInt(pl[2]), context) : _tr(pl[0], context);
        for (const arg of parts)
            result = result.arg(arg.charAt(0) === "\x01" ? _trMarked(arg) : arg);
        return result;
    }

    function tr(text: string): string {
        return _tr(text, "");
    }

    function trCtx(text: string, context: string): string {
        return _tr(text, context);
    }

    function trN(text: string, plural: string, n: int): string {
        return _trN(text, plural, n, "");
    }

    function trCtxN(text: string, plural: string, n: int, context: string): string {
        return _trN(text, plural, n, context);
    }

    function trMarked(text: string): string {
        rev;
        return text && text.charAt(0) === "\x01" ? _trMarked(text) : text;
    }

    function _mark(text: string, plural: string, n: int, context: string, args: list<string>): string {
        let out = "\x01";
        for (const a of args ?? [])
            out += a + "\x02";
        if (context)
            out += context + "\x04";
        out += text;
        if (n >= 0)
            out += `\x03${plural}\x03${n}`;
        return out;
    }

    function mark(text: string, args: list<string>): string {
        return _mark(text, "", -1, "", args);
    }

    function markCtx(text: string, context: string, args: list<string>): string {
        return _mark(text, "", -1, context, args);
    }

    function markN(text: string, plural: string, n: int, args: list<string>): string {
        return _mark(text, plural, n, "", args);
    }

    function markCtxN(text: string, plural: string, n: int, context: string, args: list<string>): string {
        return _mark(text, plural, n, context, args);
    }

    function formatDate(date: var, fmt: string): string {
        return date.toLocaleString(locale, fmt);
    }

    function loadCatalog(text: string): void {
        let data = {};
        try {
            data = text ? JSON.parse(text) : {};
        } catch (e) {
            console.warn("i18n: catálogo inválido para", language, e);
        }
        catalog = data;
        rev++;
    }

    onLanguageChanged: {
        if (language === sourceLanguage)
            loadCatalog("");
    }

    FileView {
        id: catalogFile

        path: root.language === root.sourceLanguage ? "" : `${Quickshell.shellDir}/i18n/${root.language}.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadCatalog(text())
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/eclipse/i18n.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter

            property string language: ""
            property string region: ""
        }
    }
}
