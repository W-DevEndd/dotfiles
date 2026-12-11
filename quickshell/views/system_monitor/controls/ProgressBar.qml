import QtQuick
import QtQuick.Layouts
import "root:/core/theme"
import "root:/_shared/generic"

Item {
    id: root

    property string prefix: "$"
    property string displayValue: curr + " / " + to
    property string sampleValue: displayValue 
    property color barColor: Catppuccin.red
    property real curr: 35
    property real from: 0
    property real to: 100
    property int spacing: 8

    implicitHeight: 34
    implicitWidth: 250

    TextMetrics {
        id: valMetrics
        font: val.font
        text: root.sampleValue
    }

    RowLayout {
        anchors.fill: parent
        spacing: root.spacing

        BaseText {
            id: pfx
            text: root.prefix
            Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
            id: track
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            height: pfx.implicitHeight
            radius: height / 2
            color: Catppuccin.crust
            clip: true

            Rectangle {
                anchors {
                    left: parent.left
                    top: parent.top
                    bottom: parent.bottom
                }

                property real progress: root.to > root.from
                    ? Math.max(0, Math.min(1, (root.curr - root.from) / (root.to - root.from)))
                    : 0

                width: progress > 0 ? Math.max(height, parent.width * progress) : height
                radius: height / 2
                color: root.barColor

                Behavior on width {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        BaseText {
            id: val
            text: root.displayValue
            Layout.preferredWidth: Math.ceil(valMetrics.width) + 2
            Layout.alignment: Qt.AlignVCenter
            horizontalAlignment: Text.AlignRight
        }
    }
}
