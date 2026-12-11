import QtQuick
import "root:/_shared/generic"
import "root:/core/theme"
import "root:/core/services"
import "root:/core/utils"

BasePanel {
    id: root
    width: r.width + padding * 2
    property int padding: 8

    bgColor: hoverHandler.hovered ? Catppuccin.surface0 : Catppuccin.base

    Row {
        id: r
        x: root.padding
        height: root.height

        spacing: 10

        KeyValueText {

            value: StrConverter.byteToH(SystemMonitorStates.netDownPerS + SystemMonitorStates.netUpPerS) + "/s"

            prefix: "󰯎"
            prefixColor: Catppuccin.peach

            height: root.height
        }
        KeyValueText {
            value: SystemMonitorStates.cpuPerc + "%"
            prefix: ""
            prefixColor: Catppuccin.blue

            height: root.height
        }
        KeyValueText {
            value: SystemMonitorStates.memPerc + "%"
            prefix: ""
            prefixColor: Catppuccin.green

            height: root.height
        }
        KeyValueText {
            visible: SystemMonitorStates.swapPerc >= 10
            value: SystemMonitorStates.swapPerc + "%"
            prefix: ""
            prefixColor: Catppuccin.lavender

            height: root.height
        }
    }

    MouseArea {
        anchors.fill: root
        onClicked: PopupStates.showSystemMonitor = !PopupStates.showSystemMonitor

        HoverHandler {
            id: hoverHandler
            cursorShape: Qt.PointingHandCursor
        }
    }
}
