import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "root:/"
import "root:/core/services"
import "root:/core/theme"
import "root:/views/topbar"
import "root:/views/background"
import "root:/views/command_palette"
import "root:/views/quick_settings"
import "root:/views/system_monitor"
import "root:/views/overlays/"
import "root:/utils/"

ShellRoot {
    id: root
    property int windowGaps: 6
    property int windowRouding: 12

    property real shellOpacity: 0.9

    // property var _test: QtObject {
    //     id: test
    //     property var p: null
    //     Component.onCompleted: {
    //         test.p = Cache.cacheWallpaper(Pathlibs.userResolve("~/.wallpapers/elaina.jpg"))
    //     }
    //     property var _timer: Timer {
    //         interval: 1000
    //         repeat: true
    //         running: true
    //         onTriggered: {
    //             console.log(JSON.stringify(test.p, null, 4))
    //         }
    //     }
    // }
    FontLoader {}

    PushNotification {
        opacity: root.shellOpacity
        gaps: root.windowGaps
        corner: root.windowRouding

        anchors {
            right: true
            bottom: true
        }
    }

    TopBar {
        id: topbar
        opacity: root.shellOpacity
        cornerSize: root.windowRouding + root.windowGaps
        WlrLayershell.layer: (TopLvl.isFullScreen || PopupStates.needTopBar) ? WlrLayer.Overlay : WlrLayer.Bottom
        margins.top: (TopLvl.isFullScreen && !PopupStates.needTopBar) ? -h : 0
    }

    PanelWindow {
        id: popupPanel

        property int topbarMargins: topbar.exclusiveZone + topbar.margins.top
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
                topMargin: root.windowGaps + popupPanel.topbarMargins
                right: parent.right
                rightMargin: root.windowGaps - (100 * (1.0 - openProgress))
            }

            active: openProgress !== 0.0
            Component.onCompleted: setSource("./views/quick_settings/QuickSettings.qml", { radius: root.windowRouding })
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
            Component.onCompleted: setSource("./views/command_palette/CommandPalette.qml", {
                contentLoaderActive: Qt.binding(function() { return PopupStates.showCommandPalette }),
                radius: root.windowRouding,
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
                topMargin: root.windowGaps - (100 * (1.0 - openProgress)) + popupPanel.topbarMargins
                horizontalCenter: parent.horizontalCenter
            }

            Component.onCompleted: {
                systemMonitorLoader.setSource("./views/system_monitor/SystemMonitor.qml", {
                    opacity: root.shellOpacity,
                    radius: root.windowRouding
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
            radius: root.windowRouding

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

    Background {}
}
