import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import VitalView

/**
 * NetworkPanel - Settings panel for TCP/IP configuration
 *
 * Allows users to switch between:
 * - Standalone: Local simulation
 * - Server: Broadcast vital signs to clients
 * - Client: Receive vital signs from remote server
 */
Rectangle {
    id: root

    property NetworkManager networkManager

    radius: 16
    color: "#12121a"
    border.color: "#2a2a3a"
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        // Panel Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "🌐"
                font.pixelSize: 16
            }

            Text {
                text: "Network Configuration"
                color: "#888899"
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Item { Layout.fillWidth: true }

            // Connection status indicator
            Rectangle {
                width: 10
                height: 10
                radius: 5
                color: networkManager && networkManager.isConnected ? "#00ff88" : 
                       (networkManager && networkManager.mode !== NetworkManager.Standalone ? "#ffaa00" : "#666680")

                SequentialAnimation on opacity {
                    running: networkManager && networkManager.mode !== NetworkManager.Standalone && !networkManager.isConnected
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.3; duration: 500 }
                    NumberAnimation { to: 1.0; duration: 500 }
                }
            }
        }

        // Mode Selection
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: [
                    { mode: NetworkManager.Standalone, label: "Standalone", icon: "💻" },
                    { mode: NetworkManager.Server, label: "Server", icon: "📡" },
                    { mode: NetworkManager.Client, label: "Client", icon: "📥" }
                ]

                delegate: Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    radius: 8
                    color: networkManager && networkManager.mode === modelData.mode ? "#1a3d2e" : "#1a1a25"
                    border.color: networkManager && networkManager.mode === modelData.mode ? "#00ff8855" : "#3a3a50"
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: modelData.icon
                            font.pixelSize: 12
                        }

                        Text {
                            text: modelData.label
                            color: networkManager && networkManager.mode === modelData.mode ? "#00ff88" : "#888899"
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (networkManager) {
                                networkManager.mode = modelData.mode
                            }
                        }
                    }
                }
            }
        }

        // Server/Client Configuration (only shown when not Standalone)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12
            visible: networkManager && networkManager.mode !== NetworkManager.Standalone

            // IP Address field (Client mode only)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                visible: networkManager && networkManager.mode === NetworkManager.Client

                Text {
                    text: "Server Address"
                    color: "#666680"
                    font.pixelSize: 11
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: 6
                    color: "#0a0a0f"
                    border.color: ipInput.activeFocus ? "#00ff8855" : "#3a3a50"
                    border.width: 1

                    TextInput {
                        id: ipInput
                        anchors.fill: parent
                        anchors.margins: 10
                        color: "#ffffff"
                        font.pixelSize: 13
                        font.family: "Consolas"
                        text: networkManager ? networkManager.serverAddress : "127.0.0.1"
                        verticalAlignment: TextInput.AlignVCenter
                        selectByMouse: true

                        onTextChanged: {
                            if (networkManager && text !== networkManager.serverAddress) {
                                networkManager.serverAddress = text
                            }
                        }
                    }
                }
            }

            // Port field
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "Port"
                    color: "#666680"
                    font.pixelSize: 11
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: 6
                    color: "#0a0a0f"
                    border.color: portInput.activeFocus ? "#00ff8855" : "#3a3a50"
                    border.width: 1

                    TextInput {
                        id: portInput
                        anchors.fill: parent
                        anchors.margins: 10
                        color: "#ffffff"
                        font.pixelSize: 13
                        font.family: "Consolas"
                        text: networkManager ? networkManager.port.toString() : "7777"
                        verticalAlignment: TextInput.AlignVCenter
                        selectByMouse: true
                        validator: IntValidator { bottom: 1; top: 65535 }

                        onTextChanged: {
                            if (networkManager && text.length > 0) {
                                networkManager.port = parseInt(text)
                            }
                        }
                    }
                }
            }

            // Connect/Disconnect button
            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                text: networkManager && networkManager.isConnected ? 
                      "⏹ Disconnect" : 
                      (networkManager && networkManager.mode === NetworkManager.Server ? "▶ Start Server" : "▶ Connect")

                background: Rectangle {
                    radius: 8
                    color: parent.pressed ? "#2a5a3e" : (parent.hovered ? "#1a4a2e" : "#1a3d2e")
                    border.color: "#00ff8855"
                    border.width: 1
                }

                contentItem: Text {
                    text: parent.text
                    color: "#00ff88"
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    if (networkManager) {
                        if (networkManager.isConnected) {
                            networkManager.disconnectNetwork()
                        } else {
                            networkManager.connectNetwork()
                        }
                    }
                }
            }
        }

        // Status Message
        Rectangle {
            Layout.fillWidth: true
            height: statusText.height + 16
            radius: 6
            color: "#0a0a0f"

            Text {
                id: statusText
                anchors.centerIn: parent
                width: parent.width - 20
                text: networkManager ? networkManager.statusMessage : "No network"
                color: {
                    if (!networkManager) return "#666680"
                    if (networkManager.isConnected) return "#00ff88"
                    if (networkManager.statusMessage.startsWith("Error")) return "#ff5555"
                    return "#ffaa00"
                }
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Connected clients count (Server mode only)
        RowLayout {
            Layout.fillWidth: true
            visible: networkManager && networkManager.mode === NetworkManager.Server && networkManager.isConnected

            Text {
                text: "Connected Clients:"
                color: "#666680"
                font.pixelSize: 11
            }

            Item { Layout.fillWidth: true }

            Text {
                text: networkManager ? networkManager.connectedClients.toString() : "0"
                color: "#00ff88"
                font.pixelSize: 13
                font.weight: Font.Bold
            }
        }

        Item { Layout.fillHeight: true }

        // Help text
        Text {
            Layout.fillWidth: true
            text: {
                if (!networkManager || networkManager.mode === NetworkManager.Standalone) {
                    return "Local simulation mode - no network required"
                } else if (networkManager.mode === NetworkManager.Server) {
                    return "Broadcasts vital signs to connected clients"
                } else {
                    return "Receives vital signs from remote VitalView server"
                }
            }
            color: "#444455"
            font.pixelSize: 10
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
