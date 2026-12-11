import Quickshell.Hyprland
import QtQuick
import "root:/core/theme"
import "root:/_shared/generic"

BasePanel {
    id: root

    property int padding: 5
    width: workspcNumbers.width
    Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

    BasePanel {
        id: focusedScroller
        height: root.height - root.padding
        width: height

        bgColor: Catppuccin.blue
        bgRadius: 6
        borderWidth: 0

        y: root.padding / 2
        x: root.padding / 2 + (height + root.padding) * Hyprland.workspaces.values.indexOf(Hyprland.focusedWorkspace)
        Behavior on x { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }
    }

    Row {
        id: workspcNumbers
        height: root.height
        clip: true

        move: Transition {
            NumberAnimation { 
                property: "x"
                duration: 400 
                easing: Easing.OutExpo
            }
        }

        Repeater {
            model: Hyprland.workspaces
            delegate: BasePanel {
                height: workspcNumbers.height
                width: height

                borderWidth: 0
                bgColor: hoverHandler.hovered && Hyprland.focusedWorkspace !== modelData ? Catppuccin.surface0 : "transparent"

                BaseText {
                    id: numberDisplay
                    text: modelData.id
                    color: Hyprland.focusedWorkspace === modelData ? Catppuccin.base : Catppuccin.text
                    Behavior on color { ColorAnimation { duration: 400; easing: Easing.OutExpo } }

                    anchors.centerIn: parent

                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: modelData.activate()
                    HoverHandler {
                        id: hoverHandler
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }
}
