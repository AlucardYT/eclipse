pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.services

// Wallpaper no ritmo: assets/scripts/wallbeat.py lê o grave (da saída inteira ou só
// dos apps escolhidos) e aqui vira zoom/balanço, aplicado no Loader do wallpaper em
// modules/background/Background.qml. Cenas do WE ficam de fora (outro processo).
Singleton {
    id: root

    readonly property bool pulseOn: ShellExtras.wallBeatMode !== "balancar"
    readonly property bool shakeOn: ShellExtras.wallBeatMode !== "pulsar"
    readonly property real intensity: ShellExtras.wallBeatIntensity

    // Um alvo (object.serial) por stream dos apps escolhidos
    readonly property var targets: {
        const apps = ShellExtras.wallBeatApps ?? [];
        if (!apps.length)
            return [];
        const out = [];
        for (const node of Audio.streams) {
            const props = node?.properties ?? {};
            if (!node?.audio || props["media.class"] !== "Stream/Output/Audio")
                continue;
            if (apps.includes(props["application.name"] || node.name || ""))
                out.push(String(props["object.serial"] ?? node.id));
        }
        return out;
    }
    // Audio.streams muda toda hora (array novo, mesmo conteúdo): só reinicia se a lista mudar de fato
    readonly property string targetKey: targets.join(" ")
    readonly property bool filtered: (ShellExtras.wallBeatApps ?? []).length > 0

    // Fundo coberto (WallpaperPauser: 2+ janelas ou uma janela grande, a mesma regra que
    // pausa o vídeo) também desliga: cada quadro do balanço faz o Hyprland refazer o blur
    // da tela inteira por trás das janelas, pra um movimento que mal aparece desfocado.
    // Com apps escolhidos, só liga se algum player estiver tocando: o stream do Spotify
    // existe mesmo pausado, e o wallbeat.py ficava fazendo FFT de silêncio a 60 Hz (~3 %)
    readonly property bool active: ShellExtras.wallBeat && !GameMode.enabled && !WallpaperPauser.paused && (filtered ? (targets.length > 0 && Players.list.some(p => p.isPlaying)) : (!ShellExtras.wallBeatOnlyPlaying || (Players.active?.isPlaying ?? false)))

    // Saída (identidade quando parado)
    property real zoom: 1
    property real dx: 0
    property real dy: 0
    property real rot: 0

    // Estado interno
    property real target: 0
    property real env: 0
    property real kick: 0
    property real amount: 0 // 0..1, liga/desliga suave
    property real px: 0
    property real py: 0
    property real pr: 0
    property real vx: 0
    property real vy: 0
    property real vr: 0
    readonly property bool settled: !active && amount < 0.001
    // Ligado mas sem som: o FrameAnimation para (nada muda na tela) até chegar dado novo
    property bool resting: false
    property int failures: 0

    function beat(): void {
        kick = 1;
        const a = Math.random() * Math.PI * 2;
        vx += Math.cos(a) * 12;
        vy += Math.sin(a) * 12;
        vr += (Math.random() < 0.5 ? -1 : 1) * 12;
    }

    function restart(): void {
        proc.running = false;
        failures = 0;
        restartTimer.interval = 200;
        if (active)
            restartTimer.restart();
    }

    onTargetKeyChanged: restart()
    onActiveChanged: {
        if (!active)
            target = 0;
        resting = false;
        restart();
    }

    Timer {
        id: restartTimer

        interval: 200
        onTriggered: proc.running = root.active
    }

    // O script sai sozinho quando os streams somem; se sair com o efeito ainda ligado,
    // tenta de novo com espera crescente (e desiste se ele falhar logo de cara várias vezes)
    Timer {
        id: aliveTimer

        interval: 10000
        onTriggered: root.failures = 0
    }

    Process {
        id: proc

        command: ["python3", Quickshell.shellDir + "/assets/scripts/wallbeat.py", ...root.targets]
        onStarted: aliveTimer.restart()
        onExited: {
            aliveTimer.stop();
            root.target = 0;
            if (!root.active || restartTimer.running || root.failures >= 5)
                return;
            root.failures++;
            restartTimer.interval = Math.min(30000, 1000 * Math.pow(2, root.failures));
            restartTimer.restart();
        }
        stdout: SplitParser {
            onRead: data => {
                const parts = data.split(" ");
                root.target = parseFloat(parts[0]) || 0;
                if (parts[1] === "1")
                    root.beat();
                if (root.target > 0.002 || parts[1] === "1")
                    root.resting = false;
            }
        }
    }

    FrameAnimation {
        // Em tela de 120 Hz+ anda a cada 2 quadros (~72 fps a 144 Hz), como o Visualiser:
        // metade dos quadros do fundo (e do blur do Hyprland) com o passo regular
        property real acc: 0

        running: !root.settled && !root.resting
        onRunningChanged: acc = 0
        onTriggered: {
            acc += frameTime;
            if (acc < 1 / 90)
                return;
            const dt = Math.min(acc, 0.05);
            acc = 0;
            const k = root.intensity;

            root.amount += ((root.active ? 1 : 0) - root.amount) * (1 - Math.exp(-dt * 4));
            const t = root.active ? root.target : 0;
            root.env += (t - root.env) * (1 - Math.exp(-dt * (t > root.env ? 30 : 7)));
            root.kick *= Math.exp(-dt * 7);

            // Mola amortecida pro balanço (volta ao centro sozinha)
            const stiff = 160, damp = 11;
            root.vx += (-stiff * root.px - damp * root.vx) * dt;
            root.vy += (-stiff * root.py - damp * root.vy) * dt;
            root.vr += (-stiff * root.pr - damp * root.vr) * dt;
            root.px = Math.max(-1, Math.min(1, root.px + root.vx * dt));
            root.py = Math.max(-1, Math.min(1, root.py + root.vy * dt));
            root.pr = Math.max(-1, Math.min(1, root.pr + root.vr * dt));

            const a = root.amount;
            const shake = root.shakeOn ? a * k : 0;
            // Folga pra tremida e rotação não mostrarem a borda
            const overscan = shake * 0.04;
            const pulse = root.pulseOn ? a * k * (0.012 * root.env + 0.035 * root.kick) : 0;
            root.zoom = 1 + overscan + pulse;
            root.dx = root.px * 10 * shake;
            root.dy = root.py * 10 * shake;
            root.rot = root.pr * 0.4 * shake;

            // Tudo parado (sem som, mola em repouso): dorme até o próximo dado
            if (root.active && root.amount > 0.999 && root.target < 0.002 && root.env < 0.002 && root.kick < 0.002
                    && Math.abs(root.px) + Math.abs(root.py) + Math.abs(root.pr) < 0.002
                    && Math.abs(root.vx) + Math.abs(root.vy) + Math.abs(root.vr) < 0.02)
                root.resting = true;
        }
    }
}
