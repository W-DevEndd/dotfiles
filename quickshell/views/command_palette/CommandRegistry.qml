pragma Singleton
import QtQuick

QtObject {
    id: root
    property var cmpHandleAutoComplete: (text) => {}

    property var cmpCustomCommands: [
        {
            name: "/wallpaper",
            execute: () => { root.cmpHandleAutoComplete("/wallpaper ") },
            dontCloseOnExec: true,
        },
        {
            name: "/reset",
            execute: () => { Quickshell.execDetached(["sh", "-c", "qs kill; qs"]) },
        },
    ]

}
