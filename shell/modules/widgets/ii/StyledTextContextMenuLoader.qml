import QtQuick

Item {
    property var target
    property var targetField

    function popup(x: real, y: real): void {}
    function open(x: real, y: real): void {}
    property var textItem
    property bool enabled: false
    visible: false
}
