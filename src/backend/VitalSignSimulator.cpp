#include "VitalSignSimulator.h"
#include <QRandomGenerator>
#include <QtMath>


VitalSignSimulator::VitalSignSimulator(QObject *parent)
    : QObject(parent), m_timer(new QTimer(this)), m_heartRate(72),
      m_heartRateTarget(72), m_spO2(98), m_isRunning(false), m_phase(0.0),
      m_tickCounter(0) {
  // Initialize ECG buffer with zeros
  m_ecgData.resize(ECG_BUFFER_SIZE);
  m_ecgData.fill(0.0);

  // Connect timer to update function
  connect(m_timer, &QTimer::timeout, this, &VitalSignSimulator::updateVitals);
}

VitalSignSimulator::~VitalSignSimulator() { stop(); }

void VitalSignSimulator::start() {
  if (!m_isRunning) {
    m_isRunning = true;
    // 60 FPS update rate for smooth waveform animation
    m_timer->start(16);
    emit isRunningChanged();
  }
}

void VitalSignSimulator::stop() {
  if (m_isRunning) {
    m_isRunning = false;
    m_timer->stop();
    emit isRunningChanged();
  }
}

void VitalSignSimulator::setHeartRateTarget(int bpm) {
  m_heartRateTarget = qBound(40, bpm, 180);
}

void VitalSignSimulator::updateVitals() {
  m_tickCounter++;

  // --- ECG Waveform Update ---
  // Shift buffer left and add new point
  for (int i = 0; i < ECG_BUFFER_SIZE - 1; ++i) {
    m_ecgData[i] = m_ecgData[i + 1];
  }

  // Calculate phase increment based on heart rate
  // Higher BPM = faster waveform
  qreal phaseIncrement = (m_heartRate / 60.0) * 0.15;
  m_phase += phaseIncrement;
  if (m_phase >= 2 * M_PI) {
    m_phase -= 2 * M_PI;
  }

  m_ecgData[ECG_BUFFER_SIZE - 1] = generateEcgPoint(m_phase);
  emit ecgDataChanged();

  // --- Heart Rate Update (every ~2 seconds) ---
  if (m_tickCounter % 120 == 0) {
    // Gradually move towards target with some variation
    int diff = m_heartRateTarget - m_heartRate;
    if (qAbs(diff) > 2) {
      m_heartRate += (diff > 0) ? 1 : -1;
    }
    // Add small random variation
    m_heartRate += QRandomGenerator::global()->bounded(-2, 3);
    m_heartRate = qBound(40, m_heartRate, 180);
    emit heartRateChanged();
  }

  // --- SpO2 Update (every ~3 seconds) ---
  if (m_tickCounter % 180 == 0) {
    // SpO2 typically stays stable with minor fluctuations
    m_spO2 += QRandomGenerator::global()->bounded(-1, 2);
    m_spO2 = qBound(85, m_spO2, 100);
    emit spO2Changed();
  }
}

qreal VitalSignSimulator::generateEcgPoint(qreal phase) {
  // Simplified ECG waveform approximation
  // Real ECG has P, QRS complex, and T waves
  // We simulate this with multiple sine components

  qreal point = 0.0;

  // Base rhythm (P wave equivalent)
  point += 0.15 * qSin(phase);

  // QRS Complex simulation (sharp spike)
  qreal qrsPhase = fmod(phase, 2 * M_PI);
  if (qrsPhase > 0.9 * M_PI && qrsPhase < 1.1 * M_PI) {
    // Sharp upward spike (R wave)
    qreal spike = qSin((qrsPhase - 0.9 * M_PI) * 5);
    point += 0.8 * spike * spike * spike; // Cube for sharper peak
  }

  // T wave (repolarization)
  if (qrsPhase > 1.3 * M_PI && qrsPhase < 1.7 * M_PI) {
    point += 0.25 * qSin((qrsPhase - 1.3 * M_PI) * 2.5);
  }

  // Add realistic noise
  point = addNoise(point, 0.03);

  return point;
}

qreal VitalSignSimulator::addNoise(qreal value, qreal magnitude) {
  qreal noise =
      (QRandomGenerator::global()->generateDouble() - 0.5) * 2.0 * magnitude;
  return value + noise;
}
