import QtQuick
import "root:/core/theme"
import "root:/_shared/generic"

Item {
    id: root

    property string prefix: "$"
    property string value: "100"
    property string sampleValue: value
    property color prefixColor: Catppuccin.blue
    property color valueColor: Catppuccin.text
    property int spacing: 8

    readonly property real fixedValueWidth: Math.ceil(valMetrics.width) + 2

    implicitHeight: Math.max(pfx.implicitHeight, valText.implicitHeight)
    implicitWidth: pfx.implicitWidth + spacing + fixedValueWidth

    TextMetrics {
        id: valMetrics
        font: valText.font
        text: root.sampleValue
    }

    BaseText {
        id: pfx
        anchors {
            left: root.left
            verticalCenter: root.verticalCenter
        }
        text: root.prefix
        color: root.prefixColor
    }

    BaseText {
        id: valText
        anchors {
            right: root.right
            verticalCenter: root.verticalCenter
        }
        width: root.fixedValueWidth
        horizontalAlignment: Text.AlignRight
        text: root.value
        color: root.valueColor
    }
}
