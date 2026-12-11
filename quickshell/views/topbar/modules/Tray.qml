import QtQuick
import Quickshell.Services.SystemTray
import "root:/_shared/generic"
import "root:/core/theme"

BasePanel {
    id: root

    property int iconPadding: 5
    property int itemSpacing: 4

    width: main.width + itemSpacing * 2

    Row {
        id: main
        anchors.centerIn: parent
        height: root.height
        spacing: root.itemSpacing

        Repeater {
            model: SystemTray.items

            delegate: BasePanel {
                id: trayItem
                required property SystemTrayItem modelData

                height: main.height - 4
                width: height
                anchors.verticalCenter: parent.verticalCenter

                bgColor: mouseArea.containsMouse ? Catppuccin.surface0 : "transparent"
                borderWidth: 0

                Image {
                    source: trayItem.modelData.icon
                    anchors.centerIn: parent
                    width: parent.width - root.iconPadding * 2
                    height: parent.height - root.iconPadding * 2
                    smooth: true
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) {
                            trayItem.modelData.activate()
                        } else if (mouse.button === Qt.MiddleButton) {
                            trayItem.modelData.secondaryActivate()
                        } else if (mouse.button === Qt.RightButton && trayItem.modelData.hasMenu) {
                            // Mở menu chuột phải của tray item ngay bên dưới icon
                            const pos = trayItem.mapToItem(null, 0, trayItem.height)
                            trayItem.modelData.display(root.QsWindow.window, pos.x, pos.y)
                        }
                    }
                }
            }
        }
    }
}
