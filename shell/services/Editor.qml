pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Eclipse.Config
import qs.services

// Editor do Eclipse (modules/editor): o jeito de personalizar o visual, como o modo de edição
// do ii. A área de trabalho encolhe para um cartão (wallpaper, widgets e relógio, via
// components/misc/CartaoEditor.qml) com a barra de ferramentas em cima e o painel à direita:
// estilo e presets, papel de parede, widgets, barra e dock. O Nexus fica com o sistema e as
// opções avançadas.
Singleton {
    id: root

    // seções do painel, na ordem da barra de ferramentas
    readonly property var secoes: ["estilo", "papel", "widgets", "barra", "dock", "bloqueio"]

    property bool ativo: false
    property string monitor: ""
    property string secao: "estilo"
    // o que o cartão mostra e onde os widgets entram: "mesa" (área de trabalho) ou "bloqueio"
    // (prévia da tela de bloqueio). A seção Bloqueio liga; as de área de trabalho desligam
    property string camada: "mesa"
    readonly property bool noBloqueio: camada === "bloqueio" && visivel
    onSecaoChanged: {
        if (secao === "bloqueio")
            camada = "bloqueio";
        else if (secao !== "widgets")
            camada = "mesa";
    }
    onCamadaChanged: Widgets.selecionar([], "")
    // 0 → área de trabalho inteira, 1 → cartão (anima na entrada e na saída)
    property real progresso: ativo ? 1 : 0
    readonly property bool visivel: ativo || progresso > 0.001

    // workspace de onde veio (o editor vai para um vazio, para o fundo aparecer inteiro)
    property string wsAnterior: ""

    // painel lateral aberto (Tab ou o botão da barra de ferramentas esconde, e o cartão cresce)
    property bool painelAberto: true
    property real abertura: painelAberto ? 1 : 0

    // página do Nexus aberta no painel: ele alarga (as páginas do Nexus não cabem em 400 px)
    property bool painelLargo: false
    property real larguraPainel: painelLargo ? 600 : 400

    Behavior on larguraPainel {
        NumberAnimation {
            duration: Math.round(420 * Sunrice.motion.spatialScale)
            easing: Tokens.anim.emphasizedDecel
        }
    }
    readonly property int faixaTopo: 104
    readonly property int faixaBaixo: 64
    readonly property int margem: 24
    readonly property real raio: Tokens.rounding.extraLarge * 1.4
    readonly property color corFundo: Colours.palette.m3surfaceContainerLow

    Behavior on abertura {
        NumberAnimation {
            duration: Math.round(380 * Sunrice.motion.spatialScale)
            easing: Tokens.anim.emphasizedDecel
        }
    }

    // abrir devagar e desacelerando; fechar rápido e acelerando (movimento reduzido encurta)
    Behavior on progresso {
        NumberAnimation {
            duration: Math.round((root.ativo ? 520 : 260) * Sunrice.motion.spatialScale)
            easing: root.ativo ? Tokens.anim.emphasizedDecel : Tokens.anim.emphasizedAccel
        }
    }

    function abrir(secao: string, monitor: string): void {
        if (secao && secoes.includes(secao))
            root.secao = secao;
        if (root.secao === "bloqueio")
            root.camada = "bloqueio";
        const m = monitor || Hypr.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
        if (!ativo) {
            root.monitor = m;
            // vai para um workspace vazio nesse monitor (se o atual tiver janelas)
            const ws = Hypr.focusedWorkspace;
            if (ws && Hypr.focusedMonitor?.name === m && (ws.toplevels?.values?.length ?? 0) > 0 && !ws.name.startsWith("special:")) {
                wsAnterior = String(ws.id);
                // o primeiro workspace sem janela (1–20, o limite do Hyprland aqui); o
                // seletor "emptym" do Hyprland não funcionava pela API em Lua
                // (e que não seja de outro monitor, para não pular de tela)
                const ocupados = new Set(Hypr.toplevels.values.map(t => t.workspace?.id).filter(i => i !== undefined));
                for (const w of Hyprland.workspaces.values)
                    if (w.monitor && w.monitor.name !== m)
                        ocupados.add(w.id);
                let livre = 0;
                for (let i = 1; i <= 20 && !livre; i++)
                    if (!ocupados.has(i))
                        livre = i;
                if (livre)
                    Hypr.focusWorkspace(livre);
                else
                    wsAnterior = "";
            } else {
                wsAnterior = "";
            }
        }
        // já aberto em outra tela (ou numa que sumiu): vem para a tela pedida
        if (ativo && m && m !== root.monitor) {
            const st0 = _estado();
            if (st0)
                st0.dock = false;
            root.monitor = m;
        }
        ativo = true;
        Widgets.editarNoEditor(root.monitor);
        // a dock aparece na prévia (ela some sozinha quando o mouse sai da borda)
        const st = _estado();
        if (st)
            st.dock = true;
    }

    function _estado(): var {
        const tela = Quickshell.screens.find(s => s.name === root.monitor);
        return tela ? ShellState.forScreen(tela) : null;
    }

    function fechar(): void {
        if (!ativo)
            return;
        ativo = false;
        camada = "mesa";
        Widgets.pararEdicao();
        const st = _estado();
        if (st)
            st.dock = false;
        if (wsAnterior) {
            Hypr.focusWorkspace(wsAnterior);
            wsAnterior = "";
        }
    }

    function alternar(secao: string): void {
        if (ativo && (!secao || secao === root.secao))
            fechar();
        else
            abrir(secao, "");
    }

    function zonaBarra(tela: string): int {
        const cfg = GlobalConfig.forScreen(tela);
        return Visibilities.bars.get(tela)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + cfg.border.thickness);
    }

    // Retângulo do cartão numa tela de w×h, no progresso atual: { x, y, s, p }. Como a visão
    // geral do GNOME: o cartão fica no meio da tela (a barra e a dock vão junto, dentro dele),
    // com espaço igual dos dois lados para o painel caber à direita sem cobrir o cartão.
    function geometria(tela: string, w: real, h: real): var {
        const p = tela === root.monitor ? root.progresso : 0;
        if (p <= 0 || w <= 0 || h <= 0)
            return {
                x: 0,
                y: 0,
                s: 1,
                p: 0
            };
        // o cartão fica no meio do espaço livre à esquerda do painel (antes era centrado na tela,
        // com uma faixa vazia do tamanho do painel do outro lado, e ficava bem menor)
        const livre = w - (root.larguraPainel + root.margem * 2) * root.abertura;
        const lw = Math.max(100, livre - root.margem * 4);
        const lh = Math.max(100, h - root.faixaTopo - root.faixaBaixo);
        const s = Math.min(lw / w, lh / h);
        const cx = (livre - w * s) / 2;
        const cy = root.faixaTopo + (lh - h * s) / 2;
        return {
            x: cx * p,
            y: cy * p,
            s: 1 + (s - 1) * p,
            p
        };
    }

    // ponto da tela → fração da área de trabalho (0..1), dentro do cartão
    function paraCartao(tela: string, w: real, h: real, px: real, py: real): point {
        const g = geometria(tela, w, h);
        return Qt.point((px - g.x) / (w * g.s), (py - g.y) / (h * g.s));
    }

    IpcHandler {
        target: "editor"

        // abre o editor na tela em foco (seção: estilo, papel, widgets, barra, dock, bloqueio)
        function abrir(secao: string): void {
            root.abrir(secao, "");
        }

        function abrirEm(secao: string, monitor: string): void {
            root.abrir(secao, monitor);
        }

        function fechar(): void {
            root.fechar();
        }

        function alternar(): void {
            root.alternar("");
        }
    }
}
