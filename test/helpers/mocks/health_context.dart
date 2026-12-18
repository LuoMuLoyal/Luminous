import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/health_context/domain/entities/write_inputs.dart';
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';
import 'package:luminous/features/medicine/domain/entities/risk/check.dart';
import 'package:luminous/features/medicine/domain/repositories/risk_check.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Builds an empty health context snapshot (optionally with
/// [currentMedicines]) for provider overrides in widget tests.
HealthContextSnapshot testHealthSnapshot({
  List<CurrentMedicineItem> currentMedicines = const [],
  List<CurrentMedicineItem> archivedMedicines = const [],
}) {
  return HealthContextSnapshot(
    summary: const HealthSummary(
      age: null,
      onboardingCompleted: false,
      activeAllergyCount: 0,
      conditionCount: 0,
      currentMedicineCount: 0,
      missingCoreProfileFields: [],
    ),
    profile: const HealthProfile(
      birthDate: null,
      sexAtBirth: null,
      heightCm: null,
      weightKg: null,
      activityLevel: null,
      dietaryPreferences: null,
      locale: null,
      timezone: null,
      unitSystem: null,
      onboardingCompletedAt: null,
      extras: {},
    ),
    allergies: [],
    conditions: [],
    currentMedicines: currentMedicines,
    archivedMedicines: archivedMedicines,
  );
}

/// Test-only in-memory [HealthContextRepository] that records the most recent
/// [createCurrentMedicine] input (mirrors the fake in `test/search/page_test.dart`).
class FakeHealthContextRepository implements HealthContextRepository {
  CurrentMedicineWriteInput? createdCurrentMedicine;

  /// When set, [createCurrentMedicine] suspends until the completer completes.
  /// Lets tests observe pre-create UI (e.g. the precheck-unavailable toast).
  Completer<void>? createGate;

  /// When true, [createCurrentMedicine] returns a snapshot that contains the
  /// newly created medicine, so the success toast can render.
  bool reflectCreatedMedicine = false;

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> fetchHealthContext() {
    // Mirror [createCurrentMedicine]: when the fake reflects created
    // medicines, fetches return a snapshot containing them — so snapshot
    // provider refreshes (e.g. the DataChangeBus re-fetch after an add) flip
    // scan/search surfaces into the「已加入」state in tests.
    final created = createdCurrentMedicine;
    if (reflectCreatedMedicine && created != null) {
      return TaskEither.right(
        testHealthSnapshot(currentMedicines: [_createdMedicineItem(created)]),
      );
    }
    return TaskEither.right(testHealthSnapshot());
  }

  CurrentMedicineItem _createdMedicineItem(CurrentMedicineWriteInput input) {
    return CurrentMedicineItem(
      id: 'created-medicine-1',
      source: input.source.name,
      sourceRefId: input.sourceRefId,
      displayName: input.displayName,
      strengthText: null,
      doseText: null,
      route: null,
      startedAt: null,
      endedAt: null,
      isCurrent: true,
      note: null,
      createdAt: '2026-08-16T00:00:00.000Z',
      updatedAt: '2026-08-16T00:00:00.000Z',
    );
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateProfile(
    HealthProfileUpdateInput input,
  ) => TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createAllergy(
    HealthAllergyWriteInput input,
  ) => TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateAllergy(
    String id,
    HealthAllergyUpdateInput input,
  ) => TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteAllergy(String id) =>
      TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCondition(
    HealthConditionWriteInput input,
  ) => TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCondition(
    String id,
    HealthConditionUpdateInput input,
  ) => TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCondition(String id) =>
      TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCurrentMedicine(
    CurrentMedicineWriteInput input,
  ) {
    return TaskEither(() async {
      final gate = createGate;
      if (gate != null) {
        await gate.future;
      }
      createdCurrentMedicine = input;
      if (reflectCreatedMedicine) {
        return Right(
          testHealthSnapshot(currentMedicines: [_createdMedicineItem(input)]),
        );
      }
      return Right(testHealthSnapshot());
    });
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCurrentMedicine(
    String id,
    CurrentMedicineUpdateInput input,
  ) => TaskEither.right(testHealthSnapshot());

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCurrentMedicine(
    String id,
  ) => TaskEither.right(testHealthSnapshot());
}

/// Test-only in-memory [MedicineRiskCheckRepository] with a configurable
/// [runPrecheck] result (mirrors the fake in `test/search/page_test.dart`).
class FakeMedicineRiskCheckRepository implements MedicineRiskCheckRepository {
  FakeMedicineRiskCheckRepository(this.result, {this.failPrecheck = false});

  final MedicineRiskCheckResult result;

  /// When true, [runPrecheck] returns a Left — simulating an unavailable
  /// pre-check.
  final bool failPrecheck;

  /// Records the most recent [runPrecheck] invocation arguments.
  ({String source, String sourceRefId})? lastPrecheck;

  @override
  TaskEither<LucentFailure, MedicineRiskCheckResult> runPrecheck({
    required String source,
    required String sourceRefId,
  }) {
    lastPrecheck = (source: source, sourceRefId: sourceRefId);
    if (failPrecheck) {
      return TaskEither.left(
        LucentFailure.unknown(message: 'precheck unavailable'),
      );
    }
    return TaskEither.right(result);
  }

  @override
  TaskEither<LucentFailure, MedicineRiskCheckRecords> getRecords() {
    return TaskEither.right(
      MedicineRiskCheckRecords(
        staticRecord: MedicineRiskCheckRecord(
          checkType: MedicineRiskCheckType.static_,
          result: result,
          riskScore: 0,
          riskLevel: result.overallRiskLevel,
          isStale: false,
          createdAt: DateTime(2026, 7, 27),
          updatedAt: DateTime(2026, 7, 27),
        ),
      ),
    );
  }

  @override
  TaskEither<LucentFailure, MedicineRiskCheckRecord> runCheck(
    MedicineRiskCheckType type,
  ) {
    return TaskEither.right(
      MedicineRiskCheckRecord(
        checkType: type,
        result: result,
        riskScore: 0,
        riskLevel: result.overallRiskLevel,
        isStale: false,
        createdAt: DateTime(2026, 7, 27),
        updatedAt: DateTime(2026, 7, 27),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A precheck result without findings or coverage issues: adding proceeds
/// without the confirm dialog.
const clearRiskCheckResult = MedicineRiskCheckResult(
  currentMedicineCount: 1,
  checkedMedicineCount: 1,
  findings: [],
  coverageIssues: [],
);
