import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtMultimedia
import "root:/core/services"
import "root:/core/utils"

PanelWindow {
    id: root

    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    Repeater {
        id: wallpaperRenderer
        model: ListModel {}

        delegate: Item {
            id: layerItem

            required property int index
            required property string path
            required property string type

            width: root.width
            height: root.height

            property real openProgress: index === 0 ? 1.0 : 0.0
            readonly property bool done: openProgress >= 1.0

            property real cx: Math.random() * (width  - 600) + 300
            property real cy: Math.random() * (height - 600) + 300
            readonly property real maxRadius: Math.hypot(Math.max(cx, width - cx),
                                                         Math.max(cy, height - cy))
            readonly property real radius: maxRadius * openProgress

            readonly property bool isVideo: type !== ""
                ? type !== "image"
                : /\.(mp4|webm|mkv|mov|avi)$/i.test(path)

            NumberAnimation on openProgress {
                running: layerItem.index > 0
                to: 1.0
                duration: 3000
                easing.type: Easing.InOutQuad
                onFinished: {
                    if (layerItem.index > 0)
                        wallpaperRenderer.model.remove(0, layerItem.index)
                }
            }

            Loader {
                id: content
                anchors.fill: parent
                visible: layerItem.done
                layer.enabled: !layerItem.done
                sourceComponent: layerItem.isVideo ? videoComp : imageComp
            }

            Component {
                id: imageComp
                Image {
                    source: layerItem.path
                    sourceSize.width: root.width
                    sourceSize.height: root.height
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    asynchronous: true
                }
            }

            Component {
                id: videoComp
                Item {
                    id: videoRoot
                    property bool wantPlaying: true
                    readonly property real minRate: 0.05

                    MediaPlayer {
                        id: player
                        source: layerItem.path
                        loops: MediaPlayer.Infinite
                        videoOutput: videoOut
                        autoPlay: true
                    }

                    VideoOutput {
                        id: videoOut
                        anchors.fill: parent
                        fillMode: VideoOutput.PreserveAspectCrop
                    }

                    NumberAnimation {
                        id: slowDown
                        target: player
                        property: "playbackRate"
                        to: videoRoot.minRate
                        duration: 1500
                        easing.type: Easing.OutSine
                        onFinished: player.pause()
                    }

                    NumberAnimation {
                        id: speedUp
                        target: player
                        property: "playbackRate"
                        to: 1.0
                        duration: 1500
                        easing.type: Easing.InSine
                    }

                    function toggle() {
                        if (wantPlaying) {
                            speedUp.stop()
                            slowDown.start()
                        } else {
                            slowDown.stop()
                            if (player.playbackState !== MediaPlayer.PlayingState) {
                                player.playbackRate = minRate
                                player.play()
                            }
                            speedUp.start()
                        }
                        wantPlaying = !wantPlaying
                    }

                    MouseArea {
                        anchors.fill: parent
                        onDoubleClicked: videoRoot.toggle()
                    }
                }
            }

            Item {
                id: mask
                anchors.fill: parent
                visible: false
                layer.enabled: !layerItem.done

                Rectangle {
                    width: layerItem.radius * 2
                    height: width
                    radius: width / 2
                    x: layerItem.cx - layerItem.radius
                    y: layerItem.cy - layerItem.radius
                    color: "white"
                    antialiasing: true
                }
            }

            MultiEffect {
                anchors.fill: parent
                visible: !layerItem.done
                source: content
                maskEnabled: true
                maskSource: mask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }
    }

    Connections {
        target: ShellConfig
        function onCurrentWallpaperChanged() {
            const w = ShellConfig.currentWallpaper
            wallpaperRenderer.model.append({
                "path": String(w.path),
                "type": String(w.type ?? "")
            })
        }
    }
}
