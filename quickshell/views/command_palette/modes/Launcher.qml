import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets
import "root:/core/theme"
import "root:/core/utils"
import "root:/_shared/generic"
import "../"

ListView {
    id: root

    property string inpText: ""

    function handleEnter() { root.currentItem.execute() }
    property var handleClose: () => {}

    height: Math.min(childrenRect.height, 500)
    model: ScriptModel {
        values: {
            let filteredApps = [];
            let cmd = root.inpText;
            if (!root.inpText.startsWith(">")) {
                const allApps = (
                    root.inpText.startsWith("/") ? CommandRegistry.cmpCustomCommands :
                    [...DesktopEntries.applications.values].sort((a, b) => a.name.localeCompare(b.name))
                );

                const query = root.inpText.toLowerCase();
                filteredApps = query === "" ? allApps : allApps
                .map(app => {
                    const name = app.name.toLowerCase();
                    let qIdx = 0;
                    let score = 0;
                    let streak = 0;

                    for (let i = 0; i < name.length && qIdx < query.length; i++) {
                        if (name[i] === query[qIdx]) {
                            if (i === 0 || name[i - 1] === " ") score += 10;
                            streak++;
                            score += streak * 5;
                            qIdx++;
                        } else streak = 0;
                    }

                    return { app: app, score: qIdx === query.length ? score : 0 };
                })
                .filter(item => item.score > 0)
                .sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name))
                .map(item => item.app);
            } else cmd = root.inpText.slice(1);

            if (!filteredApps.length) return [{
                name: "Run `" + cmd + "` as sh",
                icon: "application-x-shellscript",
                execute: () => { Quickshell.execDetached(["sh", "-c", cmd]) },
            }];
            root.currentIndex = 0;

            return filteredApps;
        }
    }

    highlight: BasePanel {
        width: root.width
        height: 40
        bgColor: Catppuccin.surface0
        bgRadius: 10
        borderWidth: 0

        Behavior on y { SpringAnimation {
            spring: 3
            damping: 0.2
            duration: 150
        } }
    }
    highlightMoveDuration: 150

    delegate: Loader {
        id: desktopItem

        width: root.width
        height: 40

        function execute() {
            modelData.execute();
            if (!modelData.dontCloseOnExec) root.handleClose();
        }
        Component {
            id: itemComponent
            Item {
                width: desktopItem.width
                height: desktopItem.height

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (root.currentIndex === index) return desktopItem.execute()
                        root.currentIndex = index
                    }
                    HoverHandler {
                        // onHoveredChanged: if (hovered) { root.currentIndex = index
                        cursorShape: Qt.PointingHandCursor
                    }
                }

                Row {
                    anchors.fill: parent

                    padding: 4
                    spacing: 4

                    IconImage {
                        height: parent.height - parent.padding * 2
                        width: height
                        source: Quickshell.iconPath(modelData.icon, "image-missing")
                        asynchronous: true
                    }

                    Item {
                        height: parent.height - parent.padding * 2
                        width: childrenRect.width

                        BaseText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name
                        }
                    }
                }
            }
        }
        asynchronous: true
        sourceComponent: itemComponent
    }
}
