import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';

/// Maps Lucent OpenAPI DTOs to domain entities.
class HealthContextMapper {
  HealthContextSnapshot fromDto(ContextResponse dto) {
    return HealthContextSnapshot(
      summary: _mapSummary(dto.summary),
      profile: _mapProfile(dto.profile),
      allergies: dto.allergies.map(_mapAllergy).toList(),
      conditions: dto.conditions.map(_mapCondition).toList(),
      currentMedicines: dto.currentMedicines.map(_mapCurrentMedicine).toList(),
      archivedMedicines: dto.archivedMedicines
          .map(_mapArchivedMedicine)
          .toList(),
    );
  }

  HealthSummary _mapSummary(ContextResponseSummary s) {
    return HealthSummary(
      age: s.age is int ? (s.age as int) : null,
      onboardingCompleted: s.onboardingCompleted,
      activeAllergyCount: s.activeAllergyCount.toInt(),
      conditionCount: s.conditionCount.toInt(),
      currentMedicineCount: s.currentMedicineCount.toInt(),
      missingCoreProfileFields: s.missingCoreProfileFields,
    );
  }

  HealthProfile _mapProfile(ContextResponseProfile p) {
    return HealthProfile(
      birthDate: p.birthDate?.toString(),
      sexAtBirth: p.sexAtBirth?.name,
      heightCm: p.heightCm is num ? (p.heightCm as num).toDouble() : null,
      weightKg: p.weightKg is num ? (p.weightKg as num).toDouble() : null,
      activityLevel: p.activityLevel?.name,
      dietaryPreferences: p.dietaryPreferences,
      locale: p.locale?.toString(),
      timezone: p.timezone?.toString(),
      unitSystem: p.unitSystem?.name,
      onboardingCompletedAt: p.onboardingCompletedAt?.toString(),
      // Wire `extras` is a free-form JSON object (Object?); only a Map is
      // meaningful, anything else (absent/null/malformed) maps to {}.
      extras: p.extras is Map
          ? Map<String, dynamic>.from(p.extras as Map)
          : const {},
    );
  }

  AllergyItem _mapAllergy(ContextResponseAllergies a) {
    return AllergyItem(
      id: a.id,
      kind: a.kind.name,
      label: a.label,
      reaction: a.reaction?.toString(),
      severity: a.severity?.name,
      isActive: a.isActive,
      note: a.note?.toString(),
      createdAt: a.createdAt,
      updatedAt: a.updatedAt,
    );
  }

  ConditionItem _mapCondition(ContextResponseConditions c) {
    return ConditionItem(
      id: c.id,
      label: c.label,
      status: c.status.name,
      diagnosedAt: c.diagnosedAt?.toString(),
      resolvedAt: c.resolvedAt?.toString(),
      note: c.note?.toString(),
      createdAt: c.createdAt,
      updatedAt: c.updatedAt,
    );
  }

  CurrentMedicineItem _mapCurrentMedicine(ContextResponseCurrentMedicines m) {
    return CurrentMedicineItem(
      id: m.id,
      source: m.source_.value,
      sourceRefId: m.sourceRefId?.toString(),
      displayName: m.displayName,
      strengthText: m.strengthText?.toString(),
      doseText: m.doseText?.toString(),
      route: m.route?.toString(),
      startedAt: m.startedAt?.toString(),
      endedAt: m.endedAt?.toString(),
      isCurrent: m.isCurrent,
      note: m.note?.toString(),
      createdAt: m.createdAt,
      updatedAt: m.updatedAt,
    );
  }

  CurrentMedicineItem _mapArchivedMedicine(ContextResponseArchivedMedicines m) {
    return CurrentMedicineItem(
      id: m.id,
      source: m.source_.value,
      sourceRefId: m.sourceRefId?.toString(),
      displayName: m.displayName,
      strengthText: m.strengthText?.toString(),
      doseText: m.doseText?.toString(),
      route: m.route?.toString(),
      startedAt: m.startedAt?.toString(),
      endedAt: m.endedAt?.toString(),
      isCurrent: m.isCurrent,
      note: m.note?.toString(),
      createdAt: m.createdAt,
      updatedAt: m.updatedAt,
    );
  }
}
