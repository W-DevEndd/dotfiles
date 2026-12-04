import QtQuick
import "root:/_shared/generic"
import "root:/core/services"
import "root:/core/theme"

BasePanel {
    id: root

    width: height

    bgColor: hoverHandler.hovered ? Catppuccin.surface0 : Catppuccin.base

    BaseText {
        anchors.centerIn: root
        text: ""
    }

    MouseArea {
        anchors.fill: root
        onClicked: PopupStates.showQuickSettings = !PopupStates.showQuickSettings

        HoverHandler {
            id: hoverHandler
            enabled: true
            cursorShape: Qt.PointingHandCursor
        }
    }
}
