import Quickshell
import Quickshell.Hyprland
import QtQuick
import "root:/core/theme"
import "root:/_shared/generic"
import "./modules/"

PanelWindow {
    id: root

    property real opacity: 1.0
    property int padding: 6

    property int cornerSize: 0
    property int h: 44

    // exclusiveZone: h
    exclusiveZone: h - padding

    anchors {
        top: true
        left: true
        right: true
    }
    // implicitHeight: h + cornerSize
    implicitHeight: h
    color: "transparent"

    Canvas {
        id: bg
        visible: false;
        opacity: root.opacity

        width: root.width
        height: root.height

        onPaint: {
            var ctx = getContext("2d");

            ctx.fillStyle = Catppuccin.base;
            // ctx.fillStyle = "transparent";
            ctx.beginPath();

            ctx.moveTo(0, 0);
            ctx.lineTo(bg.width, 0);
            ctx.lineTo(bg.width, bg.height);
            ctx.quadraticCurveTo(bg.width, bg.height - root.cornerSize, bg.width - root.cornerSize, bg.height - root.cornerSize);
            ctx.lineTo(root.cornerSize, bg.height - root.cornerSize);
            ctx.quadraticCurveTo(0, bg.height - root.cornerSize, 0, bg.height);
            ctx.fill();
        }
    }

    Item {
        id: content;
        width: root.width - root.padding * 2
        height: root.h - root.padding * 2
        x: root.padding
        y: root.padding

        opacity: root.opacity

        Row {
            id: leftModules
            anchors.left: content.left
            height: content.height

            spacing: 5

            HyprWorkspace { height: parent.height }
            MusicPlayer { height: parent.height }
        }

        Row {
            id: middleModules
            anchors.horizontalCenter: content.horizontalCenter
            height: content.height

            spacing: 5

            Monitor {
                height: middleModules.height
            }
        }

        Row {
            id: rightModules
            anchors.right: content.right
            height: content.height

            spacing: 5

            Tray { height: parent.height }
            DateTime { height: parent.height }
            QuickSettingButton { height: parent.height }
        }
    }
}
