# 🏥 VitalView - Simulated Patient Monitor

[![Qt](https://img.shields.io/badge/Qt-6.x-41CD52?logo=qt)](https://www.qt.io/)
[![C++](https://img.shields.io/badge/C++-17-00599C?logo=cplusplus)](https://isocpp.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)](https://www.microsoft.com/windows)
[![License](https://img.shields.io/badge/License-Demo-lightgrey)]()

A real-time patient monitoring dashboard demonstrating C++/Qt/QML development skills for medical device software.

AI was used in development.

<img width="1402" height="825" alt="image" src="https://github.com/user-attachments/assets/6fea3f89-e193-440d-beca-330470b5e6c0" />


---

## ✨ Features

- **Real-time ECG Waveform** - Smooth 60 FPS animated electrocardiogram display
- **Vital Signs Monitoring** - Heart Rate (BPM) and Blood Oxygen (SpO2) tracking
- **Medical-Grade UI** - Dark theme designed for clinical environments
- **Status Alerts** - Visual indicators when values exceed normal ranges
- **TCP/IP Networking** ✅ - Server and Client modes for distributed monitoring
  - **Server Mode**: Broadcast vital signs to multiple connected clients
  - **Client Mode**: Receive and display vital signs from remote server
  - Automatic reconnection on connection loss
  - JSON-based protocol for data transmission

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────┐
│           QML/UI Layer                  │
│  Main.qml │ VitalCard.qml │ Canvas      │
├─────────────────────────────────────────┤
│          C++ Backend Layer              │
│      VitalSignSimulator (Qt Signals)    │
└─────────────────────────────────────────┘
```

| Component | Technology | Purpose |
|-----------|------------|---------|
| UI Layer | QML/Qt Quick | Modern declarative interface |
| Backend | C++17 | Signal generation & data processing |
| Graphics | Canvas API | Real-time waveform rendering |
| Build | CMake | Cross-platform build configuration |

---

## 📋 Requirements

### Development
- Qt 6.x (Core, Gui, Qml, Quick, Network)
- CMake 3.16+
- MinGW (G++ 13.x) or MSVC 2019+

### Runtime
- Windows 10/11 (64-bit)
- No additional dependencies (standalone package)

---

## 🚀 Quick Start

### Build from Source

```powershell
# Clone the repository
git clone <repository-url>
cd VitalView

# Create build directory
mkdir build && cd build

# Configure (adjust Qt path as needed)
cmake -G "MinGW Makefiles" -DCMAKE_PREFIX_PATH="C:/Qt/6.10.1/mingw_64" -DCMAKE_BUILD_TYPE=Debug ..

# Build
mingw32-make -j4

# Run
./VitalView.exe
```

### Create Release Package

```powershell
# Run the packaging script
.\build_scripts\package_release.bat

# Output: release/VitalView_v1.0.zip
```

---

## 📂 Project Structure

```
VitalView/
├── src/
│   ├── main.cpp                  # Application entry point
│   ├── backend/
│   │   ├── VitalSignSimulator.h  # C++ vital signs generator
│   │   └── VitalSignSimulator.cpp
│   └── ui/
│       ├── Main.qml              # Main dashboard UI
│       └── VitalCard.qml         # Vital sign card component
├── docs/
│   ├── SRS_Requirements.md       # Software Requirements Spec
│   ├── SDS_Architecture.md       # Software Design Spec
│   └── UserManual.md             # End-user documentation
├── build_scripts/
│   └── package_release.bat       # Release packaging script
├── CMakeLists.txt
└── README.md
```

---

## 📖 Documentation

This project includes documentation following **IEC 62304** medical device software practices:

| Document | Description |
|----------|-------------|
| [SRS - Requirements](docs/SRS_Requirements.md) | Functional and non-functional requirements |
| [SDS - Architecture](docs/SDS_Architecture.md) | System design and component specifications |
| [User Manual](docs/UserManual.md) | Installation and usage guide |

## ⚠️ Disclaimer

> **VitalView is a DEMONSTRATION PROJECT and is NOT a medical device.**
> 
> This software has not been validated for clinical use and must NEVER be used for actual patient monitoring or medical decision-making. It is intended solely to demonstrate software development skills.

## 📄 License

This project is created for portfolio/demonstration purposes.

---

*Built with ❤️ for the Nexstim Software Trainee application*
