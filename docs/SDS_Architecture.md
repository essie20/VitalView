# Software Design Specification (SDS)
## VitalView - Simulated Patient Monitor

**Document ID:** SDS-VV-001  
**Version:** 1.0  
**Date:** 2026-01-15  
**Author:** Yeseo Kim
**Status:** Draft  

---

## 1. Introduction

### 1.1 Purpose
This document describes the software architecture and detailed design of the VitalView patient monitoring simulation application.

### 1.2 Scope
This SDS covers the internal structure, component design, and data flow of VitalView version 1.0.

### 1.3 Related Documents
- SRS-VV-001: Software Requirements Specification

---

## 2. System Architecture

### 2.1 Architecture Overview

VitalView follows a **Model-View separation** architecture leveraging Qt's signal-slot mechanism for loose coupling between components.

```
┌─────────────────────────────────────────────────────────────┐
│                     QML/UI Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Main.qml   │  │ VitalCard.qml│  │ WaveformView │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                 │                 │               │
│         └─────────────────┼─────────────────┘               │
│                           │ Property Bindings               │
├───────────────────────────┼─────────────────────────────────┤
│                     C++ Backend Layer                       │
│  ┌────────────────────────┴────────────────────────┐       │
│  │              VitalSignSimulator                  │       │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐       │       │
│  │  │ ECG Gen  │  │ HR Gen   │  │ SpO2 Gen │       │       │
│  │  └──────────┘  └──────────┘  └──────────┘       │       │
│  └─────────────────────────────────────────────────┘       │
│                           │                                 │
│  ┌────────────────────────┴────────────────────────┐       │
│  │              NetworkManager ✅ IMPLEMENTED       │       │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐      │       │
│  │  │ TCPServer│  │ TCPClient│  │ JSON Ser │      │       │
│  │  └──────────┘  └──────────┘  └──────────┘      │       │
│  └─────────────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 Technology Stack

| Layer | Technology | Purpose |
|-------|------------|---------|
| UI | QML/Qt Quick | Declarative user interface |
| Graphics | Canvas (QML) | Real-time waveform rendering |
| Logic | C++17 | Core simulation and data processing |
| Framework | Qt 6.x | Cross-platform application framework |
| Network | Qt Network | TCP/IP connectivity |
| Build | CMake | Build system and dependency management |

---

## 3. Component Design

### 3.1 VitalSignSimulator (C++ Class)

**Purpose:** Generates simulated patient vital signs data.

**File Location:** `src/backend/VitalSignSimulator.h`, `VitalSignSimulator.cpp`

#### 3.1.1 Class Diagram

```
┌─────────────────────────────────────────┐
│         VitalSignSimulator              │
├─────────────────────────────────────────┤
│ - m_heartRate: int                      │
│ - m_heartRateTarget: int                │
│ - m_spO2: int                           │
│ - m_ecgData: QVector<qreal>             │
│ - m_isRunning: bool                     │
│ - m_timer: QTimer*                      │
│ - m_phase: qreal                        │
├─────────────────────────────────────────┤
│ + heartRate(): int                      │
│ + spO2(): int                           │
│ + ecgData(): QVector<qreal>             │
│ + isRunning(): bool                     │
│ + start(): void                         │
│ + stop(): void                          │
│ + setHeartRateTarget(bpm: int): void    │
├─────────────────────────────────────────┤
│ signals:                                │
│   heartRateChanged()                    │
│   spO2Changed()                         │
│   ecgDataChanged()                      │
│   isRunningChanged()                    │
├─────────────────────────────────────────┤
│ private:                                │
│   generateEcgPoint(phase: qreal): qreal │
│   addNoise(value, magnitude): qreal     │
│   updateVitals(): void                  │
└─────────────────────────────────────────┘
```

#### 3.1.2 ECG Waveform Generation Algorithm

The ECG waveform is approximated using a composite of sine functions:

```cpp
// Simplified ECG model
point = 0.15 * sin(phase)                    // P-wave (atrial depolarization)
      + 0.8 * spike(phase)                   // QRS complex (ventricular depolarization)
      + 0.25 * sin((phase - offset) * 2.5)   // T-wave (ventricular repolarization)
      + noise(0.03)                          // Baseline wander and electrical noise
```

**Rationale:** This simplified model provides visually representative waveforms for demonstration purposes without the complexity of a full physiological model.

#### 3.1.3 Update Timing

| Parameter | Update Interval | Rationale |
|-----------|-----------------|-----------|
| ECG Data | 16ms (60 FPS) | Smooth animation for waveform |
| Heart Rate | 2000ms | Realistic BPM variation rate |
| SpO2 | 3000ms | SpO2 typically stable |

### 3.2 QML Components

#### 3.2.1 Main.qml

**Purpose:** Primary application window and layout manager.

**Key Features:**
- Header bar with application branding and status
- ECG waveform display panel with Canvas-based rendering
- Vital sign cards grid
- Patient information panel

#### 3.2.2 VitalCard.qml

**Purpose:** Reusable component for displaying individual vital signs.

**Properties:**
| Property | Type | Description |
|----------|------|-------------|
| title | string | Display name of the vital sign |
| value | int | Current value |
| unit | string | Unit of measurement |
| icon | string | Emoji or icon character |
| accentColor | color | Primary display color |
| minValue | int | Lower bound of normal range |
| maxValue | int | Upper bound of normal range |

**Computed Properties:**
- `isNormal`: Derived from value vs. min/max range
- `statusColor`: Green if normal, red if abnormal

### 3.3 ECG Canvas Rendering

The ECG waveform is rendered using QML Canvas (HTML5 Canvas API):

```qml
Canvas {
    onPaint: {
        // 1. Clear background
        // 2. Draw grid lines
        // 3. Draw center baseline
        // 4. Draw waveform path
        // 5. Draw glow effect layer
    }
}
```

**Performance Consideration:** Canvas is repainted on every `ecgDataChanged` signal (~60 Hz). The implementation uses efficient path drawing rather than individual point rendering.

---

## 4. Data Flow

### 4.1 Simulation Data Flow

```
┌───────────────────┐
│   QTimer (16ms)   │
└─────────┬─────────┘
          │ timeout()
          ▼
┌───────────────────┐
│   updateVitals()  │
└─────────┬─────────┘
          │
    ┌─────┴─────┐
    ▼           ▼
┌───────┐  ┌────────┐
│ECG Gen│  │BPM/SpO2│
└───┬───┘  └────┬───┘
    │           │
    ▼           ▼
┌───────────────────┐
│  emit signals()   │
└─────────┬─────────┘
          │ Qt Signal/Slot
          ▼
┌───────────────────┐
│  QML Bindings     │
│  (auto-update UI) │
└───────────────────┘
```

### 3.4 NetworkManager (C++ Class) ✅ IMPLEMENTED

**Purpose:** Handles TCP/IP connectivity for distributed monitoring.

**File Location:** `src/backend/NetworkManager.h`, `NetworkManager.cpp`

#### 3.4.1 Class Diagram

```
┌─────────────────────────────────────────────┐
│              NetworkManager                 │
├─────────────────────────────────────────────┤
│ - m_mode: NetworkMode                       │
│ - m_serverAddress: QString                  │
│ - m_port: int                               │
│ - m_isConnected: bool                       │
│ - m_server: QTcpServer*                     │
│ - m_clientSocket: QTcpSocket*               │
│ - m_clients: QList<QTcpSocket*>             │
│ - m_remoteHeartRate: int                    │
│ - m_remoteSpO2: int                         │
│ - m_remoteEcgData: QVector<qreal>           │
├─────────────────────────────────────────────┤
│ + mode(): NetworkMode                       │
│ + setMode(mode: NetworkMode): void          │
│ + connectNetwork(): void                    │
│ + disconnectNetwork(): void                 │
│ + broadcastData(hr, spo2, ecg): void        │
│ + remoteHeartRate(): int                    │
│ + remoteSpO2(): int                         │
│ + remoteEcgData(): QVector<qreal>           │
├─────────────────────────────────────────────┤
│ enum NetworkMode:                           │
│   Standalone, Server, Client                │
├─────────────────────────────────────────────┤
│ signals:                                    │
│   modeChanged()                             │
│   isConnectedChanged()                      │
│   remoteDataChanged()                       │
│   dataReceived(hr, spo2, ecg)               │
└─────────────────────────────────────────────┘
```

#### 3.4.2 Network Protocol

**Transport:** TCP/IP (default port 7777)

**Packet Format:** JSON with newline delimiter

```json
{"hr": 72, "spo2": 98, "ecg": [0.1, 0.2, 0.3, ...]}
```

**Data Optimization:** Only the last 50 ECG points are transmitted per packet to reduce bandwidth while maintaining waveform continuity.

#### 3.4.3 Connection States

| Mode | Description | Server Actions | Client Actions |
|------|-------------|----------------|----------------|
| Standalone | Local only | N/A | N/A |
| Server | Broadcasting | Listen on port, accept clients, broadcast data | N/A |
| Client | Receiving | N/A | Connect to IP:Port, parse incoming data |

#### 3.4.4 Reconnection Logic

Client mode implements automatic reconnection:
- Maximum 5 reconnection attempts
- 3-second delay between attempts
- User notified of connection status throughout

### 3.5 NetworkPanel.qml

**Purpose:** User interface for network configuration.

**Features:**
- Mode selection (Standalone/Server/Client)
- IP address input (Client mode)
- Port configuration
- Connect/Disconnect button
- Connection status display
- Connected clients counter (Server mode)

---

## 4. Data Flow

### 4.1 Simulation Data Flow (unchanged)

```
┌───────────────────┐
│   QTimer (16ms)   │
└─────────┬─────────┘
          │ timeout()
          ▼
┌───────────────────┐
│   updateVitals()  │
└─────────┬─────────┘
          │
    ┌─────┴─────┐
    ▼           ▼
┌───────┐  ┌────────┐
│ECG Gen│  │BPM/SpO2│
└───┬───┘  └────┬───┘
    │           │
    ▼           ▼
┌───────────────────┐
│  emit signals()   │
└─────────┬─────────┘
          │ Qt Signal/Slot
          ▼
┌───────────────────┐
│  QML Bindings     │
│  (auto-update UI) │
└───────────────────┘
```

### 4.2 Network Data Flow ✅ IMPLEMENTED

```
┌──────────────────────────────────────────────────────────────┐
│                     SERVER INSTANCE                          │
│  ┌───────────────┐    ┌────────────────┐    ┌─────────────┐ │
│  │ VitalSign     │───►│ NetworkManager │───►│ QTcpServer  │ │
│  │ Simulator     │    │ (Server Mode)  │    │   :7777     │ │
│  └───────────────┘    └────────────────┘    └──────┬──────┘ │
└────────────────────────────────────────────────────│────────┘
                                                     │
                              TCP/IP JSON Packets    │
                            {"hr":72,"spo2":98,...}  │
                                                     ▼
┌────────────────────────────────────────────────────│────────┐
│                     CLIENT INSTANCE                │        │
│  ┌─────────────┐    ┌────────────────┐    ┌───────┴──────┐ │
│  │ QTcpSocket  │◄───│ NetworkManager │◄───│ remoteData   │ │
│  │             │    │ (Client Mode)  │    │ Properties   │ │
│  └─────────────┘    └───────┬────────┘    └──────────────┘ │
│                             │                               │
│                             ▼                               │
│                    ┌────────────────┐                       │
│                    │  QML Bindings  │                       │
│                    │ (display data) │                       │
│                    └────────────────┘                       │
└─────────────────────────────────────────────────────────────┘
```

---

## 5. File Structure

```
VitalView/
├── src/
│   ├── main.cpp                 # Application entry point
│   ├── qml.qrc                  # Qt resource file
│   ├── backend/
│   │   ├── VitalSignSimulator.h # C++ simulator header
│   │   ├── VitalSignSimulator.cpp
│   │   ├── NetworkManager.h     # TCP/IP networking header
│   │   └── NetworkManager.cpp   # Server/Client implementation
│   └── ui/
│       ├── Main.qml             # Main window UI
│       ├── VitalCard.qml        # Vital sign card component
│       └── NetworkPanel.qml     # Network configuration UI
├── docs/
│   ├── SRS_Requirements.md      # Requirements specification
│   ├── SDS_Architecture.md      # This document
│   └── UserManual.md            # End-user documentation
├── build_scripts/
│   └── package_release.bat      # Release packaging script
├── CMakeLists.txt               # Build configuration
└── README.md                    # Project overview
```

---

## 6. Build and Deployment

### 6.1 Build Requirements

- Qt 6.x (Core, Gui, Qml, Quick, Network modules)
- CMake 3.16+
- C++17 compatible compiler (MinGW or MSVC)

### 6.2 Build Commands

```bash
# Configure
cmake -G "MinGW Makefiles" -DCMAKE_PREFIX_PATH="C:/Qt/6.x/mingw_64" -DCMAKE_BUILD_TYPE=Release ..

# Build
mingw32-make -j4
```

### 6.3 Deployment

The `package_release.bat` script uses `windeployqt` to bundle all required Qt DLLs for standalone distribution.

---

## 7. Revision History

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 1.0 | 2026-01-15 | N. Niemonen | Initial release |
| 1.1 | 2026-01-15 | N. Niemonen | Added NetworkManager implementation |

---

*This document is part of the VitalView demonstration project.*
