import QtQuick

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// O menu de contexto de texto do ii não vem para o Eclipse: a seleção e o Ctrl+C/V continuam.
Item {
    property var target
    property var targetField

    function popup(x: real, y: real): void {}
    function open(x: real, y: real): void {}
    property var textItem
    property bool enabled: false
    visible: false
}
