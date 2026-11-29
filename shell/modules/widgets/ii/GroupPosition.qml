import QtQuick
import "GroupLayout.js" as GroupLayout
import qs.modules.widgets.ii

QtObject {
    id: position

    property Item item: null
    property bool enabled: true

    property int index: 0
    property int count: 1
    property Item previous: null
    property Item next: null
    property bool settled: false

    readonly property bool isFirst: position.index === 0
    readonly property bool isLast: position.index === position.count - 1
    readonly property bool previousPressed: position.pressed(position.previous)
    readonly property bool nextPressed: position.pressed(position.next)

    function pressed(row) {
        if (!row)
            return false;
        return row.isPressed === true || row.down === true;
    }

    function request() {
        if (position.enabled && position.item)
            GroupLayout.schedule(position.item.parent);
    }

    onEnabledChanged: position.request()

    Component.onCompleted: {
        if (position.enabled && position.item)
            GroupLayout.refresh(position.item.parent);
    }

    property Connections _itemConnections: Connections {
        target: position.enabled ? position.item : null

        function onParentChanged() {
            position.request();
        }

        function onVisibleChanged() {
            position.request();
        }
    }

    property Connections _containerConnections: Connections {
        target: position.enabled && position.item ? position.item.parent : null

        function onChildrenChanged() {
            position.request();
        }
    }
}
