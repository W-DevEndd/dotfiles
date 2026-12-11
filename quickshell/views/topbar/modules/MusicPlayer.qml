import Quickshell.Services.Mpris
import QtQuick
import "root:/core/theme"
import "root:/_shared/generic"

BasePanel {
    id: root

    readonly property var players: Mpris.players.values
    property int manualIndex: -1
    readonly property MprisPlayer activePlayer: {
        if (players.length === 0) return null;

        if (manualIndex >= 0 && manualIndex < players.length) {
            return players[manualIndex];
        }

        for (let i = 0; i < players.length; i++) {
            if (players[i].playbackState === MprisPlaybackState.Playing) {
                return players[i];
            }
        }

        return players[0];
    }

    property int padding: 5
    width: row.width + padding * 2

    Row {
        id: row

        height: root.height - root.padding * 2
        spacing: 5

        x: root.padding
        y: root.padding

        BasePanel {
            id: playButton
            height: row.height
            width: height
            borderWidth: 0
            bgRadius: height / 2
            bgColor: hoverHandle.hovered ? Catppuccin.surface0 : "transparent"

            property var p: root.activePlayer
            property bool isPlaying: p?.playbackState === MprisPlaybackState.Playing
            property real progress: (p && p.lengthSupported && p.positionSupported && p.length > 0)
                ? Math.max(0, Math.min(1, p.position / p.length))
                : 0


            Timer {
                interval: 250
                property var p: playButton.p
                repeat: true
                running: playButton.isPlaying && playButton.p !== null
                onTriggered: playButton.p?.positionChanged()
            }

            property real morphProgress: isPlaying ? 1.0 : 0.0
            Behavior on morphProgress {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }

            onMorphProgressChanged: iconCanvas.requestPaint()
            onProgressChanged: iconCanvas.requestPaint()

            Canvas {
                id: iconCanvas
                anchors.fill: parent
                antialiasing: true

                property real iconScale: 0.65

                property color iconColor: Catppuccin.text
                property color trackColor: Catppuccin.surface0
                property color progressColor: Catppuccin.blue

                function lerp(a, b, t) {
                    return a + (b - a) * t
                }

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()

                    var w = width
                    var h = height
                    var t = playButton.morphProgress
                    var cornerRadius = Math.min(w, h) * 0.05

                    var rw = 2
                    var cx = w / 2
                    var cy = h / 2
                    var r = Math.min(w, h) / 2 - rw / 2 - 1

                    ctx.lineWidth = rw
                    ctx.lineCap = "round"
                    ctx.strokeStyle = trackColor
                    ctx.beginPath()
                    ctx.arc(cx, cy, r, 0, Math.PI * 2)
                    ctx.stroke()

                    var clampedProgress = Math.max(0, Math.min(1, playButton.progress))
                    if (clampedProgress > 0) {
                        ctx.strokeStyle = progressColor
                        ctx.beginPath()
                        ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * clampedProgress)
                        ctx.stroke()
                    }

                    ctx.save()
                    ctx.translate(cx, cy)
                    ctx.scale(iconScale, iconScale)
                    ctx.translate(-cx, -cy)

                    ctx.fillStyle = iconColor
                    ctx.strokeStyle = iconColor
                    ctx.lineWidth = cornerRadius
                    ctx.lineJoin = "round" // Bo tròn các đỉnh nhọn

                    if (t === 0) {
                        ctx.beginPath()
                        ctx.moveTo(w * 0.36, h * 0.27)
                        ctx.lineTo(w * 0.74, h * 0.50)
                        ctx.lineTo(w * 0.36, h * 0.73)
                        ctx.closePath()
                        ctx.fill()
                        ctx.stroke() // Phủ thêm viền bo tròn góc
                        ctx.restore()
                        return
                    }

                    ctx.beginPath()
                    ctx.moveTo(w * lerp(0.36, 0.29, t), h * lerp(0.27, 0.27, t))
                    ctx.lineTo(w * lerp(0.55, 0.43, t), h * lerp(0.385, 0.27, t))
                    ctx.lineTo(w * lerp(0.55, 0.43, t), h * lerp(0.615, 0.73, t))
                    ctx.lineTo(w * lerp(0.36, 0.29, t), h * lerp(0.73, 0.73, t))
                    ctx.closePath()
                    ctx.fill()
                    ctx.stroke()

                    // Nửa phải
                    ctx.beginPath()
                    ctx.moveTo(w * lerp(0.55, 0.57, t), h * lerp(0.385, 0.27, t))
                    ctx.lineTo(w * lerp(0.74, 0.71, t), h * lerp(0.50, 0.27, t))
                    ctx.lineTo(w * lerp(0.74, 0.71, t), h * lerp(0.50, 0.73, t))
                    ctx.lineTo(w * lerp(0.55, 0.57, t), h * lerp(0.615, 0.73, t))
                    ctx.closePath()
                    ctx.fill()
                    ctx.stroke()

                    ctx.restore()

                }
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                onClicked: {
                    if (root.activePlayer) {
                        root.activePlayer.togglePlaying()
                    }
                }
                HoverHandler {
                    id: hoverHandle
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }


        Item {
            id: marqueeContainer

            readonly property real maxTextWidth: 200
            readonly property real overflow: txt.implicitWidth - width

            width: Math.min(txt.implicitWidth, maxTextWidth)
            height: txt.implicitHeight

            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

            anchors.verticalCenter: row.verticalCenter
            x: root.padding
            clip: true

            BaseText {
                id: txt
                text: root.activePlayer?.trackTitle ?? "No Media"
                anchors.verticalCenter: parent.verticalCenter
                x: 0

                onTextChanged: {
                    scrollAnim.stop()
                    x = 0
                    if (marqueeContainer.overflow > 0) {
                        scrollAnim.start()
                    }
                }

                SequentialAnimation on x {
                    id: scrollAnim
                    running: marqueeContainer.overflow > 0
                    loops: Animation.Infinite

                    PauseAnimation { duration: 1500 }

                    NumberAnimation {
                        to: -marqueeContainer.overflow
                        duration: Math.max(1000, marqueeContainer.overflow * 35)
                        easing.type: Easing.InOutSine
                    }

                    PauseAnimation { duration: 1500 }

                    NumberAnimation {
                        to: 0
                        duration: Math.max(1000, marqueeContainer.overflow * 35)
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }
    }
}
