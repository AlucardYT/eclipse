import QtQuick

import "../../ii/UtilityFiles.js" as UtilityFiles
import qs.modules.widgets.ii
DropArea {
    id: root

    property string instanceId: ""
    property string entryName: ""
    property bool autoPersist: true

    property string shapeMode: "rectangle"
    property real radius: Appearance.rounding.windowRounding
    property var materialShape: MaterialShape.Shape.Cookie12Sided

    signal imageDropped(string path)

    readonly property bool dragOver: root.containsDrag

    keys: ["text/uri-list"]

    function imagePaths(urls) {
        return UtilityFiles.dedupe(Array.from(urls ?? [])).filter(p => p.startsWith("/") && UtilityFiles.isImage(p));
    }

    function applyPath(path: string): void {
        if (path.length === 0)
            return;
        root.imageDropped(path);
        if (!root.autoPersist)
            return;
        if (root.instanceId !== "") {
            Config.updateWidgetImagePath(root.instanceId, path);
            return;
        }
        const entry = Config.options.background.widgets[root.entryName];
        if (entry)
            entry.imagePath = path;
    }

    onEntered: drag => {
        const urls = Array.from(drag.urls ?? []);
        if (urls.length > 0 && root.imagePaths(urls).length === 0)
            drag.accepted = false;
    }

    onDropped: drop => {
        const paths = root.imagePaths(drop.urls);
        if (paths.length === 0) {
            drop.accepted = false;
            return;
        }
        drop.accept(Qt.CopyAction);
        root.applyPath(paths[0]);
    }

    z: 10

    Item {
        id: overlay
        anchors.fill: parent
        opacity: root.dragOver ? 1 : 0
        scale: root.dragOver ? 1 : 0.94
        visible: opacity > 0.01
        enabled: false

        Behavior on opacity {
            NumberAnimation {
                duration: Appearance.reducedMotion ? 0 : 180
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Appearance.reducedMotion ? 0 : 320
                easing.type: Easing.OutBack
                easing.overshoot: 1.2
            }
        }

        readonly property color fillColor: ColorUtils.transparentize(Appearance.colors.colPrimaryContainer, 0.12)
        readonly property color ringColor: Appearance.colors.colPrimary

        Rectangle {
            anchors.fill: parent
            visible: root.shapeMode !== "materialShape"
            radius: root.shapeMode === "circle" ? Math.min(width, height) / 2 : root.radius
            color: overlay.fillColor
            border.width: 2
            border.color: overlay.ringColor
        }

        MaterialShape {
            anchors.fill: parent
            visible: root.shapeMode === "materialShape"
            shape: root.materialShape
            color: overlay.fillColor
        }

        Rectangle {
            id: badge
            anchors.centerIn: parent
            width: Math.min(64, Math.max(32, Math.min(parent.width, parent.height) * 0.4))
            height: width
            radius: width / 2
            color: Appearance.colors.colPrimary

            MaterialSymbol {
                anchors.centerIn: parent
                text: "add_photo_alternate"
                iconSize: Math.round(badge.width * 0.58)
                color: Appearance.colors.colOnPrimary
            }
        }
    }
}
