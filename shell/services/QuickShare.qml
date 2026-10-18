pragma Singleton
import QtQuick
import Caelestia
import Caelestia.Config
import Caelestia.Services
import qs.i18n

QtObject {
    id: root

    property bool isEnabled: QuickShareService.isEnabled
    property bool isVisible: QuickShareService.isVisible
    property var nearbyDevices: QuickShareService.nearbyDevices
    property var transferHistory: QuickShareService.transferHistory

    property var currentNotification: null
    property string currentDeviceName: ""
    property string currentFileName: ""
    property string currentPinCode: ""

    function setEnabled(enabled: bool) {
        QuickShareService.isEnabled = enabled
    }

    function setVisible(visible: bool) {
        QuickShareService.isVisible = visible
    }

    function sendFile(deviceId: string, filePath: string) {
        QuickShareService.sendFile(deviceId, filePath)
    }

    function acceptIncomingTransfer() {
        QuickShareService.acceptIncomingTransfer()
    }

    function rejectIncomingTransfer() {
        QuickShareService.rejectIncomingTransfer()
    }

    function clearHistory() {
        QuickShareService.clearHistory()
    }

    function removeHistoryEntry(index: int) {
        QuickShareService.removeHistoryEntry(index)
    }

    function startBleWakeupBroadcast() {
        QuickShareService.startBleWakeupBroadcast()
    }

    function stopBleWakeupBroadcast() {
        QuickShareService.stopBleWakeupBroadcast()
    }

    // Connect to C++ signals
    Component.onCompleted: {
        QuickShareService.incomingTransferRequested.connect(function(deviceName, fileName, fileSize) {
            console.log("Quick Share: Incoming transfer from " + deviceName + " - " + fileName)
            root.currentDeviceName = deviceName
            root.currentFileName = fileName
            let body = Tr.tr("%1 quer compartilhar %2").arg(deviceName).arg(fileName)
            if (root.currentPinCode)
                body += Tr.tr("\nPIN: %1").arg(root.currentPinCode)
            root.currentNotification = Notifs.addCustomNotification(
                Tr.tr("Arquivo recebido"),
                body,
                "",
                [
                    { text: Tr.tr("Recusar"), invoke: function() { QuickShareService.rejectIncomingTransfer(); } },
                    { text: Tr.tr("Aceitar"), invoke: function() { QuickShareService.acceptIncomingTransfer(); } }
                ],
                true
            );
        })
        QuickShareService.incomingTransferPinReady.connect(function(pinCode) {
            root.currentPinCode = pinCode
            if (root.currentNotification) {
                root.currentNotification.body = Tr.tr("%1 quer compartilhar %2\nPIN: %3").arg(root.currentDeviceName).arg(root.currentFileName).arg(pinCode)
            }
        })
        QuickShareService.errorOccurred.connect(function(message) {
            Toaster.toast(Tr.tr("Erro no Quick Share"), message, "error");
        })
        QuickShareService.transferFinished.connect(function(deviceId, success) {
            if (root.currentNotification) {
                root.currentNotification.close();
                root.currentNotification = null;
            }
            root.currentDeviceName = ""
            root.currentFileName = ""
            root.currentPinCode = ""
        })

        if (GlobalConfig.services.quickShareAutoStart) {
            root.setEnabled(true);
            root.setVisible(true);
        }
    }
}
