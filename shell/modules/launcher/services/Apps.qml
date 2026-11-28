pragma Singleton

import Quickshell
import Eclipse.Config
import Eclipse.Models
import qs.utils
import qs.services
import qs.i18n

Searcher {
    id: root

    // Aba da lista de apps: "recentes" (ordem de uso), "az" ou uma categoria freedesktop
    property string tab: "recentes"

    // Todas as abas na ordem padrão. "alias" = o que dá para digitar depois do prefixo (>jogos, >games…)
    readonly property var tabDefs: [
        { id: "recentes", text: Tr.tr("Recentes"), icon: "schedule", alias: ["recentes", "recente", "recent"] },
        { id: "az", text: Tr.tr("A–Z"), icon: "sort_by_alpha", alias: ["az", "a-z", "alfabeto", "alphabet"] },
        { id: "Game", text: Tr.tr("Jogos"), icon: "sports_esports", alias: ["jogos", "jogo", "games", "game"] },
        { id: "Network", text: Tr.tr("Internet"), icon: "language", alias: ["internet", "rede", "network"] },
        { id: "AudioVideo", text: Tr.tr("Multimídia"), icon: "movie", alias: ["multimidia", "multimedia", "midia", "media"] },
        { id: "Graphics", text: Tr.tr("Gráficos"), icon: "palette", alias: ["graficos", "grafico", "graphics"] },
        { id: "Development", text: Tr.tr("Desenvolvimento"), icon: "code", alias: ["desenvolvimento", "dev", "development"] },
        { id: "Office", text: Tr.tr("Escritório"), icon: "description", alias: ["escritorio", "office"] },
        { id: "Education", text: Tr.tr("Educação"), icon: "school", alias: ["educacao", "education"] },
        { id: "System", text: Tr.tr("Sistema"), icon: "settings", alias: ["sistema", "system"] },
        { id: "Utility", text: Tr.tr("Utilitários"), icon: "build", alias: ["utilitarios", "utilitario", "utilities", "utility"] },
        { id: "ocultos", text: Tr.tr("Ocultos"), icon: "visibility_off", alias: ["ocultos", "oculto", "hidden"] }
    ]

    // Todas as abas na ordem escolhida no Nexus (as que não estão na lista salva vão no fim)
    readonly property var orderedTabDefs: {
        const order = ShellExtras.launcherTabOrder ?? [];
        const byId = {};
        for (const d of tabDefs)
            byId[d.id] = d;
        const res = order.filter(id => byId[id]).map(id => byId[id]);
        for (const d of tabDefs)
            if (!res.includes(d))
                res.push(d);
        return res;
    }

    // Abas mostradas: na ordem do Nexus, sem as ocultas e sem categoria vazia
    readonly property var tabs: {
        if (!ShellExtras.launcherTabs)
            return [];
        const cats = new Set();
        for (const a of appDb.apps)
            for (const c of (a.entry?.categories ?? []))
                cats.add(c);
        const hidden = ShellExtras.launcherTabsHidden ?? [];
        return orderedTabDefs.filter(d => {
            if (hidden.includes(d.id))
                return false;
            if (d.id === "recentes" || d.id === "az")
                return true;
            if (d.id === "ocultos")
                return hiddenEntries.length > 0;
            return cats.has(d.id);
        });
    }

    // ">games" → id da aba ("" se não bater com nenhuma aba visível)
    function tabFromAlias(text: string): string {
        const q = text.trim().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace("–", "-").toLowerCase();
        if (!q)
            return "";
        const t = tabs.find(d => d.alias.includes(q) || d.id.toLowerCase() === q);
        return t ? t.id : "";
    }

    function isFavourite(id: string): bool {
        return !!id && Strings.testRegexList(GlobalConfig.launcher.favouriteApps, id);
    }

    // Favoritos (coração), em A–Z: viram a grade no topo da aba Recentes
    readonly property var favourites: appDb.apps.map(a => a.entry).filter(e => e && isFavourite(e.id)).sort((a, b) => a.name.localeCompare(b.name))

    // Apps ocultos (olho), para a aba Ocultos
    readonly property var hiddenEntries: DesktopEntries.applications.values.filter(a => Strings.testRegexList(GlobalConfig.launcher.hiddenApps, a.id)).sort((a, b) => a.name.localeCompare(b.name))

    onTabsChanged: {
        if (!tabs.some(t => t.id === tab))
            tab = tabs.length > 0 ? tabs[0].id : "recentes";
    }

    // Busca + aba: categoria filtra; A–Z ordena por nome quando não há texto digitado
    function searchTab(text: string): var {
        if (tab === "ocultos") {
            const q = text.trim().toLowerCase();
            return hiddenEntries.filter(e => !q || e.name.toLowerCase().includes(q));
        }
        let res = root.search(text).filter(e => e);
        // Na Recentes sem busca os favoritos ficam só no carrossel de cima
        if (tab === "recentes" && !text.trim())
            res = res.filter(e => !isFavourite(e.id));
        if (tab !== "recentes" && tab !== "az")
            res = res.filter(e => (e.categories ?? []).includes(tab));
        if (tab !== "recentes" && !text.trim())
            res = [...res].sort((a, b) => a.name.localeCompare(b.name));
        return res;
    }

    function launch(entry: DesktopEntry): void {
        appDb.incrementFrequency(entry.id);

        if (entry.runInTerminal)
            Quickshell.execDetached({
                command: [...GlobalConfig.general.apps.terminal, `${Quickshell.shellDir}/assets/wrap_term_launch.sh`, ...entry.command],
                workingDirectory: entry.workingDirectory
            });
        else
            entry.execute();
    }

    function setKeys(k: var, w: var): void {
        if (keys.join() !== k.join())
            keys = k;
        if (weights.join() !== w.join())
            weights = w;
    }

    function search(search: string): var {
        const prefix = GlobalConfig.launcher.specialPrefix;

        if (search.startsWith(`${prefix}i `)) {
            setKeys(["id", "name"], [0.9, 0.1]);
        } else if (search.startsWith(`${prefix}c `)) {
            setKeys(["categories", "name"], [0.9, 0.1]);
        } else if (search.startsWith(`${prefix}d `)) {
            setKeys(["comment", "name"], [0.9, 0.1]);
        } else if (search.startsWith(`${prefix}e `)) {
            setKeys(["execString", "name"], [0.9, 0.1]);
        } else if (search.startsWith(`${prefix}w `)) {
            setKeys(["startupClass", "name"], [0.9, 0.1]);
        } else if (search.startsWith(`${prefix}g `)) {
            setKeys(["genericName", "name"], [0.9, 0.1]);
        } else if (search.startsWith(`${prefix}k `)) {
            setKeys(["keywords", "name"], [0.9, 0.1]);
        } else {
            setKeys(["name"], [1]);

            if (!search.startsWith(`${prefix}t `))
                return query(search).map(e => e.entry);
        }

        const results = query(search.slice(prefix.length + 2)).map(e => e.entry);
        if (search.startsWith(`${prefix}t `))
            return results.filter(a => a.runInTerminal);
        return results;
    }

    function selector(item: var): string {
        return keys.map(k => item[k]).join(" ");
    }

    list: appDb.apps
    useFuzzy: GlobalConfig.launcher.useFuzzy.apps

    AppDb {
        id: appDb

        path: `${Paths.state}/apps.sqlite`
        favouriteApps: GlobalConfig.launcher.favouriteApps
        entries: DesktopEntries.applications.values.filter(a => !Strings.testRegexList(GlobalConfig.launcher.hiddenApps, a.id))
    }
}
