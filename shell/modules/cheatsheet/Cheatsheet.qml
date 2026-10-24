pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.components.misc
import qs.services
import qs.modules.emojikb as Emoji
import qs.i18n

// Estado do cheatsheet (Super+/ abre e fecha). O painel é uma gaveta das drawers
// (Wrapper/Content) que sai do meio da borda de baixo, no lugar do launcher.
// Os atalhos vêm de `hyprctl binds -j`: só entram binds com descrição "Categoria: texto"
// (descrições em ~/.config/caelestia/end4-binddesc.lua).
Singleton {
    id: root

    property bool open
    property string screenName
    property int tab
    // Com a aba de comandos desligada no Nexus, fica sempre nos atalhos
    readonly property int currentTab: ShellExtras.cheatsheetCommands ? tab : 0
    property string query

    // [{ name, binds: [{ mods: [], key, desc }] }]
    property var categories: []

    readonly property var commandGroups: [
        {
            title: "Terminal",
            icon: "terminal",
            items: [
                { cmd: "planeta", desc: Tr.tr("Mostra o fetch animado do planeta de novo") },
                { cmd: "fastfetch", desc: Tr.tr("Fetch normal, sem animação") },
                { cmd: "paru", desc: Tr.tr("Atualiza o sistema (repositórios + AUR)") },
                { cmd: "paru -S <pacote>", desc: Tr.tr("Instala um pacote") }
            ]
        },
        {
            title: "RGB",
            icon: "light_mode",
            items: [
                { cmd: "consertar-rgb", desc: Tr.tr("Reinicia o OpenRGB e reaplica a cor") },
                { cmd: "caelestia-rgb", desc: Tr.tr("Pinta os LEDs com a cor do wallpaper agora") },
                { cmd: "caelestia-rgb --color RRGGBB", desc: Tr.tr("Pinta os LEDs com uma cor fixa") }
            ]
        },
        {
            title: "Streaming",
            icon: "cast",
            items: [
                { cmd: "hermes-sync-games", desc: Tr.tr("Sincroniza a lista de jogos do Hermes") }
            ]
        },
        {
            title: Tr.tr("Shell e Hyprland"),
            icon: "deployed_code",
            items: [
                { cmd: "hyprctl reload", desc: Tr.tr("Recarrega a config do Hyprland") },
                { cmd: "qs -c caelestia ipc call nexus open", desc: Tr.tr("Abre o Nexus (ou Super + I)") },
                { cmd: "qs log -c caelestia", desc: Tr.tr("Log do Caelestia, para achar erros") }
            ]
        }
    ]

    readonly property var categoryIcons: ({
            "Workspaces": "grid_view",
            "Janelas": "select_window",
            "Shell": "deployed_code",
            "Utilitários": "build",
            "Apps": "apps",
            "Mídia": "music_note"
        })

    // Filtro da busca: categoria/grupo some se nada dentro dele bate
    readonly property var shownCategories: {
        const hidden = ShellExtras.cheatsheetHidden ?? [];
        const visible = categories.filter(c => !hidden.includes(c.name));
        const words = query.trim().toLowerCase().split(/\s+/).filter(w => w);
        if (!words.length)
            return visible;
        return visible.map(c => ({
                    name: c.name,
                    binds: c.binds.filter(b => words.every(w => `${c.name} ${b.desc} ${b.mods.join(" ")} ${b.key}`.toLowerCase().includes(w)))
                })).filter(c => c.binds.length);
    }

    readonly property var shownCommands: {
        const words = query.trim().toLowerCase().split(/\s+/).filter(w => w);
        if (!words.length)
            return commandGroups;
        return commandGroups.map(g => Object.assign({}, g, {
                    items: g.items.filter(i => words.every(w => `${g.title} ${i.cmd} ${i.desc}`.toLowerCase().includes(w)))
                })).filter(g => g.items.length);
    }

    function toggle(): void {
        if (open) {
            open = false;
            return;
        }
        screenName = Hypr.focusedMonitor?.name ?? "";
        // Os três saem do mesmo lugar (meio da borda de baixo)
        ShellState.forActive().launcher = false;
        Emoji.EmojiKb.open = false;
        query = "";
        open = true;
    }

    readonly property var keyNames: ({
            "SUPER_L": "Super",
            "mouse_up": Tr.tr("Rolar ↓"),
            "mouse_down": Tr.tr("Rolar ↑"),
            "mouse:272": Tr.tr("Botão esq."),
            "mouse:273": Tr.tr("Botão dir."),
            "Slash": "/",
            "Backslash": "\\",
            "Period": ".",
            "Comma": ",",
            "Minus": "-",
            "Equal": "=",
            "Return": "Enter",
            "Escape": "Esc",
            "Delete": "Del",
            "TAB": "Tab",
            "Space": Tr.tr("Espaço")
        })

    function modNames(mask: int): list<string> {
        const list = [];
        if (mask & (1 << 6))
            list.push("Super");
        if (mask & (1 << 2))
            list.push("Ctrl");
        if (mask & (1 << 0))
            list.push("Shift");
        if (mask & (1 << 3))
            list.push("Alt");
        return list;
    }

    // Workspaces 1..0 e direções viram uma linha só: fica a primeira, com nome genérico
    function isRepeat(key: string): bool {
        if (/^[02-9]$/.test(key))
            return true;
        return /^(right|up|down)$/i.test(key);
    }

    function parse(binds: var): void {
        const cats = [];
        const byName = {};
        for (const b of binds) {
            const d = b.description ?? "";
            const sep = d.indexOf(":");
            if (sep < 0 || isRepeat(b.key))
                continue;
            const name = d.slice(0, sep).trim();
            let desc = d.slice(sep + 1).trim();
            let key = keyNames[b.key] ?? (b.key.length === 1 ? b.key.toUpperCase() : b.key);
            if (b.key === "1") {
                key = Tr.tr("Número");
                desc = desc.replace("1", Tr.tr("<número>"));
            } else if (/^left$/i.test(b.key)) {
                key = Tr.tr("Setas");
                desc = desc.replace(/ \b(left|esquerda)\b/i, Tr.tr(" <direção>"));
            }
            const mods = modNames(b.modmask);
            // Bind só do Super (ex: abrir o launcher) não repete o Super na tecla
            if (b.key === "SUPER_L" && mods[0] === "Super")
                mods.shift();
            if (!byName[name]) {
                byName[name] = { name: name, binds: [] };
                cats.push(byName[name]);
            }
            byName[name].binds.push({ mods: mods, key: key, desc: desc });
        }
        categories = cats;
    }

    Process {
        id: reader

        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.parse(JSON.parse(text));
                } catch (e) {
                    console.error("[Cheatsheet] erro lendo os atalhos:", e);
                }
            }
        }
    }

    Connections {
        target: Hypr

        function onConfigReloaded(): void {
            reader.running = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "cheatsheet"
        description: "Abrir/fechar o cheatsheet de atalhos"
        onPressed: root.toggle()
    }

    IpcHandler {
        target: "cheatsheet"

        function toggle(): void {
            root.toggle();
        }

        function open(): void {
            if (!root.open)
                root.toggle();
        }

        function close(): void {
            root.open = false;
        }

        // 0 = atalhos, 1 = comandos
        function openTab(index: int): void {
            root.tab = index;
            if (!root.open)
                root.toggle();
        }
    }
}
