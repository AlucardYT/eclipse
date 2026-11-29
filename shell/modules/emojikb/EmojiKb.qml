pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components.misc
import qs.services
import qs.utils
import qs.i18n

Singleton {
    id: root

    property bool open
    property string screenName
    property bool searchFocus
    property string query

    property var all: []
    property var recents: []
    property var tones: ({})

    readonly property var groups: [
        { name: Tr.tr("Recent"), icon: "schedule" },
        { name: Tr.tr("Smileys & emotion"), icon: "mood" },
        { name: Tr.tr("People & body"), icon: "emoji_people" },
        { name: Tr.tr("Animals & nature"), icon: "pets" },
        { name: Tr.tr("Food & drink"), icon: "restaurant" },
        { name: Tr.tr("Travel & places"), icon: "directions_car" },
        { name: Tr.tr("Activities"), icon: "sports_soccer" },
        { name: Tr.tr("Objects"), icon: "lightbulb" },
        { name: Tr.tr("Symbols"), icon: "emoji_symbols" },
        { name: Tr.tr("Flags"), icon: "flag" }
    ]

    readonly property var sections: {
        const byGroup = groups.map(() => []);
        for (const e of all)
            byGroup[e.g + 1].push(e);
        const recentItems = recents.map(c => all.find(e => e.c === c || (e.s && e.s.includes(c)))).filter(e => e);
        byGroup[0] = recentItems;
        return groups.map((g, i) => ({ name: g.name, items: byGroup[i] }));
    }

    readonly property var results: {
        const q = query.trim().toLowerCase();
        if (!q)
            return [];
        const words = q.split(/\s+/);
        return all.filter(e => words.every(w => e.t.includes(w))).slice(0, 240);
    }

    function toggle(): void {
        if (open) {
            open = false;
            return;
        }
        screenName = Hypr.focusedMonitor?.name ?? "";
        ShellState.forActive().launcher = false;
        query = "";
        searchFocus = false;
        open = true;
    }

    function shown(e: var): string {
        return tones[e.c] ?? e.c;
    }

    function pick(ch: string): void {
        searchFocus = false;
        recents = [ch, ...recents.filter(c => c !== ch)].slice(0, 36);
        saveState();
        Quickshell.execDetached(["sh", "-c", "sleep 0.06; wl-copy -- \"$1\"; wtype -- \"$1\"", "sh", ch]);
    }

    function setTone(base: string, variant: string): void {
        const t = Object.assign({}, tones);
        if (variant === base)
            delete t[base];
        else
            t[base] = variant;
        tones = t;
        pick(variant);
    }

    function saveState(): void {
        stateFile.setText(JSON.stringify({ recents: recents, tones: tones }));
    }

    FileView {
        path: Qt.resolvedUrl("../../assets/emojis.json")
        onLoaded: root.all = JSON.parse(text())
    }

    FileView {
        id: stateFile

        path: `${Paths.state}/emoji-kb.json`
        printErrors: false
        onLoaded: {
            try {
                const s = JSON.parse(text());
                root.recents = s.recents ?? [];
                root.tones = s.tones ?? {};
            } catch (e) {}
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "emojiKeyboard"
        description: "Abrir/fechar o teclado de emojis"
        onPressed: root.toggle()
    }

    IpcHandler {
        target: "emojikb"

        function toggle(): void {
            root.toggle();
        }
    }
}
