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
            if (action.indexOf("reboot") === 0) {
                rebootResult.text = ok ? i18n.tr("Reboot requested: %1").arg(message)
                                       : i18n.tr("Reboot failed: %1").arg(message)
                rebootResult.color = ok ? UbuntuColors.green : UbuntuColors.red
                rebootResult.visible = true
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
                text: i18n.tr("Standard reboot (sudo reboot)")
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
                text: i18n.tr("Force reboot crashes the kernel on purpose. Use it only if the standard reboot does nothing. Unsaved data may be lost.")
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(rebootDialogItem)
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
                    text: i18n.tr("The existing fpc-filter.py Upstart job is detected only after the system bridge is installed. Controls are not connected yet.")
                }

                Button {
                    text: i18n.tr("Fingerprint controls unavailable")
                    enabled: false
                    width: parent.width
                }

                Label {
                    text: i18n.tr("Power")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Reboot and power-off require a restricted privileged system service. This app will not run arbitrary root commands.")
                }

                Button {
                    text: i18n.tr("Reboot…")
                    enabled: bridge.bridgeAvailable
                    onClicked: PopupUtils.open(rebootDialog)
                    width: parent.width
                }

                Button {
                    text: i18n.tr("Power off unavailable")
                    enabled: false
                    width: parent.width
                }

                Label {
                    id: rebootResult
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
                    text: i18n.tr("Version 0.2 · Reboot is the only system action so far. The rest is UI scaffold.")
                }
            }
        }
    }
}
