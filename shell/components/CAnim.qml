import QtQuick
import Eclipse.Config
import qs.services

ColorAnimation {
    duration: Math.round(Tokens.anim.durations.expressiveSlowEffects * Sunrice.motion.effectsScale)
    easing: Tokens.anim.expressiveSlowEffects
}
