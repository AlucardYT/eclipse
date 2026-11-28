pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Opções da tela de bloqueio que não existem no LockConfig: layout (clássico ou livre, com os
// elementos soltos como widgets) e o fundo (desfoque, zoom, saturação, brilho e o wallpaper
// recortado numa forma). Ficam em ~/.config/eclipse/bloqueio.json; o editor (seção Bloqueio) muda.
Singleton {
    id: root

    property alias layout: adapter.layout
    property alias desfoque: adapter.desfoque
    property alias zoom: adapter.zoom
    property alias saturacao: adapter.saturacao
    property alias brilho: adapter.brilho
    // -1 = sem forma; senão um MaterialShape
    property alias forma: adapter.forma
    property alias formaTamanho: adapter.formaTamanho
    // "desfocado" | "cor": o que fica em volta da forma
    property alias formaFundo: adapter.formaFundo
    // os elementos do cartão já foram postos como widgets na primeira vez do modo livre
    property alias elementosPostos: adapter.elementosPostos

    readonly property bool livre: layout === "livre"

    function definir(campos: var): void {
        for (const k of Object.keys(campos))
            adapter[k] = campos[k];
    }

    function padrao(): void {
        definir({
            desfoque: 1,
            zoom: 1,
            saturacao: 0,
            brilho: 0,
            forma: -1,
            formaTamanho: 0.6,
            formaFundo: "desfocado"
        });
    }

    FileView {
        id: arquivo

        path: `${Quickshell.env("HOME")}/.config/eclipse/bloqueio.json`
        watchChanges: true
        onFileChanged: if (!gravar.running && Date.now() - root._gravadoEm > 800)
            reload()
        // sliders mudam muitas vezes seguidas: grava uma vez só depois
        onAdapterUpdated: gravar.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property string layout: "classico"
            property real desfoque: 1
            property real zoom: 1
            property real saturacao: 0
            property real brilho: 0
            property int forma: -1
            property real formaTamanho: 0.6
            property string formaFundo: "desfocado"
            property bool elementosPostos: false
        }
    }

    property real _gravadoEm: 0

    Timer {
        id: gravar

        interval: 300
        onTriggered: {
            root._gravadoEm = Date.now();
            arquivo.writeAdapter();
        }
    }
}
