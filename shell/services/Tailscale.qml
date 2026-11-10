pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.I18n
import qs.services
import qs.i18n

// Plugin Tailscale (portado de github.com/martijnhe/caelestia-tailscale): estado por
// `tailscale status --json` e `tailscale debug prefs`, ações pelo CLI. Mudar algo exige o
// usuário ser operador do tailscaled (`tailscale set --operator=$USER`, liberado no popout).
// Liga/desliga em Nexus › Plugins (ShellExtras.pluginTailscale).
// Consulta a cada 3 s só com o popout aberto (Ref no popout); fechado, a cada 2 min e só o status
// (o ícone da barra só mostra ligado/desligado, nó de saída e login pendente). Ações e o popout
// abrindo já chamam refresh() na hora.
Singleton {
    id: root

    property int refCount: 0
    readonly property bool enabled: ShellExtras.pluginTailscale

    property bool installed: true
    property string backendState: "Unknown" // Running | Stopped | NeedsLogin | NeedsMachineAuth | Starting | NoState
    readonly property bool running: backendState === "Running"
    property bool daemonOnline: false
    property var self: null
    property list<var> peers: []
    property string peersKey // o que o ícone da barra usa de cada peer (fechado, só troca a lista se isso mudar)
    property var tailnet: null
    property string account
    property list<string> health: []
    property var prefs: ({})
    property list<var> accounts: []
    property bool isOperator: true
    property string user: Quickshell.env("USER")

    readonly property list<var> exitNodes: peers.filter(p => p.exitNodeOption)
    readonly property var currentExitNode: peers.find(p => p.exitNode) ?? null
    readonly property int onlineCount: peers.filter(p => p.online).length
    readonly property list<string> selfIps: self?.ips ?? []

    // UI state kept here so it survives the popout unloading
    property string page: "devices" // devices | exit | accounts | settings
    property string filter: "online" // online | all
    property string pending // action currently running
    property string lastError
    property string loginUrl

    property alias settings: settingsAdapter

    readonly property url logo: Qt.resolvedUrl("../assets/tailscale/tailscale.svg")

    // ---------- Helpers ----------

    function shortName(dns: string, host: string): string {
        return (dns || "").split(".")[0] || host;
    }

    function lastSeenText(iso: string): string {
        if (!iso || iso.startsWith("0001"))
            return Tr.tr("nunca visto");
        const s = Math.max(0, Math.round((Date.now() - new Date(iso).getTime()) / 1000));
        if (s < 120)
            return Tr.tr("visto agora");
        if (s < 3600)
            return Tr.tr("visto há %1 min").arg(Math.floor(s / 60));
        if (s < 86400)
            return Tr.tr("visto há %1 h").arg(Math.floor(s / 3600));
        return Tr.tr("visto há %1 d").arg(Math.floor(s / 86400));
    }

    function formatBytes(bytes: real): string {
        const units = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (bytes >= 1024 && i < units.length - 1) {
            bytes /= 1024;
            i++;
        }
        return `${bytes.toFixed(i === 0 || bytes >= 10 ? 0 : 1)} ${units[i]}`;
    }

    function osIcon(os: string): string {
        switch ((os || "").toLowerCase()) {
        case "android":
        case "ios":
            return "smartphone";
        case "windows":
        case "macos":
            return "laptop";
        case "linux":
            return "computer";
        }
        return "devices";
    }

    function copy(text: string, what: string): void {
        Quickshell.clipboardText = text;
        if (settings.notifications)
            Toaster.toast(Tr.tr("Copiado"), what ? `${what}: ${text}` : text, "content_copy", Toast.Info);
    }

    function fail(message: string): void {
        lastError = message;
        if (settings.notifications)
            Toaster.toast(Tr.tr("Tailscale"), message, "vpn_lock", Toast.Error);
    }

    // Runs a tailscale command; onDone(ok, stdout, stderr)
    function run(args: var, onDone: var): void {
        const proc = procComp.createObject(root, {
            command: ["tailscale", ...args],
            onDone: onDone ?? null
        });
        proc.running = true;
    }

    // State-changing command with pending state, operator detection and refresh
    function act(name: string, args: var, onOk: var): void {
        pending = name;
        lastError = "";
        run(args, (ok, out, err) => {
            pending = "";
            if (ok) {
                onOk?.(out);
            } else if (/access denied|permission denied|operator/i.test(err)) {
                isOperator = false;
                fail(Tr.tr("Sem permissão para controlar o Tailscale. Use “Permitir controle” para resolver uma vez."));
            } else {
                fail(err.trim().split("\n")[0] || Tr.tr("tailscale %1 falhou").arg(args[0]));
            }
            refresh();
        });
    }

    // ---------- Polling ----------

    function refresh(): void {
        run(["status", "--json"], (ok, out, err) => {
            if (!ok && !out) {
                daemonOnline = false;
                backendState = "NoState";
                return;
            }
            let d;
            try {
                d = JSON.parse(out);
            } catch (e) {
                return;
            }
            daemonOnline = true;
            const wasRunning = running;
            backendState = d.BackendState ?? "Unknown";
            tailnet = d.CurrentTailnet ?? null;
            health = d.Health ?? [];
            const users = d.User ?? {};
            const node = n => ({
                        id: n.ID,
                        name: shortName(n.DNSName, n.HostName),
                        host: n.HostName,
                        dns: (n.DNSName || "").replace(/\.$/, ""),
                        os: n.OS,
                        ips: n.TailscaleIPs ?? [],
                        online: n.Online ?? false,
                        active: n.Active ?? false,
                        lastSeen: n.LastSeen ?? "",
                        exitNode: n.ExitNode ?? false,
                        exitNodeOption: n.ExitNodeOption ?? false,
                        relay: n.Relay ?? "",
                        direct: !!n.CurAddr,
                        rx: n.RxBytes ?? 0,
                        tx: n.TxBytes ?? 0,
                        owner: users[n.UserID]?.LoginName ?? "",
                        expired: n.Expired ?? false
                    });
            self = d.Self ? node(d.Self) : null;
            account = users[d.Self?.UserID]?.LoginName ?? "";
            const newPeers = Object.values(d.Peer ?? {}).map(node).sort((a, b) => (b.online - a.online) || a.name.localeCompare(b.name));
            // Fechado, rx/tx/lastSeen mudam a cada consulta mas ninguém mostra: não recria a lista à toa
            const key = newPeers.map(p => `${p.id}:${p.name}:${p.online}:${p.exitNode}:${p.exitNodeOption}:${p.expired}`).join("|");
            if (refCount > 0 || key !== peersKey) {
                peers = newPeers;
                peersKey = key;
            }
            if (settings.notifications && wasRunning !== running && backendState !== "Unknown")
                Toaster.toast(running ? Tr.tr("Tailscale conectado") : Tr.tr("Tailscale desconectado"), tailnet?.Name ?? "", running ? "vpn_lock" : "vpn_lock_2", Toast.Info);
        });

        if (refCount === 0 && Object.keys(prefs).length > 0)
            return;
        run(["debug", "prefs"], (ok, out) => {
            if (!ok)
                return;
            try {
                const p = JSON.parse(out);
                prefs = {
                    shieldsUp: p.ShieldsUp ?? false,
                    acceptRoutes: p.RouteAll ?? false,
                    acceptDns: p.CorpDNS ?? true,
                    exitNodeAllowLan: p.ExitNodeAllowLANAccess ?? false,
                    runSsh: p.RunSSH ?? false,
                    wantRunning: p.WantRunning ?? false,
                    advertiseExitNode: (p.AdvertiseRoutes ?? []).includes("0.0.0.0/0"),
                    operator: p.OperatorUser ?? ""
                };
                if (prefs.operator)
                    isOperator = prefs.operator === user;
            } catch (e) {}
        });
    }

    function refreshAccounts(): void {
        run(["switch", "--list"], (ok, out, err) => {
            if (!ok) {
                if (/access denied/i.test(err))
                    isOperator = false;
                return;
            }
            // ID  Tailnet  Account (current marked with *)
            accounts = out.split("\n").slice(1).filter(l => l.trim()).map(l => {
                const cols = l.trim().split(/\s+/);
                const current = l.trim().endsWith("*");
                return {
                    id: cols[0],
                    tailnet: cols[1] ?? "",
                    account: (cols[cols.length - 1] ?? "").replace(/\*$/, ""),
                    current
                };
            });
        });
    }

    // ---------- Actions ----------

    function setRunning(up: bool): void {
        act(up ? "up" : "down", [up ? "up" : "down"]);
    }

    function setExitNode(peer: var): void {
        act("exitNode", ["set", `--exit-node=${peer ? peer.ips[0] : ""}`]);
    }

    function setPref(name: string, flag: string, value: bool): void {
        act(name, ["set", `--${flag}=${value}`]);
    }

    function switchAccount(acc: var): void {
        act("switch", ["switch", acc.id], () => refreshAccounts());
    }

    function cycleAccount(): void {
        if (accounts.length < 2)
            return;
        const i = accounts.findIndex(a => a.current);
        switchAccount(accounts[(i + 1) % accounts.length]);
    }

    // `tailscale login` prints an auth URL and waits until it's used
    function addAccount(): void {
        pending = "login";
        loginUrl = "";
        loginProc.running = true;
    }

    function grantOperator(): void {
        pending = "operator";
        const proc = procComp.createObject(root, {
            command: ["pkexec", "tailscale", "set", `--operator=${user}`],
            onDone: (ok, out, err) => {
                pending = "";
                if (ok) {
                    isOperator = true;
                    lastError = "";
                    refreshAccounts();
                    if (settings.notifications)
                        Toaster.toast(Tr.tr("Tailscale"), Tr.tr("%1 agora controla o Tailscale").arg(user), "vpn_lock", Toast.Success);
                } else {
                    fail(err.trim() || Tr.tr("Não concedido"));
                }
                refresh();
            }
        });
        proc.running = true;
    }

    function openAdmin(): void {
        Qt.openUrlExternally("https://login.tailscale.com/admin/machines");
    }

    Component {
        id: procComp

        Process {
            id: proc

            property var onDone
            property int exitCode: -1
            property int remaining: 3 // exit + both streams

            function part(): void {
                if (--remaining === 0) {
                    onDone?.(exitCode === 0, out.text, err.text);
                    Qt.callLater(() => proc.destroy());
                }
            }

            stdout: StdioCollector {
                id: out

                onStreamFinished: proc.part()
            }
            stderr: StdioCollector {
                id: err

                onStreamFinished: proc.part()
            }
            onExited: code => {
                exitCode = code;
                part();
            }
        }
    }

    Process {
        id: loginProc

        command: ["tailscale", "login"]
        stderr: SplitParser {
            onRead: line => {
                const url = line.match(/https:\/\/\S+/)?.[0];
                if (url && !root.loginUrl) {
                    root.loginUrl = url;
                    Qt.openUrlExternally(url);
                }
            }
        }
        stdout: SplitParser {
            onRead: line => {
                const url = line.match(/https:\/\/\S+/)?.[0];
                if (url && !root.loginUrl) {
                    root.loginUrl = url;
                    Qt.openUrlExternally(url);
                }
            }
        }
        onExited: code => {
            root.pending = "";
            root.loginUrl = "";
            if (code !== 0)
                root.fail(Tr.tr("Adicionar conta foi cancelado ou falhou"));
            root.refresh();
            root.refreshAccounts();
        }
    }

    FileView {
        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/eclipse/tailscale.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: settingsAdapter

            property bool notifications: true
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v tailscale"]
        onExited: code => root.installed = code === 0
    }

    Timer {
        interval: root.refCount > 0 ? 3000 : 120000
        running: root.enabled && root.installed
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    onRefCountChanged: if (refCount > 0) {
        refresh();
        refreshAccounts();
    }
}
