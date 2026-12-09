pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string sourceLanguage: "en"

    // Translations are plain JSON files named after the language code (pt_BR.json, es.json):
    // the English text as the key, the translation as the value. The shell ships some in
    // its i18n folder; anyone can add or fix one in ~/.config/eclipse/translations, which
    // wins over the shipped file text by text. template.json holds every text, untranslated.
    readonly property string shippedDir: `${Quickshell.shellDir}/i18n`
    readonly property string userDir: `${Quickshell.env("HOME")}/.config/eclipse/translations`

    // [{ code, shipped, user }], English first.
    readonly property var languages: {
        const found = {};
        const scan = (model, where) => {
            for (let i = 0; i < model.count; i++) {
                const file = model.get(i, "fileName");
                if (!file.endsWith(".json") || file === "template.json" || file.startsWith("."))
                    continue;
                const code = file.slice(0, -5);
                found[code] = found[code] ?? { code, shipped: false, user: false };
                found[code][where] = true;
            }
        };
        scan(shippedFiles, "shipped");
        scan(userFiles, "user");
        const list = Object.values(found).filter(l => l.code !== sourceLanguage).sort((a, b) => languageName(a.code).localeCompare(languageName(b.code)));
        return [{ code: sourceLanguage, shipped: true, user: false }].concat(list);
    }
    readonly property list<string> supportedLanguages: languages.map(l => l.code)
    // Until the shipped folder is read, the saved language is trusted, so the shell never
    // starts in English for a moment.
    readonly property bool scanned: shippedFiles.status === FolderListModel.Ready

    property alias languageSetting: adapter.language
    property alias regionSetting: adapter.region

    readonly property string systemLanguage: {
        const name = Qt.locale().name;
        const base = name.split("_")[0];
        if (!scanned)
            return base === "pt" ? "pt_BR" : sourceLanguage;
        return supportedLanguages.find(c => c === name) ?? supportedLanguages.find(c => c.split("_")[0] === base) ?? sourceLanguage;
    }
    readonly property string language: languageSetting && (!scanned || supportedLanguages.includes(languageSetting)) ? languageSetting : systemLanguage

    readonly property var regionLocale: regionSetting ? Qt.locale(regionSetting) : Qt.locale()
    readonly property string country: (regionSetting || Qt.locale().name).split("_")[1] ?? "BR"
    readonly property var locale: Qt.locale(`${language.split("_")[0]}_${country}`)

    property int rev: 0
    property var catalog: ({})
    property string shippedText
    property string userText

    readonly property var current: languages.find(l => l.code === language) ?? null

    // The language's own name, as its speakers write it ("Português (Brasil)").
    function languageName(code: string): string {
        if (code === sourceLanguage)
            return "English";
        const loc = Qt.locale(code);
        if (!loc || loc.name === "C")
            return code;
        let name = loc.nativeLanguageName;
        // A bare code names the language alone: "español", not "español de España".
        const territory = loc.nativeTerritoryName;
        if (!code.includes("_") && territory && name.endsWith(territory))
            name = name.slice(0, -territory.length).trim().replace(/\s+\S{1,3}$/, "");
        name = name.charAt(0).toUpperCase() + name.slice(1);
        return code.includes("_") && territory ? `${name} (${territory})` : name;
    }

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
        if (Array.isArray(forms) && forms.length >= 2 && forms[0] && forms[1])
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

    function parse(text: string, where: string): var {
        try {
            return text ? JSON.parse(text) : {};
        } catch (e) {
            console.warn("i18n: invalid translation file", where, e);
            return {};
        }
    }

    // The shipped file first, then the user's on top; empty texts are left untranslated.
    function rebuild(): void {
        const data = {};
        for (const [text, where] of [[shippedText, shippedFile.path], [userText, userFile.path]]) {
            const part = parse(text, where);
            for (const key in part) {
                const value = part[key];
                if (key.startsWith("@") || !value || (Array.isArray(value) && !value.some(v => v)))
                    continue;
                data[key] = value;
            }
        }
        catalog = data;
        rev++;
    }

    function loadCatalog(text: string): void {
        shippedText = text;
        userText = "";
        rebuild();
    }

    FolderListModel {
        id: shippedFiles

        folder: `file://${root.shippedDir}`
        nameFilters: ["*.json"]
        showDirs: false
    }

    FolderListModel {
        id: userFiles

        folder: `file://${root.userDir}`
        nameFilters: ["*.json"]
        showDirs: false
    }

    FileView {
        id: shippedFile

        path: root.language !== root.sourceLanguage && (!root.scanned || root.current?.shipped) ? `${root.shippedDir}/${root.language}.json` : ""
        blockLoading: true
        watchChanges: true
        printErrors: false
        onPathChanged: if (!path) {
            root.shippedText = "";
            root.rebuild();
        }
        onFileChanged: reload()
        onLoaded: {
            root.shippedText = text();
            root.rebuild();
        }
    }

    FileView {
        id: userFile

        path: root.current?.user ? `${root.userDir}/${root.language}.json` : ""
        blockLoading: true
        watchChanges: true
        printErrors: false
        onPathChanged: if (!path) {
            root.userText = "";
            root.rebuild();
        }
        onFileChanged: reload()
        onLoaded: {
            root.userText = text();
            root.rebuild();
        }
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
