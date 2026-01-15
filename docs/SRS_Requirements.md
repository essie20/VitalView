# Software Requirements Specification (SRS)
## VitalView - Simulated Patient Monitor

**Document ID:** SRS-VV-001  
**Version:** 1.0  
**Date:** 2026-01-15  
**Author:** Yeseo Kim
**Status:** Draft  

---

## 1. Introduction

### 1.1 Purpose
This document specifies the software requirements for VitalView, a simulated patient monitoring application designed to demonstrate proficiency in medical device software development practices.

### 1.2 Scope
VitalView is a Windows desktop application that displays simulated vital signs in real-time. The system is intended for demonstration and educational purposes only and is **NOT** a medical device.

### 1.3 Definitions and Acronyms

| Term | Definition |
|------|------------|
| ECG | Electrocardiogram - graphical recording of cardiac electrical activity |
| SpO2 | Peripheral oxygen saturation measured by pulse oximetry |
| BPM | Beats Per Minute - unit for heart rate measurement |
| QML | Qt Modeling Language - declarative UI language |
| TCP/IP | Transmission Control Protocol/Internet Protocol |

### 1.4 References
- IEC 62304:2006+AMD1:2015 - Medical device software – Software life cycle processes
- ISO 14971:2019 - Medical devices – Application of risk management
- Qt 6 Documentation - https://doc.qt.io/qt-6/

---

## 2. Overall Description

### 2.1 Product Perspective
VitalView simulates a bedside patient monitor typically found in hospital ICU or operating room settings. It demonstrates:
- Real-time signal visualization
- Network connectivity for distributed monitoring
- Medical-grade user interface design principles

### 2.2 Product Functions
The system shall provide the following high-level functions:
1. Generate and display simulated ECG waveforms
2. Display heart rate (BPM) values
3. Display blood oxygen saturation (SpO2) values
4. Support standalone and networked operation modes
5. Provide visual alerts for out-of-range values

### 2.3 User Characteristics
Primary users are technical evaluators assessing software development capabilities for medical device development positions.

### 2.4 Constraints
- Platform: Windows 10/11 (64-bit)
- Runtime: Qt 6.x framework required for development
- Language: English only

---

## 3. Specific Requirements

### 3.1 Functional Requirements

#### 3.1.1 Vital Signs Display

| ID | Requirement | Priority | Verification |
|----|-------------|----------|--------------|
| **REQ-001** | The system shall display ECG waveforms with a minimum refresh rate of 60 Hz. | High | Test |
| **REQ-002** | The system shall display heart rate values in the range of 40-180 BPM. | High | Test |
| **REQ-003** | The system shall display SpO2 values in the range of 85-100%. | High | Test |
| **REQ-004** | The system shall update vital sign values at intervals not exceeding 3 seconds. | Medium | Test |
| **REQ-005** | The system shall provide visual indication when vital signs are outside normal ranges. | High | Inspection |

#### 3.1.2 Network Connectivity

| ID | Requirement | Priority | Status | Verification |
|----|-------------|----------|--------|--------------|
| **REQ-006** | The system shall support standalone operation without network connectivity. | High | ✅ Implemented | Test |
| **REQ-007** | The system shall support TCP/IP client mode to receive vital signs from a remote server. | High | ✅ Implemented | Test |
| **REQ-007b** | The system shall support TCP/IP server mode to broadcast vital signs to connected clients. | High | ✅ Implemented | Test |
| **REQ-008** | The system shall allow configuration of server IP address and port number. | High | ✅ Implemented | Test |
| **REQ-009** | The system shall indicate current network connection status. | High | ✅ Implemented | Inspection |
| **REQ-010** | The system shall display number of connected clients when operating in server mode. | Medium | ✅ Implemented | Inspection |
| **REQ-011** | The system shall attempt automatic reconnection when connection to server is lost. | Medium | ✅ Implemented | Test |

#### 3.1.3 User Interface

| ID | Requirement | Priority | Verification |
|----|-------------|----------|--------------|
| **REQ-010** | The system shall use a dark color scheme to reduce eye strain. | Medium | Inspection |
| **REQ-011** | The system shall display patient identification information. | Low | Inspection |
| **REQ-012** | The system shall provide start/stop controls for simulation. | High | Test |

### 3.2 Non-Functional Requirements

#### 3.2.1 Performance

| ID | Requirement | Priority | Verification |
|----|-------------|----------|--------------|
| **REQ-NFR-001** | The application shall start within 5 seconds on reference hardware. | Medium | Test |
| **REQ-NFR-002** | The application shall consume less than 200 MB of RAM during normal operation. | Low | Test |

#### 3.2.2 Reliability

| ID | Requirement | Priority | Verification |
|----|-------------|----------|--------------|
| **REQ-NFR-003** | The application shall operate continuously for at least 8 hours without degradation. | Low | Test |

#### 3.2.3 Portability

| ID | Requirement | Priority | Verification |
|----|-------------|----------|--------------|
| **REQ-NFR-004** | The application shall be deployable as a standalone executable with bundled dependencies. | High | Test |

---

## 4. Traceability

| Requirement | Design Section | Test Case |
|-------------|----------------|-----------|
| REQ-001 | SDS-3.1 ECG Visualization | TC-001 |
| REQ-002 | SDS-3.2 VitalSignSimulator | TC-002 |
| REQ-003 | SDS-3.2 VitalSignSimulator | TC-003 |
| REQ-005 | SDS-3.3 VitalCard Component | TC-005 |
| REQ-006 | SDS-3.4 Network Architecture | TC-006 |
| REQ-012 | SDS-3.1 Main Dashboard | TC-012 |

---

## 5. Revision History

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 1.0 | 2026-01-15 | N. Niemonen | Initial draft |

---

*This document is part of the VitalView demonstration project and follows ISO 62304 documentation practices.*
