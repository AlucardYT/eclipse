pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.services

// Presets do visual (editor do Eclipse › Estilo): uma cópia das opções do shell, dos widgets
// (posições e opções), do relógio, com o wallpaper e o esquema de cores da hora, para voltar
// a ela num clique. Ficam em ~/.config/eclipse/presets/<id>/ (os arquivos + preset.json +
// previa.jpg); a ordem é o presets/indice.json. Aplicar copia os arquivos de volta (cada
// serviço recarrega sozinho quando o arquivo dele muda) e troca wallpaper e cores. Antes de
// aplicar, o estado atual vai para "_anterior" (desfazer).
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string config: `${home}/.config/eclipse`
    readonly property string pasta: `${config}/presets`
    // o que entra num preset: nome dentro da pasta do preset → arquivo de verdade
    readonly property var arquivos: ({
            "shell.json": `${config}/shell.json`,
            "shell-tokens.json": `${config}/shell-tokens.json`,
            "extras.json": `${config}/extras.json`,
            "dock.json": `${config}/dock.json`,
            "opcoes.json": `${config}/opcoes.json`,
            "widgets.json": `${config}/widgets.json`,
            "widgets-ii.json": `${config}/widgets-ii.json`,
            "relogio-end4.json": `${home}/.config/illogical-impulse/config.json`
        })
    readonly property string idAnterior: "_anterior"

    // [{ id, nome, criado (ms), wallpaper, esquema: { name, flavour, mode, variant }, cores: [hex], previa }]
    property var lista: []
    readonly property var visiveis: lista.filter(p => p.id !== idAnterior)
    readonly property bool temAnterior: lista.some(p => p.id === idAnterior)
    // último preset aplicado ou salvo (fica marcado na lista)
    property string atual: ""
    // muda a cada gravação, para as prévias recarregarem a imagem
    property int revisao: 0

    function recarregar(): void {
        let ids = [];
        try {
            if (CUtils.fileExists(`${pasta}/indice.json`))
                ids = JSON.parse(CUtils.readFile(`${pasta}/indice.json`) || "[]");
        } catch (e) {
            ids = [];
        }
        const out = [];
        for (const id of ids) {
            try {
                const p = JSON.parse(CUtils.readFile(`${pasta}/${id}/preset.json`));
                p.id = id;
                p.previa = CUtils.fileExists(`${pasta}/${id}/previa.jpg`) ? `file://${pasta}/${id}/previa.jpg` : "";
                out.push(p);
            } catch (e) {
                console.warn("Presets: preset ilegível, ignorado:", id);
            }
        }
        lista = out;
        try {
            atual = JSON.parse(CUtils.readFile(`${pasta}/atual.json`) || "{}").id ?? atual;
        } catch (e) {}
    }

    function _gravarIndice(ids: var): void {
        CUtils.mkdirp(pasta);
        CUtils.writeFile(`${pasta}/indice.json`, JSON.stringify(ids, null, 2) + "\n");
    }

    function _marcarAtual(id: string): void {
        atual = id;
        CUtils.mkdirp(pasta);
        CUtils.writeFile(`${pasta}/atual.json`, JSON.stringify({
            id
        }) + "\n");
    }

    // nome → id seguro para nome de pasta, sem repetir um que já existe
    function _novoId(nome: string): string {
        let base = nome.toLowerCase();
        try {
            base = base.normalize("NFD").replace(/[̀-ͯ]/g, "");
        } catch (e) {}
        base = base.replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "") || "preset";
        let id = base;
        for (let n = 2; lista.some(p => p.id === id) || id === idAnterior; n++)
            id = `${base}-${n}`;
        return id;
    }

    function _url(caminho: string): url {
        return Qt.resolvedUrl(`file://${caminho}`);
    }

    function _copiarPara(id: string, nome: string): void {
        const dir = `${pasta}/${id}`;
        CUtils.mkdirp(dir);
        const guardados = [];
        for (const [a, real] of Object.entries(arquivos)) {
            if (CUtils.fileExists(real) && CUtils.copyFile(_url(real), _url(`${dir}/${a}`), true))
                guardados.push(a);
            else
                CUtils.deleteFile(_url(`${dir}/${a}`));
        }
        const pal = Colours.current;
        const meta = {
            nome,
            criado: Date.now(),
            arquivos: guardados,
            wallpaper: Wallpapers.actualCurrent,
            esquema: {
                name: Colours.scheme,
                flavour: Colours.flavour,
                mode: Colours.currentLight ? "light" : "dark",
                variant: Colours.variant
            },
            cores: [pal.m3primary, pal.m3secondary, pal.m3tertiary, pal.m3surface, pal.m3primaryContainer].map(c => String(c))
        };
        CUtils.writeFile(`${dir}/preset.json`, JSON.stringify(meta, null, 2) + "\n");
    }

    // O plugin grava o shell.json um pouco depois da última mudança: toda operação que copia
    // arquivos pede a gravação do que está na memória e espera chegar no disco antes de copiar.
    property var _fila: []
    readonly property bool ocupado: _fila.length > 0

    function _agendar(fn: var): void {
        GlobalConfig.save();
        TokenConfig.save();
        _fila = [..._fila, fn];
        espera.restart();
    }

    Timer {
        id: espera

        interval: 700
        onTriggered: {
            const fila = root._fila;
            for (const fn of fila)
                fn();
            root._fila = [];
            root.recarregar();
        }
    }

    // Guarda o visual atual como preset novo; regiao = "x,y wxh" (coordenadas globais) da
    // área de trabalho na tela, para a prévia. Devolve o id.
    function salvar(nome: string, regiao: string): string {
        nome = nome.trim() || "Preset";
        const id = _novoId(nome);
        _agendar(() => {
            root._copiarPara(id, nome);
            root._gravarIndice([...root.lista.map(p => p.id).filter(i => i !== id && i !== root.idAnterior), id, ...(root.temAnterior ? [root.idAnterior] : [])]);
            root._marcarAtual(id);
            root._previa(id, regiao);
        });
        return id;
    }

    // regrava um preset que já existe com o visual atual
    function atualizar(id: string, regiao: string): void {
        const p = lista.find(p => p.id === id);
        if (!p)
            return;
        _agendar(() => {
            root._copiarPara(id, p.nome);
            root._marcarAtual(id);
            root._previa(id, regiao);
        });
    }

    function _previa(id: string, regiao: string): void {
        if (!regiao)
            return;
        // id vem de _novoId (só [a-z0-9-]) e regiao é montada pelo editor: argv, sem shell
        procPrevia.command = ["grim", "-g", regiao, "-s", "0.5", "-t", "jpeg", "-q", "85", `${pasta}/${id}/previa.jpg`];
        procPrevia.running = true;
    }

    Process {
        id: procPrevia

        onExited: {
            root.revisao++;
            root.recarregar();
        }
    }

    function renomear(id: string, nome: string): void {
        const p = lista.find(p => p.id === id);
        nome = nome.trim();
        if (!p || !nome)
            return;
        const meta = Object.assign({}, p, {
            nome
        });
        delete meta.id;
        delete meta.previa;
        CUtils.writeFile(`${pasta}/${id}/preset.json`, JSON.stringify(meta, null, 2) + "\n");
        recarregar();
    }

    function apagar(id: string): void {
        if (!lista.some(p => p.id === id))
            return;
        _gravarIndice(lista.map(p => p.id).filter(i => i !== id));
        // o id vem da nossa lista (só [a-z0-9-_]); vai como argumento, nunca dentro de um sh -c
        Quickshell.execDetached(["rm", "-r", "--", `${pasta}/${id}`]);
        if (atual === id)
            _marcarAtual("");
        recarregar();
    }

    // aplica o preset; comVisual = troca também o wallpaper e o esquema de cores
    function aplicar(id: string, comVisual: bool): void {
        if (!lista.some(p => p.id === id))
            return;
        _agendar(() => root._aplicarAgora(id, comVisual));
    }

    function _aplicarAgora(id: string, comVisual: bool): void {
        const p = lista.find(p => p.id === id);
        if (!p)
            return;
        if (id !== idAnterior) {
            // desfazer: o que estava antes fica em "_anterior"
            _copiarPara(idAnterior, "Antes do último preset");
            if (!temAnterior)
                _gravarIndice([...lista.map(p => p.id), idAnterior]);
        }
        const dir = `${pasta}/${id}`;
        for (const [a, real] of Object.entries(arquivos)) {
            if ((p.arquivos ?? []).includes(a))
                CUtils.copyFile(_url(`${dir}/${a}`), _url(real), true);
            // o que o preset não tinha fica como está
        }
        if (comVisual)
            _aplicarVisual(p);
        _marcarAtual(id === idAnterior ? "" : id);
    }

    function desfazer(): void {
        aplicar(idAnterior, true);
    }

    // wallpaper primeiro e o esquema depois (o esquema "dynamic" sai do wallpaper)
    function _aplicarVisual(p: var): void {
        const e = p.esquema ?? {};
        const cores = ["eclipse", "scheme", "set"];
        if (e.name)
            cores.push("-n", e.name);
        if (e.flavour)
            cores.push("-f", e.flavour);
        if (e.mode)
            cores.push("-m", e.mode);
        if (e.variant)
            cores.push("-v", e.variant);
        procCores.command = cores;
        if (p.wallpaper && p.wallpaper !== Wallpapers.actualCurrent && CUtils.fileExists(p.wallpaper)) {
            procWall.command = ["eclipse", "wallpaper", "-f", p.wallpaper, "-N"];
            procWall.running = true;
        } else if (cores.length > 3) {
            procCores.running = true;
        }
    }

    Process {
        id: procWall

        onExited: {
            if (procCores.command.length > 3)
                procCores.running = true;
        }
    }

    Process {
        id: procCores
    }

    Component.onCompleted: recarregar()
}
