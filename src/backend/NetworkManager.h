#ifndef NETWORKMANAGER_H
#define NETWORKMANAGER_H

#include <QObject>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTimer>
#include <QVector>
#include <QtQml/qqmlregistration.h>


/**
 * @brief NetworkManager - Handles TCP/IP connectivity for distributed
 * monitoring
 *
 * This class enables VitalView to operate in three modes:
 * 1. Standalone: Local simulation only (default)
 * 2. Server: Broadcasts vital signs to connected clients
 * 3. Client: Receives vital signs from a remote server
 *
 * Demonstrates "Configuring systems for different network environments"
 * as required for the Nexstim Software Trainee position.
 *
 * Protocol: Simple JSON packets over TCP
 * Format: {"hr": 72, "spo2": 98, "ecg": [0.1, 0.2, ...]}
 */
class NetworkManager : public QObject {
  Q_OBJECT
  QML_ELEMENT

  // Network mode enumeration
  Q_PROPERTY(NetworkMode mode READ mode WRITE setMode NOTIFY modeChanged)
  Q_PROPERTY(QString serverAddress READ serverAddress WRITE setServerAddress
                 NOTIFY serverAddressChanged)
  Q_PROPERTY(int port READ port WRITE setPort NOTIFY portChanged)
  Q_PROPERTY(bool isConnected READ isConnected NOTIFY isConnectedChanged)
  Q_PROPERTY(
      QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
  Q_PROPERTY(
      int connectedClients READ connectedClients NOTIFY connectedClientsChanged)

  // Remote data (received from server when in client mode)
  Q_PROPERTY(int remoteHeartRate READ remoteHeartRate NOTIFY remoteDataChanged)
  Q_PROPERTY(int remoteSpO2 READ remoteSpO2 NOTIFY remoteDataChanged)
  Q_PROPERTY(
      QVector<qreal> remoteEcgData READ remoteEcgData NOTIFY remoteDataChanged)

public:
  enum NetworkMode {
    Standalone = 0, // Local simulation only
    Server = 1,     // Broadcasting to clients
    Client = 2      // Receiving from server
  };
  Q_ENUM(NetworkMode)

  explicit NetworkManager(QObject *parent = nullptr);
  ~NetworkManager() override;

  // Property getters
  NetworkMode mode() const { return m_mode; }
  QString serverAddress() const { return m_serverAddress; }
  int port() const { return m_port; }
  bool isConnected() const { return m_isConnected; }
  QString statusMessage() const { return m_statusMessage; }
  int connectedClients() const { return m_connectedClients; }

  int remoteHeartRate() const { return m_remoteHeartRate; }
  int remoteSpO2() const { return m_remoteSpO2; }
  QVector<qreal> remoteEcgData() const { return m_remoteEcgData; }

  // Property setters
  void setMode(NetworkMode mode);
  void setServerAddress(const QString &address);
  void setPort(int port);

public slots:
  /**
   * @brief connect - Initiate connection (client) or start listening (server)
   */
  void connectNetwork();

  /**
   * @brief disconnect - Close all connections
   */
  void disconnectNetwork();

  /**
   * @brief broadcastData - Send vital signs to all connected clients (server
   * mode)
   * @param heartRate Current heart rate
   * @param spO2 Current SpO2
   * @param ecgData Current ECG buffer
   */
  void broadcastData(int heartRate, int spO2, const QVector<qreal> &ecgData);

signals:
  void modeChanged();
  void serverAddressChanged();
  void portChanged();
  void isConnectedChanged();
  void statusMessageChanged();
  void connectedClientsChanged();
  void remoteDataChanged();

  // Emitted when client receives new data from server
  void dataReceived(int heartRate, int spO2, QVector<qreal> ecgData);

private slots:
  // Server slots
  void onNewConnection();
  void onClientDisconnected();

  // Client slots
  void onConnected();
  void onDisconnected();
  void onReadyRead();
  void onError(QAbstractSocket::SocketError error);

  // Reconnection timer
  void attemptReconnect();

private:
  void setStatusMessage(const QString &message);
  void setConnected(bool connected);
  void parseIncomingData(const QByteArray &data);
  QByteArray serializeData(int hr, int spO2, const QVector<qreal> &ecg);

  NetworkMode m_mode;
  QString m_serverAddress;
  int m_port;
  bool m_isConnected;
  QString m_statusMessage;
  int m_connectedClients;

  // Remote data (client mode)
  int m_remoteHeartRate;
  int m_remoteSpO2;
  QVector<qreal> m_remoteEcgData;

  // Network objects
  QTcpServer *m_server;
  QTcpSocket *m_clientSocket;
  QList<QTcpSocket *> m_clients; // Connected clients (server mode)

  // Reconnection
  QTimer *m_reconnectTimer;
  int m_reconnectAttempts;
  static const int MAX_RECONNECT_ATTEMPTS = 5;
  static const int DEFAULT_PORT = 7777;

  // Data buffer for partial packets
  QByteArray m_dataBuffer;
};

#endif // NETWORKMANAGER_H
