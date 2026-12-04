import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io 
import "root:/core/services"
import "./quick_settings"
import "./command_palette"
import "./system_monitor"
import "./overlays"

PanelWindow {
    id: root

    property int windowGaps: 10
    property int windowRounding: 5
    property real shellOpacity: 1.0
    property int topbarMargins: 36

    Behavior on topbarMargins { NumberAnimation {
        duration: 400
        easing.type: Easing.OutExpo
    }}
    WlrLayershell.layer: WlrLayer.Overlay
    focusable: PopupStates.focusPopup
    visible: (
        quicksettingsLoader.openProgress  ||
        commandPaletteLoader.openProgress ||
        systemMonitorLoader.openProgress  ||
        osbLoader.openProgress
    )

    color.a: 0.0

    exclusionMode: ExclusionMode.Ignore

    mask: Region {
        x: 0
        y: root.topbarMargins
        width: root.width
        height: root.height - root.topbarMargins
    }

    anchors {
        top: true
        right: true
        left: true
        bottom: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: PopupStates.handleCloseAll()
    }
    Shortcut {
        sequence: "Escape"
        onActivated: PopupStates.handleCloseAll()
    }

    Loader {
        id: quicksettingsLoader
        property real openProgress: Number(PopupStates.showQuickSettings)
        Behavior on openProgress { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

        opacity: openProgress * root.shellOpacity
        anchors {
            top: parent.top
            topMargin: root.windowGaps + root.topbarMargins
            right: parent.right
            rightMargin: root.windowGaps - (100 * (1.0 - openProgress))
        }

        active: openProgress !== 0.0
        Component.onCompleted: setSource("./quick_settings/QuickSettings.qml", { radius: root.windowRounding })
    }

    Loader {
        id: commandPaletteLoader
        property real openProgress: Number(PopupStates.showCommandPalette)
        Behavior on openProgress { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

        opacity: root.shellOpacity
        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
            bottomMargin: -100 * (1.0 - openProgress)
        }

        active: openProgress !== 0.0
        Component.onCompleted: setSource("./command_palette/CommandPalette.qml", {
            contentLoaderActive: Qt.binding(function() { return PopupStates.showCommandPalette }),
            radius: root.windowRounding,
            handleClose: () => { PopupStates.showCommandPalette = false },
        })
    }

    Loader {
        id: systemMonitorLoader

        property real openProgress: Number(PopupStates.showSystemMonitor)
        Behavior on openProgress { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

        opacity: root.shellOpacity * openProgress
        active: openProgress

        anchors {
            top: parent.top
            topMargin: root.windowGaps - (100 * (1.0 - openProgress)) + root.topbarMargins
            horizontalCenter: parent.horizontalCenter
        }

        Component.onCompleted: {
            systemMonitorLoader.setSource("./system_monitor/SystemMonitor.qml", {
                opacity: root.shellOpacity,
                radius: root.windowRounding
            })
        }
    }

    OSB {
        id: osbLoader

        // property var isReady: false
        property var preload: [
            DeviceStates
        ]

        property real openProgress: Number(PopupStates.showOSB)
        Behavior on openProgress { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

        opacity: root.shellOpacity * openProgress
        radius: root.windowRounding

        function handleShow(callback) {
            // if (!osbLoader.isReady) return
            // if (PopupStates.showQuickSettings) return
            PopupStates.showOSB = true
            autoHide.restart()
            callback()
        }

        IpcHandler {
            target: "osb"

            function bindChangeSink() { osbLoader.handleShow(() => {
                osbLoader.loadSinkSlider()
            } ) }
            function bindChangeSource() { osbLoader.handleShow(() => {
                osbLoader.loadSourceSlider()
            } ) }
            function bindChangeBrightness() { osbLoader.handleShow(() => {
                osbLoader.loadBrightnessSlider()
            } ) }
            function bindToggleSink() { osbLoader.handleShow(() => {
                osbLoader.loadSinkSlider()
            } ) }
            function bindToggleSource() { osbLoader.handleShow(() => {
                osbLoader.loadSourceSlider()
            } ) }
        }

        anchors {
            bottomMargin: 64
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
        }

        Timer {
            id: autoHide
            interval: 500
            onTriggered: {
                PopupStates.showOSB = false
                osbLoader.dontLoad()
            }
        }

        // Timer { interval: 500; running: true; onTriggered: osbLoader.isReady = true }
    }
}
