import QtQuick 2.4
import Ubuntu.Components 1.3
import Ubuntu.Components.Popups 1.3
import Qt.labs.settings 1.0
import QtMultimedia 5.4

MainView {
    id: root
    applicationName: "com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter"
    automaticOrientation: true
    width: units.gu(45)
    height: units.gu(75)

    property var controllerActions: [
        { "id": "move_up", "label": i18n.tr("Move up") },
        { "id": "move_down", "label": i18n.tr("Move down") },
        { "id": "move_left", "label": i18n.tr("Move left") },
        { "id": "move_right", "label": i18n.tr("Move right") },
        { "id": "jump", "label": i18n.tr("Jump") },
        { "id": "interact", "label": i18n.tr("Interact") },
        { "id": "attack", "label": i18n.tr("Attack") },
        { "id": "inventory", "label": i18n.tr("Inventory") },
        { "id": "pause", "label": i18n.tr("Pause") },
        { "id": "use_item", "label": i18n.tr("Use item") }
    ]
    property var controllerProfiles: ({})
    property string activeProfileKey: ""

    Settings {
        id: controllerSettings
        property string profilesJson: "{}"
        property string lastProfileKey: ""
    }

    Camera {
        id: photoCamera
        captureMode: Camera.CaptureStillImage
        position: Camera.BackFace

        imageCapture {
            onImageCaptured: {
                lastPhotoPreview.source = preview
            }
            onImageSaved: {
                cameraResult.text = i18n.tr("Photo saved: %1").arg(path)
                cameraResult.color = UbuntuColors.green
                cameraResult.visible = true
            }
            onCaptureFailed: {
                cameraResult.text = i18n.tr("Photo capture failed: %1").arg(message)
                cameraResult.color = UbuntuColors.red
                cameraResult.visible = true
            }
        }

        onError: {
            cameraResult.text = i18n.tr("Camera error: %1").arg(errorString)
            cameraResult.color = UbuntuColors.red
            cameraResult.visible = true
        }

        Component.onCompleted: stop()
    }

    function bindingSummary(actionId) {
        var profile = controllerProfiles[activeProfileKey]
        var binding = profile ? profile[actionId] : null
        if (!binding)
            return i18n.tr("Not assigned")
        return binding.display || (binding.control + " " + binding.direction)
    }

    Component.onCompleted: {
        try {
            controllerProfiles = JSON.parse(controllerSettings.profilesJson)
            activeProfileKey = controllerSettings.lastProfileKey
        } catch (error) {
            controllerProfiles = ({})
            activeProfileKey = ""
        }
        bridge.checkBridge()
    }

    Connections {
        target: bridge
        onActionFinished: {
            if (action === "ping") {
                if (ok) {
                    bridge.fingerprintStatus()
                    bridge.vibratorStatus()
                }
            } else if (action.indexOf("fpc_") === 0) {
                fingerprintResult.text = ok ? message : i18n.tr("Fingerprint request failed: %1").arg(message)
                fingerprintResult.color = ok ? UbuntuColors.green : UbuntuColors.red
                fingerprintResult.visible = true
            } else if (action.indexOf("vibrator_") === 0 || action === "vibrate_test") {
                vibrationResult.text = ok ? message : i18n.tr("Vibration request failed: %1").arg(message)
                vibrationResult.color = ok ? UbuntuColors.green : UbuntuColors.red
                vibrationResult.visible = true
            } else if (action.indexOf("flashlight_") === 0) {
                flashlightResult.text = ok ? message : i18n.tr("Flashlight request failed: %1").arg(message)
                flashlightResult.color = ok ? UbuntuColors.green : UbuntuColors.red
                flashlightResult.visible = true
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

    Connections {
        target: controllerLearner
        onLearningFinished: {
            if (ok) {
                var captured = JSON.parse(resultJson)
                var profileKey = captured.vendor + ":" + captured.product + ":" + captured.device
                var profiles = ({})
                for (var key in root.controllerProfiles)
                    profiles[key] = root.controllerProfiles[key]
                var profile = ({})
                if (profiles[profileKey]) {
                    for (var action in profiles[profileKey])
                        profile[action] = profiles[profileKey][action]
                }
                profile[actionId] = captured
                profiles[profileKey] = profile
                root.controllerProfiles = profiles
                root.activeProfileKey = profileKey
                controllerSettings.profilesJson = JSON.stringify(profiles)
                controllerSettings.lastProfileKey = profileKey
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
                    text: i18n.tr("Flashlight")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Manual brightness control for the MT6360 torch. This kernel driver wraps values above 9, so the safe range is 0–9.")
                }

                Slider {
                    id: flashlightSlider
                    width: parent.width
                    minimumValue: 0
                    maximumValue: 9
                    value: 1
                    onPressedChanged: {
                        if (!pressed && bridge.bridgeAvailable)
                            bridge.flashlightSet(Math.round(value))
                    }
                }

                Label {
                    text: i18n.tr("Slider level: %1").arg(Math.round(flashlightSlider.value))
                }

                Row {
                    width: parent.width
                    spacing: units.gu(1)

                    Button {
                        text: i18n.tr("Apply slider")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.flashlightSet(Math.round(flashlightSlider.value))
                    }

                    Button {
                        text: i18n.tr("Refresh")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.flashlightStatus()
                    }
                }

                Row {
                    width: parent.width
                    spacing: units.gu(1)

                    TextField {
                        id: flashlightManualLevel
                        width: parent.width - flashlightManualSet.width - units.gu(1)
                        placeholderText: i18n.tr("Brightness 0–9")
                        text: "1"
                        inputMethodHints: Qt.ImhDigitsOnly
                    }

                    Button {
                        id: flashlightManualSet
                        text: i18n.tr("Set")
                        enabled: bridge.bridgeAvailable
                        onClicked: {
                            var level = parseInt(flashlightManualLevel.text)
                            if (!isNaN(level) && level >= 0 && level <= 9)
                                bridge.flashlightSet(level)
                            else {
                                flashlightResult.text = i18n.tr("Enter a whole number from 0 to 9.")
                                flashlightResult.color = UbuntuColors.red
                                flashlightResult.visible = true
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: units.gu(1)

                    Button {
                        text: i18n.tr("On")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.flashlightOn()
                    }

                    Button {
                        text: i18n.tr("Off")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.flashlightOff()
                    }
                }

                Label {
                    id: flashlightResult
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: false
                }

                Label {
                    text: i18n.tr("Vibration")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Check the kernel vibrator interface, then send a short test pulse.")
                }

                Row {
                    width: parent.width
                    spacing: units.gu(1)

                    Button {
                        text: i18n.tr("Check")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.vibratorStatus()
                    }

                    Button {
                        text: i18n.tr("Test vibration")
                        enabled: bridge.bridgeAvailable
                        onClicked: bridge.vibrateTest()
                    }
                }

                Label {
                    id: vibrationResult
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: false
                }

                Label {
                    text: i18n.tr("Camera")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Live view and still photo capture. Photos are saved to the system Pictures folder.")
                }

                Rectangle {
                    width: parent.width
                    height: units.gu(28)
                    color: UbuntuColors.jet

                    VideoOutput {
                        anchors.fill: parent
                        source: photoCamera
                        fillMode: VideoOutput.PreserveAspectFit
                    }
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: photoCamera.errorString.length > 0
                          ? photoCamera.errorString
                          : (photoCamera.cameraStatus === Camera.ActiveStatus
                             ? i18n.tr("Camera is active")
                             : i18n.tr("Camera is stopped"))
                    color: photoCamera.cameraStatus === Camera.ActiveStatus
                           ? UbuntuColors.green : UbuntuColors.orange
                }

                Row {
                    width: parent.width
                    spacing: units.gu(1)

                    Button {
                        text: i18n.tr("Start camera")
                        enabled: photoCamera.cameraState !== Camera.ActiveState
                        onClicked: photoCamera.start()
                    }

                    Button {
                        text: i18n.tr("Stop")
                        enabled: photoCamera.cameraState === Camera.ActiveState
                        onClicked: photoCamera.stop()
                    }
                }

                Button {
                    text: i18n.tr("Take picture")
                    width: parent.width
                    enabled: photoCamera.cameraStatus === Camera.ActiveStatus
                             && photoCamera.imageCapture.ready
                    onClicked: {
                        cameraResult.text = i18n.tr("Capturing…")
                        cameraResult.color = UbuntuColors.orange
                        cameraResult.visible = true
                        photoCamera.imageCapture.captureToLocation(photoSaveDirectory + "/photo-" + Date.now() + ".jpg")
                    }
                }

                Image {
                    id: lastPhotoPreview
                    width: parent.width
                    height: units.gu(18)
                    fillMode: Image.PreserveAspectFit
                    visible: status === Image.Ready
                }

                Label {
                    id: cameraResult
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: false
                }

                Label {
                    text: i18n.tr("Controller mapping")
                    fontSize: "large"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Center the sticks and release the triggers. Select an action, press Learn, then press the controller button or move the stick direction you want to assign.")
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    color: UbuntuColors.orange
                    text: root.activeProfileKey.length > 0
                          ? i18n.tr("Profile: %1").arg(root.activeProfileKey)
                          : i18n.tr("No controller profile selected yet.")
                }

                Repeater {
                    model: root.controllerActions

                    delegate: Column {
                        width: contentColumn.width
                        spacing: units.gu(0.5)

                        Row {
                            width: parent.width
                            spacing: units.gu(1)

                            Label {
                                width: parent.width - learnButton.width - units.gu(1)
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                            }

                            Button {
                                id: learnButton
                                text: i18n.tr("Learn")
                                enabled: !controllerLearner.learning
                                onClicked: controllerLearner.learn(modelData.id)
                            }
                        }

                        Label {
                            width: parent.width
                            wrapMode: Text.WordWrap
                            fontSize: "small"
                            color: UbuntuColors.silk
                            text: root.bindingSummary(modelData.id)
                        }
                    }
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: controllerLearner.status
                    color: controllerLearner.learning ? UbuntuColors.orange : UbuntuColors.green
                }

                Button {
                    text: i18n.tr("Cancel learning")
                    visible: controllerLearner.learning
                    color: UbuntuColors.red
                    width: parent.width
                    onClicked: controllerLearner.cancel()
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
                    text: i18n.tr("Version 0.4 · Vibration test and controller learning runs as the app user; power and fingerprint controls use the restricted system bridge.")
                }
            }
        }
    }
}
