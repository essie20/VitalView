#include "NetworkManager.h"
#include <QHostAddress>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkInterface>

NetworkManager::NetworkManager(QObject *parent)
    : QObject(parent), m_mode(Standalone), m_serverAddress("127.0.0.1"),
      m_port(DEFAULT_PORT), m_isConnected(false),
      m_statusMessage("Standalone Mode"), m_connectedClients(0),
      m_remoteHeartRate(0), m_remoteSpO2(0), m_server(nullptr),
      m_clientSocket(nullptr), m_reconnectTimer(new QTimer(this)),
      m_reconnectAttempts(0) {
  m_remoteEcgData.resize(200);
  m_remoteEcgData.fill(0.0);

  // Setup reconnection timer
  m_reconnectTimer->setInterval(3000);
  connect(m_reconnectTimer, &QTimer::timeout, this,
          &NetworkManager::attemptReconnect);
}

NetworkManager::~NetworkManager() { disconnectNetwork(); }

void NetworkManager::setMode(NetworkMode mode) {
  if (m_mode != mode) {
    // Disconnect current mode before switching
    disconnectNetwork();
    m_mode = mode;
    emit modeChanged();

    switch (mode) {
    case Standalone:
      setStatusMessage("Standalone Mode");
      break;
    case Server:
      setStatusMessage("Server Mode (Disconnected)");
      break;
    case Client:
      setStatusMessage("Client Mode (Disconnected)");
      break;
    }
  }
}

void NetworkManager::setServerAddress(const QString &address) {
  if (m_serverAddress != address) {
    m_serverAddress = address;
    emit serverAddressChanged();
  }
}

void NetworkManager::setPort(int port) {
  if (m_port != port && port > 0 && port < 65536) {
    m_port = port;
    emit portChanged();
  }
}

void NetworkManager::connectNetwork() {
  disconnectNetwork(); // Clean up any existing connections

  if (m_mode == Standalone) {
    setStatusMessage("Standalone Mode - No network needed");
    return;
  }

  if (m_mode == Server) {
    // Start TCP server
    m_server = new QTcpServer(this);
    connect(m_server, &QTcpServer::newConnection, this,
            &NetworkManager::onNewConnection);

    if (m_server->listen(QHostAddress::Any, m_port)) {
      setConnected(true);

      // Get local IP for display
      QString localIp = "127.0.0.1";
      const auto addresses = QNetworkInterface::allAddresses();
      for (const QHostAddress &address : addresses) {
        if (address.protocol() == QAbstractSocket::IPv4Protocol &&
            !address.isLoopback()) {
          localIp = address.toString();
          break;
        }
      }

      setStatusMessage(
          QString("Server listening on %1:%2").arg(localIp).arg(m_port));
    } else {
      setStatusMessage(
          QString("Failed to start server: %1").arg(m_server->errorString()));
      delete m_server;
      m_server = nullptr;
    }
  } else if (m_mode == Client) {
    // Connect to remote server
    m_clientSocket = new QTcpSocket(this);

    connect(m_clientSocket, &QTcpSocket::connected, this,
            &NetworkManager::onConnected);
    connect(m_clientSocket, &QTcpSocket::disconnected, this,
            &NetworkManager::onDisconnected);
    connect(m_clientSocket, &QTcpSocket::readyRead, this,
            &NetworkManager::onReadyRead);
    connect(m_clientSocket, &QTcpSocket::errorOccurred, this,
            &NetworkManager::onError);

    setStatusMessage(
        QString("Connecting to %1:%2...").arg(m_serverAddress).arg(m_port));
    m_clientSocket->connectToHost(m_serverAddress, m_port);
  }
}

void NetworkManager::disconnectNetwork() {
  m_reconnectTimer->stop();
  m_reconnectAttempts = 0;

  // Clean up server
  if (m_server) {
    // Disconnect all clients
    for (QTcpSocket *client : m_clients) {
      client->disconnectFromHost();
      client->deleteLater();
    }
    m_clients.clear();
    m_connectedClients = 0;
    emit connectedClientsChanged();

    m_server->close();
    m_server->deleteLater();
    m_server = nullptr;
  }

  // Clean up client socket
  if (m_clientSocket) {
    m_clientSocket->disconnectFromHost();
    m_clientSocket->deleteLater();
    m_clientSocket = nullptr;
  }

  setConnected(false);
  m_dataBuffer.clear();
}

void NetworkManager::broadcastData(int heartRate, int spO2,
                                   const QVector<qreal> &ecgData) {
  if (m_mode != Server || !m_isConnected || m_clients.isEmpty()) {
    return;
  }

  QByteArray packet = serializeData(heartRate, spO2, ecgData);

  // Broadcast to all connected clients
  for (QTcpSocket *client : m_clients) {
    if (client->state() == QAbstractSocket::ConnectedState) {
      client->write(packet);
      client->flush();
    }
  }
}

// ============================================================================
// Server Slots
// ============================================================================

void NetworkManager::onNewConnection() {
  while (m_server->hasPendingConnections()) {
    QTcpSocket *client = m_server->nextPendingConnection();

    connect(client, &QTcpSocket::disconnected, this,
            &NetworkManager::onClientDisconnected);

    m_clients.append(client);
    m_connectedClients = m_clients.size();
    emit connectedClientsChanged();

    setStatusMessage(QString("Server running - %1 client(s) connected")
                         .arg(m_connectedClients));

    qDebug() << "New client connected from" << client->peerAddress().toString();
  }
}

void NetworkManager::onClientDisconnected() {
  QTcpSocket *client = qobject_cast<QTcpSocket *>(sender());
  if (client) {
    m_clients.removeAll(client);
    client->deleteLater();

    m_connectedClients = m_clients.size();
    emit connectedClientsChanged();

    setStatusMessage(QString("Server running - %1 client(s) connected")
                         .arg(m_connectedClients));

    qDebug() << "Client disconnected";
  }
}

// ============================================================================
// Client Slots
// ============================================================================

void NetworkManager::onConnected() {
  setConnected(true);
  m_reconnectAttempts = 0;
  setStatusMessage(
      QString("Connected to %1:%2").arg(m_serverAddress).arg(m_port));
  qDebug() << "Connected to server";
}

void NetworkManager::onDisconnected() {
  setConnected(false);
  setStatusMessage("Disconnected from server");
  qDebug() << "Disconnected from server";

  // Attempt to reconnect
  if (m_mode == Client && m_reconnectAttempts < MAX_RECONNECT_ATTEMPTS) {
    m_reconnectTimer->start();
  }
}

void NetworkManager::onReadyRead() {
  if (!m_clientSocket)
    return;

  m_dataBuffer.append(m_clientSocket->readAll());

  // Process complete packets (delimited by newline)
  while (m_dataBuffer.contains('\n')) {
    int newlineIndex = m_dataBuffer.indexOf('\n');
    QByteArray packet = m_dataBuffer.left(newlineIndex);
    m_dataBuffer.remove(0, newlineIndex + 1);

    if (!packet.isEmpty()) {
      parseIncomingData(packet);
    }
  }
}

void NetworkManager::onError(QAbstractSocket::SocketError error) {
  Q_UNUSED(error)

  if (m_clientSocket) {
    setStatusMessage(QString("Error: %1").arg(m_clientSocket->errorString()));
  }

  setConnected(false);

  // Attempt to reconnect for recoverable errors
  if (m_mode == Client && m_reconnectAttempts < MAX_RECONNECT_ATTEMPTS) {
    m_reconnectTimer->start();
  }
}

void NetworkManager::attemptReconnect() {
  if (m_mode != Client || m_isConnected) {
    m_reconnectTimer->stop();
    return;
  }

  m_reconnectAttempts++;
  setStatusMessage(QString("Reconnecting... (attempt %1/%2)")
                       .arg(m_reconnectAttempts)
                       .arg(MAX_RECONNECT_ATTEMPTS));

  if (m_reconnectAttempts >= MAX_RECONNECT_ATTEMPTS) {
    m_reconnectTimer->stop();
    setStatusMessage("Connection failed - Max retries reached");
    return;
  }

  // Attempt reconnection
  if (m_clientSocket) {
    m_clientSocket->connectToHost(m_serverAddress, m_port);
  }
}

// ============================================================================
// Private Helpers
// ============================================================================

void NetworkManager::setStatusMessage(const QString &message) {
  if (m_statusMessage != message) {
    m_statusMessage = message;
    emit statusMessageChanged();
  }
}

void NetworkManager::setConnected(bool connected) {
  if (m_isConnected != connected) {
    m_isConnected = connected;
    emit isConnectedChanged();
  }
}

void NetworkManager::parseIncomingData(const QByteArray &data) {
  QJsonParseError error;
  QJsonDocument doc = QJsonDocument::fromJson(data, &error);

  if (error.error != QJsonParseError::NoError) {
    qWarning() << "Failed to parse network data:" << error.errorString();
    return;
  }

  QJsonObject obj = doc.object();

  // Extract vital signs
  m_remoteHeartRate = obj["hr"].toInt();
  m_remoteSpO2 = obj["spo2"].toInt();

  // Extract ECG data and merge into rolling buffer
  QJsonArray ecgArray = obj["ecg"].toArray();
  int newPointsCount = ecgArray.size();

  if (newPointsCount > 0) {
    // Ensure buffer is correct size
    if (m_remoteEcgData.size() != 200) {
      m_remoteEcgData.resize(200);
      m_remoteEcgData.fill(0.0);
    }

    // Shift existing data left to make room for new points
    int shiftAmount = qMin(newPointsCount, 200);
    for (int i = 0; i < 200 - shiftAmount; ++i) {
      m_remoteEcgData[i] = m_remoteEcgData[i + shiftAmount];
    }

    // Append new points at the end
    int startWriteIdx = 200 - shiftAmount;
    for (int i = 0; i < shiftAmount && i < newPointsCount; ++i) {
      m_remoteEcgData[startWriteIdx + i] = ecgArray[i].toDouble();
    }
  }

  emit remoteDataChanged();
  emit dataReceived(m_remoteHeartRate, m_remoteSpO2, m_remoteEcgData);
}

QByteArray NetworkManager::serializeData(int hr, int spO2,
                                         const QVector<qreal> &ecg) {
  QJsonObject obj;
  obj["hr"] = hr;
  obj["spo2"] = spO2;

  // Only send last 50 ECG points to reduce bandwidth
  QJsonArray ecgArray;
  int startIdx = qMax(0, ecg.size() - 50);
  for (int i = startIdx; i < ecg.size(); ++i) {
    ecgArray.append(ecg[i]);
  }
  obj["ecg"] = ecgArray;

  QJsonDocument doc(obj);
  return doc.toJson(QJsonDocument::Compact) + "\n"; // Newline delimiter
}
