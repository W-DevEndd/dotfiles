import Quickshell.Services.Mpris
import QtQuick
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

        Rectangle {
            id: playIcon
            height: row.height
            width: height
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
