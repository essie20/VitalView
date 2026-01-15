# VitalView User Manual

**Version:** 1.0  
**Date:** 2026-01-15  

---

## 1. Introduction

Welcome to **VitalView**, a simulated patient monitoring application. This software demonstrates real-time vital signs visualization in a medical-grade user interface.

> ⚠️ **IMPORTANT NOTICE**  
> VitalView is a **demonstration application** and is **NOT** a medical device.  
> It should **NEVER** be used for actual patient monitoring or clinical decision-making.

---

## 2. System Requirements

### 2.1 Hardware Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| Processor | Intel Core i3 / AMD Ryzen 3 | Intel Core i5 / AMD Ryzen 5 |
| RAM | 4 GB | 8 GB |
| Display | 1280 x 720 | 1920 x 1080 |
| Disk Space | 100 MB | 200 MB |

### 2.2 Software Requirements

- **Operating System:** Windows 10 or Windows 11 (64-bit)
- **Runtime:** No additional runtime required (standalone package)

---

## 3. Installation

### 3.1 Standard Installation

1. Download the `VitalView_v1.0.zip` package.
2. Extract the archive to your desired location (e.g., `C:\Program Files\VitalView`).
3. Run `VitalView.exe` to start the application.

### 3.2 Portable Installation

VitalView can run from any folder, including USB drives. Simply extract and run.

---

## 4. User Interface Overview

```
┌─────────────────────────────────────────────────────────────┐
│  ❤ VitalView              [MONITORING ●]     [▶ Start]     │
├───────────────────────────────────────┬─────────────────────┤
│                                       │  ❤ Heart Rate      │
│                                       │     72 BPM         │
│         ECG Waveform                  │  Normal: 60-100    │
│       (Real-time Graph)               ├─────────────────────┤
│                                       │  💧 SpO2           │
│    ~~~~/\~~~~~/\~~~~~                 │     98 %           │
│                                       │  Normal: 95-100    │
│                                       ├─────────────────────┤
│                                       │  Patient Info      │
│                                       │  ID: SIM-001       │
│                                       │  Mode: Standalone  │
└───────────────────────────────────────┴─────────────────────┘
```

### 4.1 Header Bar

| Element | Description |
|---------|-------------|
| **VitalView Logo** | Application identity |
| **Status Indicator** | Shows "MONITORING" (green) when active, "STOPPED" (red) when paused |
| **Start/Stop Button** | Controls simulation |

### 4.2 ECG Waveform Panel

The main display area shows a continuous ECG waveform trace:
- **Green line:** Current ECG signal
- **Grid background:** Helps visualize signal amplitude
- **Scan line:** Indicates the latest data point position

### 4.3 Vital Sign Cards

#### Heart Rate Card
- Displays current heart rate in BPM (beats per minute)
- **Normal range:** 60-100 BPM (configurable)
- Card pulses briefly when value updates
- Status indicator shows "NORMAL" or "ALERT"

#### SpO2 Card
- Displays blood oxygen saturation percentage
- **Normal range:** 95-100%
- Values below 95% trigger alert status

### 4.4 Patient Information Panel

Displays:
- **Patient ID:** Simulated patient identifier
- **Mode:** Current operation mode (Standalone/Remote)
- **Network:** Connection status

---

## 5. Operating Modes

### 5.1 Standalone Mode (Default)

In standalone mode, VitalView generates simulated vital signs locally:

1. Launch the application
2. Click **▶ Start** if simulation is not already running
3. Observe the animated ECG waveform and vital sign values

### 5.2 Remote Monitor Mode (Network)

*Note: This feature is planned for a future version.*

Remote mode allows VitalView to receive vital signs from another instance over TCP/IP:

1. On the **Server** computer: Run VitalView in standalone mode
2. On the **Client** computer: Open Settings → Network
3. Enter the server's IP address and port (default: 7777)
4. Click "Connect"

---

## 6. Configuration

### 6.1 Display Settings

*Future feature: Window size and theme customization*

### 6.2 Network Settings

*Future feature: IP address and port configuration*

---

## 7. Troubleshooting

### 7.1 Application Won't Start

| Symptom | Possible Cause | Solution |
|---------|----------------|----------|
| Missing DLL error | Incomplete installation | Re-extract the complete package |
| Black window | Graphics driver issue | Update graphics drivers |

### 7.2 Waveform Not Moving

| Symptom | Possible Cause | Solution |
|---------|----------------|----------|
| Flat line | Simulation stopped | Click ▶ Start button |
| Frozen display | Application hang | Close and restart |

### 7.3 Performance Issues

If the application runs slowly:
1. Close other graphics-intensive applications
2. Ensure your system meets minimum requirements
3. Check for Windows updates

---

## 8. Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `Space` | Start/Stop simulation (future) |
| `Esc` | Exit application |

---

## 9. Technical Support

This is a demonstration project. For questions about the implementation:

- **Source Code:** Available on request
- **Author:** Yeseo Kim
- **Email:** ryghl683@gmail.com

---

## 10. Regulatory Notice

VitalView is developed as a **portfolio demonstration project** to showcase:
- C++/Qt/QML development skills
- Medical device software documentation practices
- Understanding of regulatory requirements

This software:
- ❌ Is NOT certified as a medical device
- ❌ Has NOT undergone clinical validation
- ❌ Should NOT be used for patient care
- ✅ IS intended for educational and demonstration purposes only

---

## Appendix A: Glossary

| Term | Definition |
|------|------------|
| **BPM** | Beats Per Minute - heart rate measurement unit |
| **ECG** | Electrocardiogram - electrical activity of the heart |
| **SpO2** | Peripheral oxygen saturation |
| **TCP/IP** | Network protocol for data transmission |

---

*Document Version 1.0 | © 2026 VitalView Demo Project*
