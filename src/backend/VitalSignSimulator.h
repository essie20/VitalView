#ifndef VITALSIGNSIMULATOR_H
#define VITALSIGNSIMULATOR_H

#include <QObject>
#include <QTimer>
#include <QVector>
#include <QtQml/qqmlregistration.h>

/**
 * @brief VitalSignSimulator - Generates simulated patient vital signs
 *
 * This class simulates medical vital signs data including:
 * - ECG waveform (simplified sine wave with noise)
 * - Heart Rate (BPM)
 * - Blood Oxygen Saturation (SpO2%)
 *
 * Designed to demonstrate Qt/C++ backend integration with QML frontend
 * for the Nexstim Software Trainee application.
 */
class VitalSignSimulator : public QObject {
  Q_OBJECT
  QML_ELEMENT

  // Properties exposed to QML
  Q_PROPERTY(int heartRate READ heartRate NOTIFY heartRateChanged)
  Q_PROPERTY(int spO2 READ spO2 NOTIFY spO2Changed)
  Q_PROPERTY(QVector<qreal> ecgData READ ecgData NOTIFY ecgDataChanged)
  Q_PROPERTY(bool isRunning READ isRunning NOTIFY isRunningChanged)

public:
  explicit VitalSignSimulator(QObject *parent = nullptr);
  ~VitalSignSimulator() override;

  // Getters for properties
  int heartRate() const { return m_heartRate; }
  int spO2() const { return m_spO2; }
  QVector<qreal> ecgData() const { return m_ecgData; }
  bool isRunning() const { return m_isRunning; }

public slots:
  /**
   * @brief start - Begin generating simulated vital signs
   */
  void start();

  /**
   * @brief stop - Stop generating vital signs
   */
  void stop();

  /**
   * @brief setHeartRateTarget - Set target heart rate for simulation
   * @param bpm - Target BPM (40-180 range)
   */
  void setHeartRateTarget(int bpm);

signals:
  void heartRateChanged();
  void spO2Changed();
  void ecgDataChanged();
  void isRunningChanged();

private slots:
  void updateVitals();

private:
  // Generate realistic ECG-like waveform point
  qreal generateEcgPoint(qreal phase);

  // Add physiological noise to values
  qreal addNoise(qreal value, qreal magnitude);

  QTimer *m_timer;
  int m_heartRate;
  int m_heartRateTarget;
  int m_spO2;
  QVector<qreal> m_ecgData;
  bool m_isRunning;

  // Simulation state
  qreal m_phase;                          // Current waveform phase
  int m_tickCounter;                      // For varying heart rate slowly
  static const int ECG_BUFFER_SIZE = 200; // Number of points in waveform
};

#endif // VITALSIGNSIMULATOR_H
