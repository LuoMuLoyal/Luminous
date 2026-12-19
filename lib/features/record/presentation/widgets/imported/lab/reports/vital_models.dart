// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Sources: lib/domain/entities/vital_measurement.dart,
//          lib/domain/entities/reference_range.dart,
//          lib/domain/entities/vital_reference_defaults.dart
// Commit: 146409e
// (https://github.com/mandarnilange/health_tracker_reports/commit/146409e)
// Copyright (c) 2025 Mandar Nilange
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: Equatable dependency dropped in favour of plain
// value equality; no behavioural changes.
library;

/// Represents the reference range (normal range) for a biomarker value.
class ReferenceRange {
  const ReferenceRange({required this.min, required this.max});

  /// The minimum acceptable value for the biomarker.
  final double min;

  /// The maximum acceptable value for the biomarker.
  final double max;

  /// Checks if [value] is outside the reference range (inclusive bounds).
  bool isOutOfRange(double value) => value < min || value > max;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReferenceRange && min == other.min && max == other.max;

  @override
  int get hashCode => Object.hash(min, max);
}

/// Represents an individual vital sign measurement taken at a point in time.
class VitalMeasurement {
  const VitalMeasurement({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.status,
    this.referenceRange,
  });

  /// Unique identifier for this vital measurement.
  final String id;

  /// The type of vital sign being measured.
  final VitalType type;

  /// The measured value.
  final double value;

  /// The unit of measurement (e.g. 'mmHg', 'bpm', '%').
  final String unit;

  /// The status of the measurement (normal, warning, or critical).
  final VitalStatus status;

  /// Optional reference range for this vital measurement.
  final ReferenceRange? referenceRange;

  /// Whether the status is not normal (warning or critical).
  bool get isOutOfRange => status != VitalStatus.normal;

  /// Copy with replaced fields.
  VitalMeasurement copyWith({
    String? id,
    VitalType? type,
    double? value,
    String? unit,
    VitalStatus? status,
    ReferenceRange? referenceRange,
  }) {
    return VitalMeasurement(
      id: id ?? this.id,
      type: type ?? this.type,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      referenceRange: referenceRange ?? this.referenceRange,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VitalMeasurement &&
          id == other.id &&
          type == other.type &&
          value == other.value &&
          unit == other.unit &&
          status == other.status &&
          referenceRange == other.referenceRange;

  @override
  int get hashCode =>
      Object.hash(id, type, value, unit, status, referenceRange);
}

/// The different types of vital signs that can be measured.
enum VitalType {
  /// Systolic blood pressure (upper number in BP reading).
  bloodPressureSystolic,

  /// Diastolic blood pressure (lower number in BP reading).
  bloodPressureDiastolic,

  /// Blood oxygen saturation level (SpO2).
  oxygenSaturation,

  /// Heart rate in beats per minute.
  heartRate,

  /// Body temperature.
  bodyTemperature,

  /// Body weight.
  weight,

  /// Blood glucose level.
  bloodGlucose,

  /// Hours of sleep.
  sleepHours,

  /// Whether medication was taken (boolean represented as 0 or 1).
  medicationAdherence,

  /// Respiratory rate in breaths per minute.
  respiratoryRate,

  /// Self-assessed energy level on a 1-10 scale.
  energyLevel,
}

/// Status of a vital measurement relative to its reference range.
enum VitalStatus {
  /// Within the normal reference range.
  normal,

  /// Slightly outside the reference range.
  warning,

  /// Significantly outside the reference range.
  critical,
}

/// Display-related properties for [VitalType].
extension VitalTypeExtension on VitalType {
  /// Human-readable display name for the vital type.
  String get displayName {
    switch (this) {
      case VitalType.bloodPressureSystolic:
        return 'BP Systolic';
      case VitalType.bloodPressureDiastolic:
        return 'BP Diastolic';
      case VitalType.oxygenSaturation:
        return 'SpO2';
      case VitalType.heartRate:
        return 'Heart Rate';
      case VitalType.bodyTemperature:
        return 'Temperature';
      case VitalType.weight:
        return 'Weight';
      case VitalType.bloodGlucose:
        return 'Blood Glucose';
      case VitalType.sleepHours:
        return 'Sleep';
      case VitalType.medicationAdherence:
        return 'Medication';
      case VitalType.respiratoryRate:
        return 'Respiratory Rate';
      case VitalType.energyLevel:
        return 'Energy Level';
    }
  }

  /// Emoji icon representing this vital type.
  String get icon {
    switch (this) {
      case VitalType.bloodPressureSystolic:
      case VitalType.bloodPressureDiastolic:
        return '🩺';
      case VitalType.oxygenSaturation:
      case VitalType.respiratoryRate:
        return '🫁';
      case VitalType.heartRate:
        return '❤️';
      case VitalType.bodyTemperature:
        return '🌡️';
      case VitalType.weight:
        return '⚖️';
      case VitalType.bloodGlucose:
        return '🩸';
      case VitalType.sleepHours:
        return '😴';
      case VitalType.medicationAdherence:
        return '💊';
      case VitalType.energyLevel:
        return '⚡';
    }
  }

  /// Whether this vital type should be visible by default in the UI.
  bool get isDefaultVisible {
    return this == VitalType.bloodPressureSystolic ||
        this == VitalType.bloodPressureDiastolic ||
        this == VitalType.oxygenSaturation ||
        this == VitalType.heartRate;
  }
}

/// Default reference ranges and units for vital sign measurements.
class VitalReferenceDefaults {
  VitalReferenceDefaults._();

  /// Default medical reference range for the given [type], or null when the
  /// vital has no standard range (weight, sleep, adherence, energy).
  static ReferenceRange? getDefault(VitalType type) {
    switch (type) {
      case VitalType.bloodPressureSystolic:
        return const ReferenceRange(min: 90, max: 120);
      case VitalType.bloodPressureDiastolic:
        return const ReferenceRange(min: 60, max: 80);
      case VitalType.oxygenSaturation:
        return const ReferenceRange(min: 95, max: 100);
      case VitalType.heartRate:
        return const ReferenceRange(min: 60, max: 100);
      case VitalType.bodyTemperature:
        return const ReferenceRange(min: 97.0, max: 99.0);
      case VitalType.bloodGlucose:
        return const ReferenceRange(min: 70, max: 100);
      case VitalType.respiratoryRate:
        return const ReferenceRange(min: 12, max: 20);
      case VitalType.weight:
      case VitalType.sleepHours:
      case VitalType.medicationAdherence:
      case VitalType.energyLevel:
        return null;
    }
  }

  /// Standard unit of measurement for the given vital [type].
  static String getUnit(VitalType type) {
    switch (type) {
      case VitalType.bloodPressureSystolic:
      case VitalType.bloodPressureDiastolic:
        return 'mmHg';
      case VitalType.oxygenSaturation:
        return '%';
      case VitalType.heartRate:
        return 'bpm';
      case VitalType.bodyTemperature:
        return '°F';
      case VitalType.weight:
        return 'lbs';
      case VitalType.bloodGlucose:
        return 'mg/dL';
      case VitalType.sleepHours:
        return 'hours';
      case VitalType.medicationAdherence:
        return '';
      case VitalType.respiratoryRate:
        return 'breaths/min';
      case VitalType.energyLevel:
        return '/10';
    }
  }

  /// Calculates the status of a vital measurement based on its [value] and
  /// the reference range for its [type].
  ///
  /// Warning when deviation is ≤ 20%; critical when > 20%; normal when in
  /// range or when no reference range exists for the vital type.
  static VitalStatus calculateStatus(VitalType type, double value) {
    final range = getDefault(type);
    if (range == null) return VitalStatus.normal;

    if (value < range.min || value > range.max) {
      final deviation = value < range.min
          ? (range.min - value) / range.min
          : (value - range.max) / range.max;
      return deviation > 0.2 ? VitalStatus.critical : VitalStatus.warning;
    }

    return VitalStatus.normal;
  }
}
