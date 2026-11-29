import QtQuick
import qs.modules.widgets.ii

WheelHandler {
    id: root

    required property Flickable flickable
    readonly property bool fasterTouchpadScroll: Config.options?.interactions?.scrolling?.fasterTouchpadScroll ?? false
    readonly property bool uniformMouseWheel: Config.options?.interactions?.scrolling?.uniformMouseWheel ?? false
    property real touchpadScrollFactor: Config.options?.interactions?.scrolling?.touchpadScrollFactor ?? 450
    property real mouseScrollFactor: Config.options?.interactions?.scrolling?.mouseScrollFactor ?? 120
    property real mouseScrollDeltaThreshold: Config.options?.interactions?.scrolling?.mouseScrollDeltaThreshold ?? 120

    signal scrolled()

    property real scrollTargetY: 0

    readonly property real minY: flickable ? root.lowerBound(flickable) : 0
    readonly property real maxY: flickable ? root.upperBound(flickable) : 0

    enabled: (fasterTouchpadScroll || uniformMouseWheel) && flickable !== null && flickable.interactive && maxY - minY > 1
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    target: null

    function lowerBound(f) {
        return f.originY - f.topMargin;
    }

    function upperBound(f) {
        return Math.max(root.lowerBound(f), f.originY + f.contentHeight - f.height + f.bottomMargin);
    }

    function enclosingScroller(f) {
        for (let p = f.parent; p; p = p.parent) {
            if (p.contentY === undefined || p.flickableDirection === undefined)
                continue;
            if (p.interactive && p.flickableDirection !== Flickable.HorizontalFlick
                    && root.upperBound(p) - root.lowerBound(p) > 1)
                return p;
        }
        return null;
    }

    function wheelStep(event) {
        return ScrollWheel.step(event.angleDelta.y, event.pixelDelta.y, root, event.phase);
    }

    function stop() {
        scrollAnim.stop();
    }

    onWheel: event => {
        const step = root.wheelStep(event);
        event.accepted = true;

        for (let f = root.flickable; f; f = root.enclosingScroller(f)) {
            const animating = scrollAnim.running && scrollAnim.target === f;
            const base = animating ? root.scrollTargetY : f.contentY;
            const targetY = Math.max(root.lowerBound(f), Math.min(root.upperBound(f), base - step));
            if (Math.abs(targetY - base) < 0.5)
                continue;
            scrollAnim.stop();
            root.scrollTargetY = targetY;
            scrollAnim.target = f;
            scrollAnim.to = targetY;
            scrollAnim.start();
            root.scrolled();
            return;
        }
    }

    property NumberAnimation _scrollAnim: NumberAnimation {
        id: scrollAnim
        property: "contentY"
        duration: Appearance.animation.scroll.duration
        easing.type: Appearance.animation.scroll.type
        easing.bezierCurve: Appearance.animation.scroll.bezierCurve
    }

    property Connections _movement: Connections {
        target: scrollAnim.target
        ignoreUnknownSignals: true
        function onMovementStarted() {
            scrollAnim.stop();
        }
    }
}
