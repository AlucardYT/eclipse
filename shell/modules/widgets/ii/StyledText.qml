
import QtQuick
import qs.modules.widgets.ii

Text {
    id: root
    property bool animateChange: false
    property real animationDistanceX: 0
    property real animationDistanceY: 6

    renderType: Text.QtRendering
    verticalAlignment: Text.AlignVCenter
    property bool shouldUseNumberFont: /^[0-9\s.,]+$/.test(root.text.trim())
    property var defaultFont: shouldUseNumberFont ? Appearance.font.family.numbers : Appearance.font.family.main
    
    font {
        hintingPreference: Font.PreferDefaultHinting
        family: defaultFont + (shouldUseNumberFont ? "," + Appearance.font.family.main : "")
        pixelSize: Appearance?.font.pixelSize.small ?? 15
        variableAxes: shouldUseNumberFont ? ({}) : Appearance.font.variableAxes.main
    }
    color: Appearance?.m3colors.m3onBackground ?? "black"
    linkColor: Appearance?.m3colors.m3primary

    transform: Translate {
        id: textTranslate
    }

    component Anim: NumberAnimation {
        duration: 300 / 2
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance?.animation.elementMoveFast.bezierCurve ?? Easing.Linear
    }

    property Animation textChangeAnimation: null
    function ensureTextChangeAnimation() {
        if (root.animateChange && !root.textChangeAnimation)
            root.textChangeAnimation = textChangeAnimationComponent.createObject(root);
    }
    onAnimateChangeChanged: root.ensureTextChangeAnimation()
    Component.onCompleted: root.ensureTextChangeAnimation()

    Behavior on text {
        id: textAnimationBehavior
        enabled: root.animateChange && root.textChangeAnimation !== null
        animation: root.textChangeAnimation
    }

    Component {
        id: textChangeAnimationComponent

        SequentialAnimation {
            alwaysRunToEnd: true
            ParallelAnimation {
                Anim {
                    target: textTranslate
                    property: "x"
                    to: -root.animationDistanceX
                    easing.type: Easing.InSine
                }
                Anim {
                    target: textTranslate
                    property: "y"
                    to: -root.animationDistanceY
                    easing.type: Easing.InSine
                }
                Anim {
                    target: root
                    property: "opacity"
                    to: 0
                    easing.type: Easing.InSine
                }
            }
            PropertyAction {}
            PropertyAction {
                target: textTranslate
                property: "x"
                value: root.animationDistanceX
            }
            PropertyAction {
                target: textTranslate
                property: "y"
                value: root.animationDistanceY
            }
            ParallelAnimation {
                Anim {
                    target: textTranslate
                    property: "x"
                    to: 0
                    easing.type: Easing.OutSine
                }
                Anim {
                    target: textTranslate
                    property: "y"
                    to: 0
                    easing.type: Easing.OutSine
                }
                Anim {
                    target: root
                    property: "opacity"
                    to: 1
                    easing.type: Easing.OutSine
                }
            }
        }
    }
}
