import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import VitalView

Window {
    id: mainWindow
    width: 1400
    height: 800
    minimumWidth: 1000
    minimumHeight: 700
    visible: true
    title: "VitalView - Patient Monitor"
    color: "#0a0a0f"

    // Backend instances
    VitalSignSimulator {
        id: simulator
        Component.onCompleted: start()
    }

    NetworkManager {
        id: networkManager
    }

    // Connect simulator to network broadcasting
    Connections {
        target: simulator
        function onEcgDataChanged() {
            // Broadcast data when in server mode
            if (networkManager.mode === NetworkManager.Server && networkManager.isConnected) {
                networkManager.broadcastData(simulator.heartRate, simulator.spO2, simulator.ecgData)
            }
        }
    }

    // Determine which data source to use
    property bool useRemoteData: networkManager.mode === NetworkManager.Client && networkManager.isConnected
    property int displayHeartRate: useRemoteData ? networkManager.remoteHeartRate : simulator.heartRate
    property int displaySpO2: useRemoteData ? networkManager.remoteSpO2 : simulator.spO2
    property var displayEcgData: useRemoteData ? networkManager.remoteEcgData : simulator.ecgData

    // Main layout - using Column + Row for more predictable behavior
    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // Header
        Rectangle {
            width: parent.width
            height: 60
            color: "transparent"

            Row {
                anchors.fill: parent
                spacing: 20

                // Logo/Title
                Row {
                    spacing: 12
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 8
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#00ff88" }
                            GradientStop { position: 1.0; color: "#00cc6a" }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "❤"
                            font.pixelSize: 20
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            text: "VitalView"
                            color: "#ffffff"
                            font.pixelSize: 24
                            font.weight: Font.Bold
                        }
                        Text {
                            text: "Patient Monitor System"
                            color: "#666680"
                            font.pixelSize: 12
                        }
                    }
                }

                // Spacer
                Item {
                    width: parent.width - 400 - 300
                    height: 1
                }

                // Right side controls
                Row {
                    spacing: 12
                    anchors.verticalCenter: parent.verticalCenter

                    // Data source indicator
                    Rectangle {
                        width: sourceRow.width + 24
                        height: 32
                        radius: 16
                        color: useRemoteData ? "#1a2d3d" : "#1a3d2e"
                        border.color: useRemoteData ? "#55aaff55" : "#00ff8855"
                        border.width: 1

                        Row {
                            id: sourceRow
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: useRemoteData ? "📡" : "💻"
                                font.pixelSize: 12
                            }

                            Text {
                                text: useRemoteData ? "REMOTE" : "LOCAL"
                                color: useRemoteData ? "#55aaff" : "#00ff88"
                                font.pixelSize: 11
                                font.weight: Font.Medium
                            }
                        }
                    }

                    // Status indicator
                    Rectangle {
                        width: statusRow.width + 32
                        height: 40
                        radius: 20
                        color: simulator.isRunning ? "#1a3d2e" : "#3d1a1a"
                        border.color: simulator.isRunning ? "#00ff8855" : "#ff555555"
                        border.width: 1

                        Row {
                            id: statusRow
                            anchors.centerIn: parent
                            spacing: 10

                            Rectangle {
                                width: 10
                                height: 10
                                radius: 5
                                color: simulator.isRunning ? "#00ff88" : "#ff5555"
                                anchors.verticalCenter: parent.verticalCenter

                                SequentialAnimation on opacity {
                                    running: simulator.isRunning
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 0.3; duration: 500 }
                                    NumberAnimation { to: 1.0; duration: 500 }
                                }
                            }

                            Text {
                                text: simulator.isRunning ? "MONITORING" : "STOPPED"
                                color: simulator.isRunning ? "#00ff88" : "#ff5555"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                        }
                    }

                    // Control button
                    Button {
                        visible: !useRemoteData
                        width: 100
                        height: 40

                        background: Rectangle {
                            radius: 8
                            color: parent.pressed ? "#2a2a3a" : (parent.hovered ? "#202030" : "#1a1a25")
                            border.color: "#3a3a50"
                            border.width: 1
                        }

                        contentItem: Text {
                            text: simulator.isRunning ? "⏹ Stop" : "▶ Start"
                            color: "#ffffff"
                            font.pixelSize: 14
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: simulator.isRunning ? simulator.stop() : simulator.start()
                    }
                }
            }
        }

        // Main content area - ECG on left, Vitals on right
        Row {
            width: parent.width
            height: parent.height - 80
            spacing: 20

            // ECG Waveform panel (LEFT - takes most space)
            Rectangle {
                id: ecgPanel
                width: parent.width - 320 - 20  // Full width minus vitals panel minus spacing
                height: parent.height
                radius: 16
                color: "#12121a"
                border.color: "#2a2a3a"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 16

                    // Panel header
                    Row {
                        width: parent.width

                        Text {
                            text: "ECG Waveform"
                            color: useRemoteData ? "#55aaff" : "#00ff88"
                            font.pixelSize: 16
                            font.weight: Font.Medium
                        }

                        Item { width: parent.width - 150; height: 1 }

                        Text {
                            text: "Lead II"
                            color: "#666680"
                            font.pixelSize: 12
                        }
                    }

                    // Waveform canvas
                    Item {
                        width: parent.width
                        height: parent.height - 40

                        Canvas {
                            id: ecgCanvas
                            anchors.fill: parent

                            property var ecgData: displayEcgData
                            property color waveColor: useRemoteData ? "#55aaff" : "#00ff88"

                            onEcgDataChanged: requestPaint()

                            onPaint: {
                                var ctx = getContext("2d");
                                var w = width;
                                var h = height;

                                // Clear
                                ctx.fillStyle = "#12121a";
                                ctx.fillRect(0, 0, w, h);

                                // Draw grid
                                ctx.strokeStyle = "#1f1f2a";
                                ctx.lineWidth = 1;
                                ctx.beginPath();

                                // Vertical lines
                                for (var i = 0; i < w; i += 40) {
                                    ctx.moveTo(i, 0);
                                    ctx.lineTo(i, h);
                                }
                                // Horizontal lines
                                for (var j = 0; j < h; j += 40) {
                                    ctx.moveTo(0, j);
                                    ctx.lineTo(w, j);
                                }
                                ctx.stroke();

                                // Draw center line
                                ctx.strokeStyle = "#2a2a40";
                                ctx.lineWidth = 1;
                                ctx.beginPath();
                                ctx.moveTo(0, h / 2);
                                ctx.lineTo(w, h / 2);
                                ctx.stroke();

                                // Draw ECG waveform
                                if (!ecgData || ecgData.length === 0) return;

                                ctx.strokeStyle = waveColor;
                                ctx.lineWidth = 2.5;
                                ctx.lineCap = "round";
                                ctx.lineJoin = "round";
                                ctx.beginPath();

                                var dataLen = ecgData.length;
                                var xStep = w / (dataLen - 1);
                                var yCenter = h / 2;
                                var yScale = h * 0.35;

                                for (var k = 0; k < dataLen; k++) {
                                    var x = k * xStep;
                                    var y = yCenter - (ecgData[k] * yScale);

                                    if (k === 0) {
                                        ctx.moveTo(x, y);
                                    } else {
                                        ctx.lineTo(x, y);
                                    }
                                }
                                ctx.stroke();

                                // Glow effect
                                var glowColor = useRemoteData ? "#55aaff33" : "#00ff8833";
                                ctx.strokeStyle = glowColor;
                                ctx.lineWidth = 8;
                                ctx.beginPath();
                                for (var m = 0; m < dataLen; m++) {
                                    var gx = m * xStep;
                                    var gy = yCenter - (ecgData[m] * yScale);
                                    if (m === 0) {
                                        ctx.moveTo(gx, gy);
                                    } else {
                                        ctx.lineTo(gx, gy);
                                    }
                                }
                                ctx.stroke();
                            }
                        }

                        // Scan line effect (only for local simulation)
                        Rectangle {
                            visible: !useRemoteData && simulator.isRunning
                            width: 3
                            height: parent.height
                            color: "#00ff88"
                            opacity: 0.6
                            x: parent.width - 15

                            Rectangle {
                                width: 80
                                height: parent.height
                                anchors.right: parent.left
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 1.0; color: "#00ff8840" }
                                }
                            }
                        }
                    }
                }
            }

            // Right side panel (Vitals + Network)
            Column {
                width: 320
                height: parent.height
                spacing: 16

                // Heart Rate Card
                VitalCard {
                    width: parent.width
                    height: 150
                    title: "Heart Rate"
                    value: displayHeartRate
                    unit: "BPM"
                    icon: "❤"
                    accentColor: "#ff6b6b"  // Warm red for heart
                    minValue: 60
                    maxValue: 100
                }

                // SpO2 Card
                VitalCard {
                    width: parent.width
                    height: 150
                    title: "SpO2"
                    value: displaySpO2
                    unit: "%"
                    icon: "💧"
                    accentColor: "#4dabf7"  // Medical blue
                    minValue: 95
                    maxValue: 100
                }

                // Network Panel
                NetworkPanel {
                    width: parent.width
                    height: parent.height - 316 - 32
                    networkManager: networkManager
                }
            }
        }
    }
}
