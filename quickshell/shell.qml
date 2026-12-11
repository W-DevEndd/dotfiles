import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "root:/core/services"
import "root:/core/theme"
import "root:/core/utils"
import "root:/views"
import "root:/views/topbar"
import "root:/views/background"
import "root:/views/overlays"

ShellRoot {
    id: root
    property int windowGaps: 6
    property int windowRounding: 12

    property real shellOpacity: 0.9

    // property var _test: QtObject {
    //     id: test
    //     property var p: null
    //     Component.onCompleted: {
    //         test.p = Cache.cacheWallpaper(Pathlibs.userResolve("~/.wallpapers/elaina.jpg"))
    //     }
    //     property var _timer: Timer {
    //         interval: 1000
    //         repeat: true
    //         running: true
    //         onTriggered: {
    //             console.log(JSON.stringify(test.p, null, 4))
    //         }
    //     }
    // }
    FontLoader {}

    PushNotification {
        opacity: ShellConfig.shellOpacity
        gaps: ShellConfig.windowGaps
        corner: ShellConfig.windowRounding

        anchors {
            right: true
            bottom: true
        }
    }

    TopBar {
        id: topbar
        showBg: ShellConfig.useTopBarBg
        opacity: ShellConfig.shellOpacity
        cornerSize: ShellConfig.windowRounding + ShellConfig.windowGaps
        WlrLayershell.layer: (TopLvl.isFullScreen || PopupStates.needTopBar) ? WlrLayer.Overlay : WlrLayer.Bottom
        margins.top: (TopLvl.isFullScreen && !PopupStates.needTopBar) ? -height : 0
    }

    PopupsLoader {
        id: popupsLoader

        windowGaps: ShellConfig.windowGaps
        windowRounding: ShellConfig.windowRounding
        shellOpacity: ShellConfig.shellOpacity
        topbarMargins: topbar.exclusiveZone + topbar.margins.top
    }

    Background {}
}
