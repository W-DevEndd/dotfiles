import Quickshell
import QtQuick
import "root:/"
import "root:/_shared/generic"
import "./pages/"

BasePanel {
    id: root

    property int radius: 10
    bgRadius: radius

    MouseArea { anchors.fill: root }

    height: content.height
    width: 333

    clip: true
    Row {
        id: content
        property var isInExtraContent: false
        property int trueHeight: (isInExtraContent ? extraContent.height: generalContent.height) + padding * 2
        // onTrueHeightChanged: root.contentHeight = Math.max(trueHeight, height)
        function loadExtraContent(path: string, opts) {
            extraContent.setSource(path, opts)
        }

        width: parent.width
        height: trueHeight
        Behavior on height { NumberAnimation {
            easing: Easing.OutExpo
            duration: 400
        }}
        // onHeightChanged: if (height === trueHeight) root.contentHeight = trueHeight

        padding: 8
        spacing: padding
        x: -(generalContent.width + content.spacing) * isInExtraContent
        Behavior on x { NumberAnimation {
            easing: Easing.OutExpo
            duration: 400
        }}

        GeneralSettings {
            id: generalContent
            parentContentContext: content
            width: content.width - content.padding * 2
        }

        Loader {
            id: extraContent
            width: content.width - content.padding * 2
            height: childrenRect.height
            sourceComponent: Item {}
            onLoaded: {
                item.width = extraContent.width 
            }
        }
    }
}
