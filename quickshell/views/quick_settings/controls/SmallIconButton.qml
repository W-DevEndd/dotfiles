import QtQuick
import QtQuick.Controls
import "root:/core/theme"

Button {
    id: root

    property string displayIcon: "#"
    property color iconColor: Catppuccin.text
    property color bgColor: root.hovered ? Catppuccin.surface1 : Catppuccin.surface0

    background: Rectangle {
        color: root.bgColor
        radius: 5

        Text {
            text: root.displayIcon
            color: root.iconColor
            anchors.centerIn: parent
        }
    }
}
