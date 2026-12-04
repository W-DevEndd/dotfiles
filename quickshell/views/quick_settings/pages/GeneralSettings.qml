import QtQuick
import QtQuick.Controls
import "root:/core/theme"
import "root:/core/services"
import "../controls/"

Column {
    id: root

    required property var parentContentContext

    spacing: 16

    Item {
        id: statusPanel

        height: 24
        width: root.width

        SmallIconTextButtonWithExtra {
            contentColor: DeviceStates.wifiEnabled ? Catppuccin.blue : Catppuccin.text

            onClicked: DeviceStates.wifiEnabled = !DeviceStates.wifiEnabled
            onSecondaryClicked: {
                parentContentContext.isInExtraContent = true
                parentContentContext.loadExtraContent("./pages/WifiSettings.qml", {
                    parentContentContext: root.parentContentContext
                })
            }

            property var connectedWifi: DeviceStates.connectedWifi
            property var wifiStreight: connectedWifi?.signalStrength ?? 0.0

            displayIcon: (
                !connectedWifi ? "󰤭" :
                (wifiStreight > 0.80) ? "󰤨" :
                (wifiStreight > 0.60) ? "󰤨" :
                (wifiStreight > 0.40) ? "󰤥" :
                (wifiStreight > 0.20) ? "󰤢" :
                (wifiStreight > 0.00) ? "󰤟" : "󰤯"

            )
            displayText: connectedWifi?.name ?? "Wifi"

            height: statusPanel.height
            anchors.left: statusPanel.left
        }

        SmallIconTextButton {

            displayIcon: (
                DeviceStates.isCharging ? "󱐋" :
                DeviceStates.batteryPerc >= 95 ? "󰁹" :
                DeviceStates.batteryPerc >= 85 ? "󰂂" :
                DeviceStates.batteryPerc >= 75 ? "󰂁" :
                DeviceStates.batteryPerc >= 65 ? "󰂀" :
                DeviceStates.batteryPerc >= 55 ? "󰁿" :
                DeviceStates.batteryPerc >= 45 ? "󰁾" :
                DeviceStates.batteryPerc >= 35 ? "󰁽" :
                DeviceStates.batteryPerc >= 25 ? "󰁼" :
                DeviceStates.batteryPerc >= 15 ? "󰁻" :
                DeviceStates.batteryPerc >= 5 ? "󰁺" : "󰂎"
            )
            displayText: DeviceStates.batteryPerc + "%"
            contentColor: DeviceStates.isCharging ? Catppuccin.green : Catppuccin.text

            height: statusPanel.height
            anchors.right: statusPanel.right
        }
    }

    ScrollView {
        width: root.width
        height: Math.min(settingsPanel.height, 300)

        // padding: 5

        Column {
            id: settingsPanel
            width: parent.width
            spacing: 5

            OptionSlider {
                id: sinkAudioSlider
                height: 34
                width: parent.width

                displayIcon: DeviceStates.isMutedSink ? "󰝟" : (
                    currentValue >= 40 ? "󰕾" :
                    currentValue >= 10 ? "󰖀" : "󰕿"
                )

                minValue: 0
                maxValue: 100
                sliderStep: 5
                Binding on currentValue {
                    value: DeviceStates.sinkVolume
                }

                onCurrentValueChanged: DeviceStates.sinkVolume = sinkAudioSlider.currentValue
                clickIconHandle: () => DeviceStates.isMutedSink = !DeviceStates.isMutedSink
            }
            OptionSlider {
                id: sourceAudioSlider
                height: 34
                width: parent.width

                displayIcon: DeviceStates.isMutedSource ? "" : ""

                minValue: 0
                maxValue: 100
                sliderStep: 5
                Binding on currentValue {
                    value: DeviceStates.sourceVolume
                }

                onCurrentValueChanged: DeviceStates.sourceVolume = sourceAudioSlider.currentValue
                clickIconHandle: () => DeviceStates.isMutedSource = !DeviceStates.isMutedSource
            }
            OptionSlider {
                id: briSlider
                height: 34
                width: parent.width

                displayIcon: (
                    currentValue > 96 ? "" :
                    currentValue > 88 ? "" :
                    currentValue > 80 ? "" :
                    currentValue > 73 ? "" :
                    currentValue > 65 ? "" :
                    currentValue > 57 ? "" :
                    currentValue > 50 ? "" :
                    currentValue > 42 ? "" :
                    currentValue > 34 ? "" :
                    currentValue > 26 ? "" :
                    currentValue > 19 ? "" :
                    currentValue > 11 ? "" :
                    currentValue > 3 ? "" : ""
                )

                minValue: 0
                maxValue: 100
                sliderStep: 5
                Binding on currentValue {
                    value: DeviceStates.brightnessVolume
                }

                onCurrentValueChanged: DeviceStates.brightnessVolume = briSlider.currentValue
            }
            Item { height: 5; width: parent.width}

            Item {
                id: powerProfileControl
                width: parent.width
                height: 40

                property int padding: 16

                Rectangle {
                    color: Catppuccin.surface0
                    radius: 10
                    anchors.centerIn: powerProfileControl
                    height: powerProfileControl.height
                    width: powerProfileControl.width - powerProfileControl.padding * 2

                    Rectangle {
                        color: Catppuccin.green
                        radius: 10
                        height: parent.height
                        width: parent.width / 3
                        x: width * DeviceStates.powerProfiles.indexOf(DeviceStates.powerProfile)
                        Behavior on x { NumberAnimation {
                            duration: 400
                            easing.type: Easing.InOutExpo
                        }}

                    }

                    Row {
                        width: parent.width
                        height: parent.height
                        spacing: 0
                        Repeater {
                            model: 3
                            delegate: OptionButton {
                                displayIcon: (
                                    modelData === 0 ? "󰌪" :
                                    modelData === 1 ? "󰗑" : "󰓅"
                                )
                                contentColor: (
                                    DeviceStates.powerProfile === DeviceStates.powerProfiles[modelData] ? Catppuccin.crust : Catppuccin.text
                                )
                                Behavior on contentColor { ColorAnimation {
                                    duration: 400
                                    easing.type: Easing.InOutExpo
                                }}
                                bgColor: "transparent"
                                height: parent.height
                                width: parent.width / 3

                                property var clickable: DeviceStates.powerProfile != DeviceStates.powerProfiles[modelData]
                                onClicked: if (clickable) DeviceStates.powerProfile = DeviceStates.powerProfiles[modelData]
                                HoverHandler { enabled: parent.clickable; cursorShape: Qt.PointingHandCursor }
                            }
                        }
                    }
                }
            }
        }
    }
}
