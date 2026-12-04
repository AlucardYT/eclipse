import Quickshell
import qs.services

LazyLoader {
    required property string feature
    property bool when: true

    active: Features.on(feature) && when
}
