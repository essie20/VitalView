import QtQuick
import QtQuick.Layouts

/**
 * VitalCard - Displays a single vital sign with visual feedback
 *
 * A reusable component for displaying heart rate, SpO2, or other
 * vital signs with color-coded status indication.
 */
Rectangle {
    id: root

    property string title: "Vital"
    property int value: 0
    property string unit: ""
    property string icon: "❤"
    property color accentColor: "#00ff88"
    property int minValue: 0
    property int maxValue: 100

    // Status calculation
    readonly property bool isNormal: value >= minValue && value <= maxValue
    readonly property color statusColor: isNormal ? accentColor : "#ff5555"

    radius: 16
    color: "#12121a"
    border.color: "#2a2a3a"
    border.width: 1

    // Pulse animation on value change
    SequentialAnimation on scale {
        id: pulseAnim
        running: false
        NumberAnimation { to: 1.02; duration: 100; easing.type: Easing.OutQuad }
        NumberAnimation { to: 1.0; duration: 100; easing.type: Easing.InQuad }
    }

    Connections {
        target: root
        function onValueChanged() {
            pulseAnim.start()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 8

        // Header row
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: root.icon
                font.pixelSize: 16
            }

            Text {
                text: root.title
                color: "#888899"
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Item { Layout.fillWidth: true }

            // Status indicator
            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: root.statusColor

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.4; duration: 800 }
                    NumberAnimation { to: 1.0; duration: 800 }
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Value display
        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            Layout.alignment: Qt.AlignBottom

            Text {
                text: root.value
                color: root.statusColor
                font.pixelSize: 56
                font.weight: Font.Bold
                font.family: "Segoe UI"

                Behavior on color {
                    ColorAnimation { duration: 300 }
                }
            }

            Text {
                text: root.unit
                color: "#666680"
                font.pixelSize: 20
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 10
            }
        }

        // Range indicator bar
        Rectangle {
            Layout.fillWidth: true
            height: 4
            radius: 2
            color: "#1a1a25"

            Rectangle {
                width: parent.width * Math.min(1, Math.max(0, (root.value - root.minValue + 20) / (root.maxValue - root.minValue + 40)))
                height: parent.height
                radius: 2
                color: root.statusColor
                opacity: 0.6

                Behavior on width {
                    NumberAnimation { duration: 200 }
                }
            }
        }

        // Range labels
        RowLayout {
            Layout.fillWidth: true

            Text {
                text: "Normal: " + root.minValue + "-" + root.maxValue
                color: "#444455"
                font.pixelSize: 10
            }

            Item { Layout.fillWidth: true }

            Text {
                text: root.isNormal ? "NORMAL" : "ALERT"
                color: root.isNormal ? "#00ff88" : "#ff5555"
                font.pixelSize: 10
                font.weight: Font.Medium
            }
        }
    }
}
