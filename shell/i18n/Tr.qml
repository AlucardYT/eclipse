pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Tradutor do shell. Substitui o Tr do plugin (Caelestia.I18n), que só lê catálogos .mo embutidos
// no .so do pacote. Os textos do código já são em português (idioma-fonte); os outros idiomas vêm de
// i18n/<idioma>.json, gerado por utils/scripts/i18n-extrair.py. Mesma API do plugin, então basta
// `import qs.i18n` depois do `import Caelestia.I18n` (o último import ganha).
// Idioma e região ficam em ~/.config/caelestia/i18n.json (vazio = automático pelo sistema).
Singleton {
    id: root

    readonly property string sourceLanguage: "pt_BR"
    readonly property list<string> supportedLanguages: ["pt_BR", "en"]

    // Escolhas do usuário ("" = automático)
    property alias languageSetting: adapter.language
    property alias regionSetting: adapter.region

    readonly property string systemLanguage: Qt.locale().name.startsWith("pt") ? "pt_BR" : "en"
    readonly property string language: supportedLanguages.includes(languageSetting) ? languageSetting : systemLanguage

    // Região: um locale completo (ex.: "pt_BR", "en_US"). Define formato de hora e unidades automáticas.
    readonly property var regionLocale: regionSetting ? Qt.locale(regionSetting) : Qt.locale()
    readonly property string country: (regionSetting || Qt.locale().name).split("_")[1] ?? "BR"
    // Locale usado para formatar datas: nomes de dias/meses no idioma da interface
    readonly property var locale: Qt.locale(`${language.split("_")[0]}_${country}`)

    // Muda a cada troca de idioma; as funções leem isso para os bindings retraduzirem sozinhos
    property int rev: 0
    property var catalog: ({})

    function _tr(text: string, context: string): string {
        rev; // dependência do binding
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
            result = n === 1 ? forms[0] : forms[1]; // regra do inglês
        else
            result = n === 0 || n === 1 ? text : plural; // regra do português
        return result.replace(/%L?n/g, String(n));
    }

    // Formato marcado do plugin: \x01 {arg \x02} [contexto \x04] texto [\x03 plural \x03 n]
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

    // Só traduz strings marcadas (vindas de serviços); o resto passa direto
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

    // Data/hora no idioma e região escolhidos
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
        // senão o FileView do catálogo recarrega pelo path novo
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
        path: `${Quickshell.env("HOME")}/.config/caelestia/i18n.json`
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
