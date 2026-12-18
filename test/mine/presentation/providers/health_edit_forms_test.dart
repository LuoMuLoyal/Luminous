import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/health_context/domain/entities/write_inputs.dart';
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';
import 'package:luminous/features/mine/presentation/providers/health_edit_forms.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../../../helpers/kv_test_store.dart';

/// A fake [HealthContextRepository] that returns a fixed snapshot for all
/// write methods, or a Left if [throwOnNext] is set.
class _FakeHealthContextRepository implements HealthContextRepository {
  _FakeHealthContextRepository(this._snapshot);

  final HealthContextSnapshot _snapshot;
  Object? throwOnNext;
  int callCount = 0;
  String? lastMethodCalled;
  CurrentMedicineUpdateInput? lastMedicineUpdate;
  List<String> deleteCallIds = [];

  /// Consumes [throwOnNext] and turns it into a Left failure.
  LucentFailure? _consumeThrowOnNext() {
    final e = throwOnNext;
    if (e == null) return null;
    throwOnNext = null;
    return LucentFailure.unknown(message: e.toString(), cause: e);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> fetchHealthContext() =>
      TaskEither.right(_snapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateProfile(
    HealthProfileUpdateInput input,
  ) {
    lastMethodCalled = 'updateProfile';
    callCount++;
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createAllergy(
    HealthAllergyWriteInput input,
  ) {
    lastMethodCalled = 'createAllergy';
    callCount++;
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateAllergy(
    String id,
    HealthAllergyUpdateInput input,
  ) {
    lastMethodCalled = 'updateAllergy';
    callCount++;
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteAllergy(String id) {
    lastMethodCalled = 'deleteAllergy';
    callCount++;
    deleteCallIds.add(id);
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCondition(
    HealthConditionWriteInput input,
  ) {
    lastMethodCalled = 'createCondition';
    callCount++;
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCondition(
    String id,
    HealthConditionUpdateInput input,
  ) {
    lastMethodCalled = 'updateCondition';
    callCount++;
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCondition(String id) {
    lastMethodCalled = 'deleteCondition';
    callCount++;
    deleteCallIds.add(id);
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCurrentMedicine(
    CurrentMedicineWriteInput input,
  ) {
    lastMethodCalled = 'createCurrentMedicine';
    callCount++;
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCurrentMedicine(
    String id,
    CurrentMedicineUpdateInput input,
  ) {
    lastMethodCalled = 'updateCurrentMedicine';
    lastMedicineUpdate = input;
    callCount++;
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCurrentMedicine(
    String id,
  ) {
    lastMethodCalled = 'deleteCurrentMedicine';
    callCount++;
    deleteCallIds.add(id);
    final failure = _consumeThrowOnNext();
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.right(_snapshot);
  }
}

HealthContextSnapshot _testSnapshot() => const HealthContextSnapshot(
  summary: HealthSummary(
    age: 25,
    onboardingCompleted: true,
    activeAllergyCount: 1,
    conditionCount: 0,
    currentMedicineCount: 1,
    missingCoreProfileFields: [],
  ),
  profile: HealthProfile(
    birthDate: '2000-01-01',
    sexAtBirth: null,
    heightCm: 170.0,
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
  currentMedicines: [],
);

void main() {
  setUp(() {
    KvTestStore.install();
  });

  late _FakeHealthContextRepository fakeRepo;

  ProviderContainer buildContainer() {
    final c = ProviderContainer(
      overrides: [healthContextRepositoryProvider.overrideWithValue(fakeRepo)],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    fakeRepo = _FakeHealthContextRepository(_testSnapshot());
  });

  group('HealthProfileFormNotifier', () {
    test('initial state is idle', () {
      final c = buildContainer();
      final state = c.read(healthProfileFormProvider);
      expect(state.isSaving, isFalse);
      expect(state.error, isNull);
      expect(state.saved, isFalse);
    });

    test('save succeeds and sets saved state', () async {
      final c = buildContainer();
      final saved = await c
          .read(healthProfileFormProvider.notifier)
          .save(const HealthProfileUpdateInput());

      expect(saved, isTrue);
      final state = c.read(healthProfileFormProvider);
      expect(state.isSaving, isFalse);
      expect(state.saved, isTrue);
      expect(state.error, isNull);
      expect(fakeRepo.lastMethodCalled, 'updateProfile');
    });

    test('save failure stores the mapped failure object', () async {
      fakeRepo.throwOnNext = Exception('Update failed');

      final c = buildContainer();
      final saved = await c
          .read(healthProfileFormProvider.notifier)
          .save(const HealthProfileUpdateInput());

      // 返回值必须为 false——调用方据此决定是否提示「已保存」。
      expect(saved, isFalse);
      final state = c.read(healthProfileFormProvider);
      expect(state.isSaving, isFalse);
      expect(state.saved, isFalse);
      expect(state.error, isA<LucentFailure>());
    });
  });

  group('AllergyFormNotifier', () {
    test('create allergy succeeds and sets saved state', () async {
      const input = HealthAllergyWriteInput(
        kind: HealthAllergyKind.drug,
        label: 'Penicillin',
      );

      final c = buildContainer();
      await c.read(allergyFormProvider.notifier).save(create: input);

      final state = c.read(allergyFormProvider);
      expect(state.saved, isTrue);
      expect(state.error, isNull);
      expect(fakeRepo.lastMethodCalled, 'createAllergy');
    });

    test('update allergy succeeds when id and update are provided', () async {
      const update = HealthAllergyUpdateInput(label: 'Updated');

      final c = buildContainer();
      await c
          .read(allergyFormProvider.notifier)
          .save(
            create: const HealthAllergyWriteInput(
              kind: HealthAllergyKind.drug,
              label: 'temp',
            ),
            id: 'a1',
            update: update,
          );

      final state = c.read(allergyFormProvider);
      expect(state.saved, isTrue);
      expect(fakeRepo.lastMethodCalled, 'updateAllergy');
    });

    test('delete allergy succeeds and sets saved state', () async {
      final c = buildContainer();
      await c.read(allergyFormProvider.notifier).delete('a1');

      final state = c.read(allergyFormProvider);
      expect(state.saved, isTrue);
      expect(state.error, isNull);
      expect(fakeRepo.deleteCallIds, ['a1']);
    });

    test('delete allergy failure stores the mapped failure object', () async {
      fakeRepo.throwOnNext = Exception('Delete failed');

      final c = buildContainer();
      await c.read(allergyFormProvider.notifier).delete('a1');

      final state = c.read(allergyFormProvider);
      expect(state.saved, isFalse);
      expect(state.error, isA<LucentFailure>());
    });
  });

  group('ConditionFormNotifier', () {
    test('create condition succeeds', () async {
      const input = HealthConditionWriteInput(label: 'Hypertension');

      final c = buildContainer();
      await c.read(conditionFormProvider.notifier).save(create: input);

      expect(c.read(conditionFormProvider).saved, isTrue);
      expect(fakeRepo.lastMethodCalled, 'createCondition');
    });

    test('update condition succeeds when id and update are provided', () async {
      const update = HealthConditionUpdateInput(label: 'Updated');

      final c = buildContainer();
      await c
          .read(conditionFormProvider.notifier)
          .save(
            create: const HealthConditionWriteInput(label: 'temp'),
            id: 'c1',
            update: update,
          );

      expect(c.read(conditionFormProvider).saved, isTrue);
      expect(fakeRepo.lastMethodCalled, 'updateCondition');
    });

    test('delete condition succeeds', () async {
      final c = buildContainer();
      await c.read(conditionFormProvider.notifier).delete('c1');

      expect(c.read(conditionFormProvider).saved, isTrue);
      expect(fakeRepo.deleteCallIds, ['c1']);
    });

    test('delete condition failure stores the mapped failure object', () async {
      fakeRepo.throwOnNext = Exception('Delete failed');

      final c = buildContainer();
      await c.read(conditionFormProvider.notifier).delete('c1');

      final state = c.read(conditionFormProvider);
      expect(state.saved, isFalse);
      expect(state.error, isA<LucentFailure>());
    });
  });

  group('CurrentMedicineFormNotifier', () {
    test('create current medicine succeeds', () async {
      const input = CurrentMedicineWriteInput(
        source: HealthMedicineSource.manual,
        displayName: 'Aspirin',
      );

      final c = buildContainer();
      await c.read(currentMedicineFormProvider.notifier).save(create: input);

      expect(c.read(currentMedicineFormProvider).saved, isTrue);
      expect(fakeRepo.lastMethodCalled, 'createCurrentMedicine');
    });

    test(
      'update current medicine succeeds when id and update are provided',
      () async {
        const update = CurrentMedicineUpdateInput(displayName: 'Updated');

        final c = buildContainer();
        await c
            .read(currentMedicineFormProvider.notifier)
            .save(
              create: const CurrentMedicineWriteInput(
                source: HealthMedicineSource.manual,
                displayName: 'temp',
              ),
              id: 'm1',
              update: update,
            );

        expect(c.read(currentMedicineFormProvider).saved, isTrue);
        expect(fakeRepo.lastMethodCalled, 'updateCurrentMedicine');
      },
    );

    test('delete current medicine succeeds', () async {
      final c = buildContainer();
      await c.read(currentMedicineFormProvider.notifier).delete('m1');

      expect(c.read(currentMedicineFormProvider).saved, isTrue);
      expect(fakeRepo.deleteCallIds, ['m1']);
    });

    test('restore current medicine re-enables and clears endedAt', () async {
      final c = buildContainer();
      await c.read(currentMedicineFormProvider.notifier).restore('m1');

      final state = c.read(currentMedicineFormProvider);
      expect(state.saved, isTrue);
      expect(state.restored, isTrue);
      expect(fakeRepo.lastMethodCalled, 'updateCurrentMedicine');
      expect(fakeRepo.lastMedicineUpdate?.isCurrent, isTrue);
      expect(fakeRepo.lastMedicineUpdate?.endedAt, isNull);
    });

    test(
      'restore current medicine failure stores the failure object',
      () async {
        fakeRepo.throwOnNext = Exception('Restore failed');
        final c = buildContainer();
        await c.read(currentMedicineFormProvider.notifier).restore('m1');

        final state = c.read(currentMedicineFormProvider);
        expect(state.saved, isFalse);
        expect(state.restored, isFalse);
        expect(state.error, isA<LucentFailure>());
      },
    );

    test(
      'create current medicine failure stores the mapped failure object',
      () async {
        fakeRepo.throwOnNext = Exception('Create failed');

        final c = buildContainer();
        await c
            .read(currentMedicineFormProvider.notifier)
            .save(
              create: const CurrentMedicineWriteInput(
                source: HealthMedicineSource.manual,
                displayName: 'Aspirin',
              ),
            );

        final state = c.read(currentMedicineFormProvider);
        expect(state.saved, isFalse);
        expect(state.error, isA<LucentFailure>());
      },
    );

    test(
      'delete current medicine failure stores the mapped failure object',
      () async {
        fakeRepo.throwOnNext = Exception('Delete failed');

        final c = buildContainer();
        await c.read(currentMedicineFormProvider.notifier).delete('m1');

        final state = c.read(currentMedicineFormProvider);
        expect(state.saved, isFalse);
        expect(state.error, isA<LucentFailure>());
      },
    );
  });

  group('Form state transitions', () {
    test('HealthProfileForm transitions through isSaving during save', () async {
      final c = buildContainer();
      final saveFuture = c
          .read(healthProfileFormProvider.notifier)
          .save(const HealthProfileUpdateInput());

      // While saving, isSaving should be true
      expect(c.read(healthProfileFormProvider).isSaving, isTrue);

      await saveFuture;

      // After save completes, isSaving should be false and saved should be true
      final state = c.read(healthProfileFormProvider);
      expect(state.isSaving, isFalse);
      expect(state.saved, isTrue);
    });
  });
}
