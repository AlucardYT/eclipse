import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

// Notificações da tela de bloqueio como widget (segue "esconder notificações" do bloqueio).
Cartao {
    id: root

    implicitWidth: 380
    implicitHeight: 320
    radius: Tokens.rounding.extraLarge

    L.NotifDock {
        lock: null
    }
}
