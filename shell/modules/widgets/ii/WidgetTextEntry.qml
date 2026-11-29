import QtQuick
import Quickshell
import qs.modules.widgets.ii

Item {
    id: root

    required property Item field
    visible: false

    property string _uid: ""
    readonly property string screenName: (QsWindow.window as QsWindow)?.screen?.name ?? ""
    readonly property string owner: root.screenName + "|" + root._uid
    readonly property bool holding: root._uid !== "" && GlobalStates.widgetTypingOwner === root.owner
    property bool _hadFocus: false

    function begin() {
        if (!root.field)
            return;
        root._hadFocus = false;
        GlobalStates.widgetTypingOwner = root.owner;
        root.field.forceActiveFocus();
        graceTimer.restart();
    }

    function end() {
        graceTimer.stop();
        root._hadFocus = false;
        if (root.holding)
            GlobalStates.widgetTypingOwner = "";
        if (root.field)
            root.field.focus = false;
    }

    Component.onCompleted: root._uid = Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
    Component.onDestruction: {
        if (root.holding)
            GlobalStates.widgetTypingOwner = "";
    }

    Connections {
        target: root.field
        function onActiveFocusChanged() {
            if (root.field.activeFocus) {
                root._hadFocus = true;
                graceTimer.stop();
            } else if (root._hadFocus && root.holding) {
                root.end();
            }
        }
    }

    Timer {
        id: graceTimer
        interval: 1500
        onTriggered: {
            if (!root._hadFocus && root.holding)
                root.end();
        }
    }
}
