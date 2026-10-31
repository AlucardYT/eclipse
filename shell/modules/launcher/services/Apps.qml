pragma Singleton

import Quickshell
import Eclipse.Config
import Eclipse.Models
import qs.utils
import qs.i18n

Searcher {
    id: root

    // Aba da lista de apps: "recentes" (ordem de uso), "az" ou uma categoria freedesktop
    property string tab: "recentes"

    readonly property var categoryDefs: [
        { id: "Game", text: Tr.tr("Jogos"), icon: "sports_esports" },
        { id: "Network", text: Tr.tr("Internet"), icon: "language" },
        { id: "AudioVideo", text: Tr.tr("Multimídia"), icon: "movie" },
        { id: "Graphics", text: Tr.tr("Gráficos"), icon: "palette" },
        { id: "Development", text: Tr.tr("Desenvolvimento"), icon: "code" },
        { id: "Office", text: Tr.tr("Escritório"), icon: "description" },
        { id: "Education", text: Tr.tr("Educação"), icon: "school" },
        { id: "System", text: Tr.tr("Sistema"), icon: "settings" },
        { id: "Utility", text: Tr.tr("Utilitários"), icon: "build" }
    ]

    // Abas mostradas: Recentes, A–Z e só as categorias que têm algum app
    readonly property var tabs: {
        const cats = new Set();
        for (const a of appDb.apps)
            for (const c of (a.entry?.categories ?? []))
                cats.add(c);
        const res = [
            { id: "recentes", text: Tr.tr("Recentes"), icon: "schedule" },
            { id: "az", text: Tr.tr("A–Z"), icon: "sort_by_alpha" }
        ].concat(categoryDefs.filter(c => cats.has(c.id)));
        if (hiddenEntries.length > 0)
            res.push({ id: "ocultos", text: Tr.tr("Ocultos"), icon: "visibility_off" });
        return res;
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
            tab = "recentes";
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

    function search(search: string): var {
        const prefix = GlobalConfig.launcher.specialPrefix;

        if (search.startsWith(`${prefix}i `)) {
            keys = ["id", "name"];
            weights = [0.9, 0.1];
        } else if (search.startsWith(`${prefix}c `)) {
            keys = ["categories", "name"];
            weights = [0.9, 0.1];
        } else if (search.startsWith(`${prefix}d `)) {
            keys = ["comment", "name"];
            weights = [0.9, 0.1];
        } else if (search.startsWith(`${prefix}e `)) {
            keys = ["execString", "name"];
            weights = [0.9, 0.1];
        } else if (search.startsWith(`${prefix}w `)) {
            keys = ["startupClass", "name"];
            weights = [0.9, 0.1];
        } else if (search.startsWith(`${prefix}g `)) {
            keys = ["genericName", "name"];
            weights = [0.9, 0.1];
        } else if (search.startsWith(`${prefix}k `)) {
            keys = ["keywords", "name"];
            weights = [0.9, 0.1];
        } else {
            keys = ["name"];
            weights = [1];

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
