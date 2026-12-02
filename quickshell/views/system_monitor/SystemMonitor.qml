import QtQuick
import "root:/"
import "root:/core/theme"
import "root:/_shared/generic"
import "root:/utils/"
import "root:/views/system_monitor/controls"

Rectangle {
    id: root

    width: r.width + padding * 2
    height: 256

    color: Catppuccin.base
    border {
        width: 2
        color: Catppuccin.surface0
    }

    MouseArea { anchors.fill: root }

    property int padding: 8

    Row {
        id: r
        x: root.padding
        y: root.padding
        height: root.height - root.padding * 2

        spacing: 8
        
        CircularProgress {
            id: leftPanel

            from: SystemMonitorStates.cpuMinHz
            to: SystemMonitorStates.cpuMaxHz
            value: SystemMonitorStates.cpuHz
            displayValue: StrConverter.kHzToH(value, 2)
            secondaryValue: SystemMonitorStates.cpuTemp + "󰔄"

            width: height
            height: r.height
        }
        Column {
            id: rightPanel
            height: r.height
            width: height * 2

            Column {
                id: barPanel
                width: parent.width

                ProgressBar {
                    width: rightPanel.width

                    prefix: ""
                    displayValue: StrConverter.byteToH(curr, 2) + " / " + StrConverter.byteToH(to, 2)
                    barColor: Catppuccin.green
                    curr: SystemMonitorStates.usedMem
                    from: 0
                    to: SystemMonitorStates.totalMem
                }
                ProgressBar {
                    width: rightPanel.width

                    prefix: ""
                    displayValue: StrConverter.byteToH(curr, 2) + " / " + StrConverter.byteToH(to, 2)
                    barColor: Catppuccin.lavender
                    curr: SystemMonitorStates.usedSwap
                    from: 0
                    to: SystemMonitorStates.totalSwap
                }
                // Repeater {
                //     model: SystemMonitorStates.mounts
                //     delegate: ProgressBar {
                //         width: rightPanel.width
                //
                //         prefix: " (" + modelData.name +")"
                //         displayValue: StrConverter.byteToH(curr) + " / " + StrConverter.byteToH(to)
                //         barColor: Catppuccin.mauve
                //         curr: modelData.used
                //         from: 0
                //         to: modelData.total
                //     }
                // }
            }

            Row {
                id: chartPanel
                width: parent.width
                height: parent.height - barPanel.height

                spacing: 8

                LineChart {
                    id: netLineChart
                    height: chartPanel.height
                    width: chartPanel.width * 0.75

                    displayPoints: 50
                    max: 67108864
                    min: -(max / 10)
                    lines: [
                        {
                            color: Catppuccin.red,
                            points: SystemMonitorStates.netUpHistory,
                        },
                        {
                            color: Catppuccin.yellow,
                            points: SystemMonitorStates.netDownHistory,
                        }
                    ]

                    // displayPoints: 15
                    // min: 0
                    // max: 100
                    // lines: [
                    //     {
                    //         color: Catppuccin.red,
                    //         points: [5, 3, 40, 53, 2, 49, 42, 9, 70, 43, 50, 97, 4],
                    //     }
                    // ]
                }
                Column {
                    id: netTextPanel
                    width: parent.width - parent.spacing - netLineChart.width
                    height: childrenRect.height
                    anchors.bottom: parent.bottom

                    AlignedKeyValueText {
                        width: parent.width

                        prefix: ""
                        value: StrConverter.byteToH(SystemMonitorStates.netUpPerS) + "/s"
                        prefixColor: Catppuccin.red
                    }
                    AlignedKeyValueText {
                        width: parent.width

                        prefix: ""
                        value: StrConverter.byteToH(SystemMonitorStates.netDownPerS) + "/s"
                        prefixColor: Catppuccin.yellow
                    }
                }
            }
        }
    }
}
