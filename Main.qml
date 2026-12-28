import QtQuick 2.4
import Ubuntu.Components 1.3
import Ubuntu.Components.Popups 1.3

MainView {
    id: root
    applicationName: "com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter"
    automaticOrientation: true
    width: units.gu(45)
    height: units.gu(75)

    Component.onCompleted: bridge.checkBridge()

    Connections {
        target: bridge
        onActionFinished: {
            if (action === "ping") {
                if (ok)
                    bridge.fingerprintStatus()
            } else if (action.indexOf("fpc_") === 0) {
                fingerprintResult.text = ok ? message : i18n.tr("Fingerprint request failed: %1").arg(message)
                fingerprintResult.color = ok ? UbuntuColors.green : UbuntuColors.red
                fingerprintResult.visible = true
            } else if (action.indexOf("reboot") === 0 || action === "power_off") {
                powerResult.text = ok ? message : i18n.tr("Power request failed: %1").arg(message)
                powerResult.color = ok ? UbuntuColors.green : UbuntuColors.red
                powerResult.visible = true
            }
        }
    }

    Component {
        id: rebootDialog

        Dialog {
            id: rebootDialogItem
            title: i18n.tr("Reboot")
            text: i18n.tr("Choose how to restart the phone.")

            Button {
                text: i18n.tr("Standard reboot")
                onClicked: {
                    bridge.rebootStandard()
                    PopupUtils.close(rebootDialogItem)
                }
            }

            Button {
                text: i18n.tr("Force reboot (kernel panic)")
                color: UbuntuColors.red
                onClicked: {
                    bridge.rebootPanic()
                    PopupUtils.close(rebootDialogItem)
                }
            }

            Label {
                width: parent.width
                wrapMode: Text.WordWrap
                fontSize: "small"
                text: i18n.tr("This deliberately crashes the kernel. Unsaved data may be lost. Use only if standard reboot fails.")
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(rebootDialogItem)
            }
        }
    }

    Component {
        id: powerOffDialog

        Dialog {
            id: powerOffDialogItem
            title: i18n.tr("Power off")
            text: i18n.tr("Shut down the phone now? Unsaved work may be lost.")

            Button {
                text: i18n.tr("Power off")
                color: UbuntuColors.red
                onClicked: {
                    bridge.powerOff()
                    PopupUtils.close(powerOffDialogItem)
                }
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(powerOffDialogItem)
            }
        }
    }

    Page {
        title: i18n.tr("Rosemary UT Center")

        Flickable {
            anchors.fill: parent
            contentHeight: contentColumn.height + units.gu(4)
            clip: true

            Column {
                id: contentColumn
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: units.gu(2)
                }
                spacing: units.gu(2)

                Label {
                    text: i18n.tr("Redmi Note 10S · rosemary")
                    fontSize: "large"
                    color: UbuntuColors.orange
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("A device-specific control panel for Ubuntu Touch.")
                }

                Rectangle {
                    width: parent.width
                    height: units.gu(1)
                    color: UbuntuColors.orange
                }

                Label {
                    text: i18n.tr("Fingerprint filter")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Controls the existing fpc-filter Upstart job.")
                }

                Row {
                    width: parent.width
                    spacing: units.gu(1)

                    Button {
                        text: i18n.tr("Check status")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.fingerprintStatus()
                    }

                    Button {
                        text: i18n.tr("Start")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.fingerprintStart()
                    }

                    Button {
                        text: i18n.tr("Stop")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.fingerprintStop()
                    }
                }

                Label {
                    id: fingerprintResult
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: false
                }

                Label {
                    text: i18n.tr("Power")
                    fontSize: "large"
                }

                Button {
                    text: i18n.tr("Reboot…")
                    enabled: bridge.bridgeAvailable
                    onClicked: PopupUtils.open(rebootDialog)
                    width: parent.width
                }

                Button {
                    text: i18n.tr("Power off…")
                    enabled: bridge.bridgeAvailable
                    onClicked: PopupUtils.open(powerOffDialog)
                    width: parent.width
                }

                Label {
                    id: powerResult
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: false
                }

                Label {
                    text: i18n.tr("Hardware diagnostics")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Bluetooth and camera diagnostics will use Ubuntu Touch-side service status and logs.")
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: bridge.bridgeStatus
                    color: bridge.bridgeAvailable ? UbuntuColors.green : UbuntuColors.orange
                }

                Button {
                    text: i18n.tr("Recheck bridge")
                    width: parent.width
                    onClicked: bridge.checkBridge()
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    fontSize: "small"
                    text: i18n.tr("Version 0.3 · Fingerprint controls and power-off use the restricted system bridge.")
                }
            }
        }
    }
}
