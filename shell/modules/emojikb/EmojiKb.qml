pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components.misc
import qs.services
import qs.utils
import qs.i18n

// Estado do teclado de emojis (Super+. abre e fecha). O painel em si é uma gaveta
// das drawers (Wrapper/Content), que sai da borda de baixo como o launcher.
// A janela das drawers não pega o teclado enquanto ele está aberto, então o emoji
// clicado é digitado com wtype direto no app focado; só a busca pega o foco.
Singleton {
    id: root

    property bool open
    property string screenName
    property bool searchFocus
    property string query

    // [{c, g, n, t, s?}] gerado por utils/scripts/gerar-emojis.py
    property var all: []
    property var recents: []
    // emoji base -> variante de tom de pele escolhida por último
    property var tones: ({})

    readonly property var groups: [
        { name: Tr.tr("Recentes"), icon: "schedule" },
        { name: Tr.tr("Carinhas e emoções"), icon: "mood" },
        { name: Tr.tr("Pessoas e corpo"), icon: "emoji_people" },
        { name: Tr.tr("Animais e natureza"), icon: "pets" },
        { name: Tr.tr("Comidas e bebidas"), icon: "restaurant" },
        { name: Tr.tr("Viagens e lugares"), icon: "directions_car" },
        { name: Tr.tr("Atividades"), icon: "sports_soccer" },
        { name: Tr.tr("Objetos"), icon: "lightbulb" },
        { name: Tr.tr("Símbolos"), icon: "emoji_symbols" },
        { name: Tr.tr("Bandeiras"), icon: "flag" }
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
        // Os dois saem do mesmo lugar (meio da borda de baixo)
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
        // Espera o foco voltar pro app antes de digitar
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

    // Atalho global do Hyprland: mais rápido que `qs ipc call`, que abre um processo novo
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
