pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import qs.services

// Widgets da área de trabalho (Eclipse 2.0, fase 2).
// Os tipos vêm de modules/widgets/catalogo.json (portados do ii); as instâncias colocadas
// ficam em ~/.config/eclipse/widgets.json:
//   { "instancias": [{ id, tipo, monitor, x, y, escala, opcoes }] }
// x/y são frações da tela (0–1, do canto de cima à esquerda do widget), então trocar de
// resolução ou escala não tira os widgets do lugar.
Singleton {
    id: root

    readonly property var catalogo: {
        try {
            return JSON.parse(CUtils.readFile(Quickshell.shellPath("modules/widgets/catalogo.json")));
        } catch (e) {
            console.warn("Widgets: catálogo ilegível:", e);
            return [];
        }
    }
    readonly property var porTipo: {
        const m = {};
        for (const t of catalogo)
            m[t.id] = t;
        return m;
    }
    readonly property var categorias: [...new Set(catalogo.map(t => t.categoria))]

    property alias instancias: adapter.instancias
    // modo grade: os widgets encaixam em células quadradas (colunas na largura da tela)
    property alias grade: adapter.grade
    readonly property bool gradeAtiva: grade?.ativa ?? false
    readonly property int gradeColunas: grade?.colunas ?? 60
    // espaço (px) que o ímã deixa entre dois widgets encostados
    readonly property real espacoIma: grade?.espaco ?? 3

    function definirGrade(campos: var): void {
        grade = Object.assign({
            ativa: false,
            colunas: 60
        }, grade ?? {}, campos);
    }

    // canto de cima à esquerda encaixado na célula mais próxima (px, numa tela w×h)
    function encaixarGrade(x: real, y: real, w: real, h: real): point {
        // encaixa nos pontos da grade (como no ii)
        const c = w / Math.max(4, gradeColunas);
        return Qt.point(Math.round(x / c) * c, Math.round(y / c) * c);
    }
    // modo de edição: arrastar, redimensionar, adicionar e tirar (um monitor por vez)
    property bool editando: false
    property string monitorEditando: ""
    property bool catalogoAberto: false
    // o último adicionado (a moldura dele pisca para mostrar onde entrou)
    property string recente: ""
    // selecionado no editor (Delete tira, setas empurram, Ctrl+D duplica)
    property string selecionado: ""
    // seleção múltipla (arrastar no fundo do editor marca uma área; Ctrl/Shift+clique soma/tira).
    // "selecionado" é o principal (o painel mostra a aparência dele); clicar num de fora volta a um só
    property var selecao: []
    onSelecionadoChanged: if (!selecao.includes(selecionado))
        selecao = selecionado ? [selecionado] : []
    readonly property bool varios: selecao.length > 1
    // arraste em grupo: quanto o widget puxado já andou (px); os outros da seleção somam isso
    property string arrasteOrigem: ""
    property real arrasteDx: 0
    property real arrasteDy: 0

    function selecionar(ids: var, principal: string): void {
        selecao = ids;
        selecionado = ids.length ? (ids.includes(principal) ? principal : ids[ids.length - 1]) : "";
    }

    function alternarSelecao(id: string): void {
        if (selecao.includes(id)) {
            const resto = selecao.filter(i => i !== id);
            selecionar(resto, selecionado === id ? (resto[resto.length - 1] ?? "") : selecionado);
        } else {
            selecionar([...selecao, id], id);
        }
    }

    // a seleção atual (ou só o id dado, se ele não faz parte dela)
    function alvos(id: string): var {
        return selecao.includes(id) ? selecao : [id];
    }

    // várias mudanças viram um passo só no desfazer
    property bool _lote: false
    function emLote(fn: var): void {
        _guardar("");
        _lote = true;
        try {
            fn();
        } finally {
            _lote = false;
        }
    }

    // move todos de uma vez (dx/dy em frações da tela de cada um)
    function moverGrupo(ids: var, dx: real, dy: real): void {
        // o grupo anda junto: o deslocamento é limitado pelo widget que bater primeiro na borda
        for (const id of ids) {
            const i = instancias.find(o => o.id === id);
            if (!i)
                continue;
            dx = Math.max(-i.x, Math.min(0.98 - i.x, dx));
            dy = Math.max(-i.y, Math.min(0.98 - i.y, dy));
        }
        emLote(() => {
            for (const id of ids) {
                const i = instancias.find(o => o.id === id);
                if (i)
                    _mudar(id, {
                        x: Math.max(0, Math.min(0.98, i.x + dx)),
                        y: Math.max(0, Math.min(0.98, i.y + dy))
                    });
            }
        });
    }
    // guias de alinhamento enquanto arrasta (frações da tela; -1 = sem guia)
    property real guiaX: -1
    property real guiaY: -1
    // réguas entre o widget arrastado e o vizinho em que ele vai encostar ou alinhar
    // (px da tela): [{ x1, y1, x2, y2, folga }] — folga > 0 mostra a medida do espaço
    property var reguas: []

    // desfazer/refazer das mudanças no editor (cópias da lista de instâncias)
    property var _antes: []
    property var _depois: []
    property string _ultimaChave: ""
    property real _ultimaHora: 0
    readonly property bool podeDesfazer: _antes.length > 0
    readonly property bool podeRefazer: _depois.length > 0

    // chave: mudanças seguidas com a mesma chave (ex. empurrar com as setas) viram um passo só
    function _guardar(chave: string): void {
        if (_lote)
            return;
        const agora = Date.now();
        if (chave && chave === _ultimaChave && agora - _ultimaHora < 800) {
            _ultimaHora = agora;
            return;
        }
        _ultimaChave = chave;
        _ultimaHora = agora;
        _antes = [..._antes.slice(-49), JSON.stringify(instancias)];
        _depois = [];
    }

    function desfazer(): void {
        if (!_antes.length)
            return;
        _depois = [..._depois, JSON.stringify(instancias)];
        const l = [..._antes];
        instancias = JSON.parse(l.pop());
        _antes = l;
        _ultimaChave = "";
    }

    function refazer(): void {
        if (!_depois.length)
            return;
        _antes = [..._antes, JSON.stringify(instancias)];
        const l = [..._depois];
        instancias = JSON.parse(l.pop());
        _depois = l;
        _ultimaChave = "";
    }

    readonly property string monitorFocado: Hypr.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? ""

    // camada em edição: "mesa" (área de trabalho) ou "bloqueio" (tela de bloqueio). Instância sem
    // campo "local" é da mesa
    readonly property string localAtual: Editor.ativo ? Editor.camada : "mesa"

    function localDe(i: var): string {
        return i?.local ?? "mesa";
    }

    function doMonitor(monitor: string): var {
        return instancias.filter(i => i.monitor === monitor && localDe(i) === localAtual);
    }

    // o modo de edição agora é o editor do Eclipse (services/Editor.qml), na seção Widgets
    function editar(monitor: string): void {
        Editor.abrir("widgets", monitor);
    }

    function abrirGaleria(monitor: string): void {
        Editor.abrir("widgets", monitor);
    }

    // chamado pelo Editor: liga as molduras de edição nessa tela
    function editarNoEditor(monitor: string): void {
        if (!editando) {
            _antes = [];
            _depois = [];
        }
        monitorEditando = monitor || monitorFocado;
        editando = true;
    }

    function pararEdicao(): void {
        selecionado = "";
        selecao = [];
        guiaX = -1;
        guiaY = -1;
        reguas = [];
        editando = false;
        catalogoAberto = false;
        monitorEditando = "";
    }

    function adicionar(tipo: string, monitor: string, x: real, y: real): string {
        if (!porTipo[tipo])
            return "";
        const id = `${tipo}-${Date.now().toString(36)}`;
        _guardar("");
        instancias = [...instancias, {
                id,
                tipo,
                monitor,
                x: Math.max(0, Math.min(0.95, x)),
                y: Math.max(0, Math.min(0.95, y)),
                escala: porTipo[tipo].escala ?? 1,
                opcoes: {},
                local: localAtual
            }];
        recente = id;
        selecionado = id;
        limparRecente.restart();
        return id;
    }

    function _mudar(id: string, campos: var): void {
        instancias = instancias.map(i => i.id === id ? Object.assign({}, i, campos) : i);
    }

    function mover(id: string, x: real, y: real): void {
        _guardar("");
        _mudar(id, {
            x: Math.max(0, Math.min(0.98, x)),
            y: Math.max(0, Math.min(0.98, y))
        });
    }

    // tamanho natural de cada widget e da tela dele (Moldura.registrarTamanho), para escalar pelo centro
    property var tamanhos: ({})

    // pivoX/pivoY: o ponto do widget que fica parado (0,5 = centro; 0 = esquerda/topo; 1 = direita/base)
    function escalar(id: string, escala: real, pivoX: real, pivoY: real): void {
        const px = pivoX === undefined || isNaN(pivoX) ? 0.5 : pivoX;
        const py = pivoY === undefined || isNaN(pivoY) ? 0.5 : pivoY;
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        const nova = Math.max(0.4, Math.min(3, escala));
        const t = tamanhos[id];
        const campos = {
            escala: nova
        };
        if (t && t.tw > 0 && t.th > 0) {
            const d = nova - (i.escala ?? 1);
            campos.x = Math.max(0, Math.min(0.98, i.x - t.w * d * px / t.tw));
            campos.y = Math.max(0, Math.min(0.98, i.y - t.h * d * py / t.th));
        }
        _guardar(`escalar:${id}`);
        _mudar(id, campos);
    }

    function definirOpcao(id: string, chave: string, valor: var): void {
        const i = instancias.find(i => i.id === id);
        if (i)
            _mudar(id, {
                opcoes: Object.assign({}, i.opcoes ?? {}, {
                    [chave]: valor
                })
            });
    }

    function remover(id: string): void {
        _guardar("");
        instancias = instancias.filter(i => i.id !== id);
        if (selecao.includes(id))
            selecao = selecao.filter(i => i !== id);
        if (selecionado === id)
            selecionado = selecao[selecao.length - 1] ?? "";
    }

    // empurra o widget (setas do teclado); dx/dy em frações da tela. Com Shift anda 1 px; com a grade ligada anda
    // uma célula por vez (o sinal de dx/dy diz a direção)
    function empurrar(id: string, dx: real, dy: real, fino: bool): void {
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        // Shift: anda 1 px de verdade, ignorando a grade
        const tela = fino ? Quickshell.screens.find(s => s.name === i.monitor) : null;
        if (tela) {
            dx = Math.sign(dx) / tela.width;
            dy = Math.sign(dy) / tela.height;
        } else if (gradeAtiva) {
            const cx = 1 / Math.max(4, gradeColunas);
            dx = Math.sign(dx) * cx;
            dy = Math.sign(dy) * cx * 16 / 9;
        }
        _guardar(`empurrar:${id}`);
        _mudar(id, {
            x: Math.max(0, Math.min(0.98, i.x + dx)),
            y: Math.max(0, Math.min(0.98, i.y + dy))
        });
    }

    // na frente dos outros (a ordem da lista é a ordem de desenho)
    function paraFrente(id: string): void {
        const i = instancias.find(i => i.id === id);
        if (!i || instancias[instancias.length - 1].id === id)
            return;
        _guardar("");
        instancias = [...instancias.filter(o => o.id !== id), i];
    }

    // atrás de todos
    function paraTras(id: string): void {
        const i = instancias.find(i => i.id === id);
        if (!i || instancias[0].id === id)
            return;
        _guardar("");
        instancias = [i, ...instancias.filter(o => o.id !== id)];
    }

    // retângulo de um widget em frações da tela (tamanho visível, com a escala)
    function _caixa(i: var): var {
        const t = tamanhos[i.id];
        const w = t && t.tw > 0 ? t.w * (i.escala ?? 1) / t.tw : 0;
        const h = t && t.th > 0 ? t.h * (i.escala ?? 1) / t.th : 0;
        return {
            x: i.x,
            y: i.y,
            w,
            h
        };
    }

    // alinha vários pela caixa do grupo: esquerda, centroH, direita, topo, centroV, base
    function alinhar(ids: var, modo: string): void {
        const lista = instancias.filter(i => ids.includes(i.id));
        if (lista.length < 2)
            return;
        const cx = lista.map(_caixa);
        const x0 = Math.min(...cx.map(c => c.x)), x1 = Math.max(...cx.map(c => c.x + c.w));
        const y0 = Math.min(...cx.map(c => c.y)), y1 = Math.max(...cx.map(c => c.y + c.h));
        _guardar("");
        _lote = true;
        lista.forEach((i, n) => {
            const c = cx[n];
            const campos = {};
            if (modo === "esquerda")
                campos.x = x0;
            else if (modo === "centroH")
                campos.x = (x0 + x1) / 2 - c.w / 2;
            else if (modo === "direita")
                campos.x = x1 - c.w;
            else if (modo === "topo")
                campos.y = y0;
            else if (modo === "centroV")
                campos.y = (y0 + y1) / 2 - c.h / 2;
            else if (modo === "base")
                campos.y = y1 - c.h;
            _mudar(i.id, campos);
        });
        _lote = false;
    }

    // espaço igual entre vários (eixo "x" ou "y"), mantendo o primeiro e o último no lugar
    function distribuir(ids: var, eixo: string): void {
        const lista = instancias.filter(i => ids.includes(i.id)).map(i => ({
                    i,
                    c: _caixa(i)
                }));
        if (lista.length < 3)
            return;
        const pos = eixo === "x" ? "x" : "y", tam = eixo === "x" ? "w" : "h";
        lista.sort((a, b) => a.c[pos] - b.c[pos]);
        const inicio = lista[0].c[pos], fim = lista[lista.length - 1].c[pos] + lista[lista.length - 1].c[tam];
        const ocupado = lista.reduce((s, o) => s + o.c[tam], 0);
        const vao = (fim - inicio - ocupado) / (lista.length - 1);
        _guardar("");
        _lote = true;
        let p = inicio;
        for (const o of lista) {
            _mudar(o.i.id, {
                [pos]: p
            });
            p += o.c[tam] + vao;
        }
        _lote = false;
    }

    function tamanhoOriginal(id: string): void {
        escalar(id, 1, 0.5, 0.5);
    }

    // aparência de um widget (opcoes.aparencia): opacidade, fundo desfocado, cor, sombra
    function aparenciaDe(id: string): var {
        return instancias.find(i => i.id === id)?.opcoes?.aparencia ?? ({});
    }

    function definirAparencia(id: string, campos: var): void {
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        _guardar(`aparencia:${id}:${Object.keys(campos).join(",")}`);
        _mudar(id, {
            opcoes: Object.assign({}, i.opcoes ?? {}, {
                aparencia: Object.assign({}, i.opcoes?.aparencia ?? {}, campos)
            })
        });
    }

    function removerTipo(tipo: string): void {
        instancias = instancias.filter(i => i.tipo !== tipo);
    }

    function duplicar(id: string): void {
        const i = instancias.find(i => i.id === id);
        if (i)
            adicionar(i.tipo, i.monitor, i.x + 0.02, i.y + 0.02);
    }

    Timer {
        id: limparRecente

        interval: 2500
        onTriggered: root.recente = ""
    }

    IpcHandler {
        target: "widgets"

        // modo de edição na tela em foco (Esc ou "Pronto" para sair)
        function editar(): void {
            root.editar("");
        }

        // modo de edição com a galeria aberta
        function adicionar(): void {
            root.abrirGaleria("");
        }

        // o mesmo, numa tela específica (nome do monitor, ex. DP-1)
        function editarEm(monitor: string): void {
            root.editar(monitor);
        }

        function adicionarEm(monitor: string): void {
            root.abrirGaleria(monitor);
        }

        // põe um widget pelo id do catálogo (ex. clock_cookie) numa tela, em x/y de 0 a 1
        function colocar(tipo: string, monitor: string, x: real, y: real): string {
            return root.adicionar(tipo, monitor || root.monitorFocado, x, y);
        }

        function remover(id: string): void {
            root.remover(id);
        }

        // tamanho natural (px, escala 1) de cada widget colocado, em JSON
        function medidas(): string {
            return JSON.stringify(root.tamanhos);
        }

        // tamanho (0.4 a 3), pelo centro
        function escalar(id: string, escala: real): void {
            root.escalar(id, escala, 0.5, 0.5);
        }

        function selecionar(id: string): void {
            root.selecionado = id;
        }

        // aparência por IPC (JSON, ex. {"desfoque":true,"cor":"primaria"})
        function aparencia(id: string, json: string): void {
            root.definirAparencia(id, JSON.parse(json));
        }

        function grade(ativa: bool): void {
            root.definirGrade({
                ativa
            });
        }

        function tipos(): string {
            return root.catalogo.map(t => `${t.id}\t${t.categoria}\t${t.nome}`).join("\n");
        }

        function pronto(): void {
            Editor.fechar();
        }

        function alternar(): void {
            Editor.alternar("widgets");
        }

        function listar(): string {
            return root.instancias.map(i => `${i.id}\t${i.monitor}\t${Math.round(i.x * 100)}%,${Math.round(i.y * 100)}%`).join("\n");
        }
    }

    // gravar na hora a cada mudança perdia mudanças seguidas (mover um grupo = várias atribuições):
    // a releitura disparada pela 1ª gravação chegava depois e devolvia a lista antiga. Agora junta
    // as mudanças e grava uma vez; a releitura do próprio arquivo logo depois de gravar é ignorada
    property real _gravadoEm: 0
    Timer {
        id: gravar

        interval: 150
        onTriggered: {
            arquivo.writeAdapter();
            root._gravadoEm = Date.now();
        }
    }

    FileView {
        id: arquivo

        path: `${Quickshell.env("HOME")}/.config/eclipse/widgets.json`
        watchChanges: true
        onFileChanged: if (!gravar.running && Date.now() - root._gravadoEm > 800)
            reload()
        onAdapterUpdated: gravar.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property var instancias: []
            property var grade: ({
                    ativa: false,
                    colunas: 60
                })
        }
    }
}
