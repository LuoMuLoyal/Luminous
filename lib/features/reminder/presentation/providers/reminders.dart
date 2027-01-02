import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/providers/session/auth_guarded.dart';
import 'package:luminous/core/providers/storage/preferences_store.dart';
import 'package:luminous/features/dose/presentation/providers/data_access.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/reminder/domain/entities/sound.dart';
import 'package:luminous/features/reminder/presentation/providers/data_access.dart';
import 'package:luminous/features/reminder/presentation/utils/format.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminders.g.dart';

/// Stable marker for「当前药品不在 health-context 快照里」。
///
/// 展示层据此选择 `medicineReminderNotFoundTitle` 文案；失败里不携带人类可读句子
/// （copy 归 ARB，见 `lib/core/errors/README.md`）。
const String kMedicineReminderNotFoundCode = 'medicine_reminder_not_found';

class MedicineReminderDetailData {
  const MedicineReminderDetailData({
    required this.medicine,
    required this.reminders,
    required this.todayLogs,
    required this.deliveryLogs,
  });

  final CurrentMedicineItem medicine;
  final List<MedicineReminderItem> reminders;
  final List<DoseLogItem> todayLogs;
  final List<ReminderDeliveryItem> deliveryLogs;
}

class MedicineReminderSoundController
    extends AsyncNotifier<MedicineReminderSoundPreference> {
  MedicineReminderLocalPreferences _prefs() =>
      MedicineReminderLocalPreferences(ref.read(kvStoreServiceProvider));

  @override
  Future<MedicineReminderSoundPreference> build() async {
    return _prefs().readSound();
  }

  Future<void> setSound(MedicineReminderSoundPreference preference) async {
    state = AsyncData(preference);
    await _prefs().writeSound(preference);
  }
}

class MedicineReminderTimeInput {
  const MedicineReminderTimeInput({required this.hour, required this.minute});

  final int hour;
  final int minute;

  String get label {
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static MedicineReminderTimeInput fromTimeOfDay(TimeOfDay value) {
    return MedicineReminderTimeInput(hour: value.hour, minute: value.minute);
  }
}

class MedicineReminderGroupWriteInput {
  const MedicineReminderGroupWriteInput({
    required this.currentMedicineId,
    required this.label,
    required this.times,
    required this.daysOfWeek,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.note,
  });

  final String currentMedicineId;
  final String? label;
  final List<MedicineReminderTimeInput> times;
  final List<int>? daysOfWeek;
  final String? startDate;
  final String? endDate;
  final bool isActive;
  final String? note;
}

class MedicineReminderFormState {
  const MedicineReminderFormState({
    this.isSaving = false,
    this.errorMessage,
    this.saved = false,
    this.deleted = false,
  });

  final bool isSaving;
  final String? errorMessage;
  final bool saved;
  final bool deleted;
}

@Riverpod(keepAlive: true)
Future<List<MedicineReminderItem>> medicineReminderList(Ref ref) {
  return authGuarded(
    ref: ref,
    fetch: () async {
      // Left 投影到 AsyncValue.error：widget 只消费 provider state。
      final result = await ref
          .watch(medicineReminderRemoteDataSourceProvider)
          .fetchAll()
          .run();
      return result.fold((failure) => throw failure, (items) => items);
    },
  );
}

@Riverpod(keepAlive: true)
Future<List<DoseLogItem>> medicineTodayDoseLogs(Ref ref) {
  return authGuarded(
    ref: ref,
    fetch: () async {
      final today = clock.now();
      final date =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      // Left 投影到 AsyncValue.error：widget 只消费 provider state。
      final result = await ref
          .watch(cachedDoseLogDataSourceProvider)
          .fetchForDate(date)
          .run();
      return result.fold((failure) => throw failure, (logs) => logs);
    },
  );
}

@Riverpod(keepAlive: true)
Future<List<ReminderDeliveryItem>> medicineReminderDeliveryLog(Ref ref) {
  return authGuarded(
    ref: ref,
    fetch: () async {
      // Left 投影到 AsyncValue.error：widget 只消费 provider state。
      final result = await ref
          .watch(medicineReminderRemoteDataSourceProvider)
          .fetchDeliveries(limit: 20)
          .run();
      return result.fold((failure) => throw failure, (items) => items);
    },
  );
}

@Riverpod(keepAlive: true)
Future<MedicineReminderDetailData> medicineReminderDetail(
  Ref ref,
  String currentMedicineId,
) async {
  final snapshot = await ref.watch(healthContextSnapshotProvider.future);
  final medicine = snapshot.currentMedicines
      .where((item) => item.id == currentMedicineId)
      .firstOrNull;
  if (medicine == null) {
    // 品牌名只进日志：`kind` 归 business，`code` 就是展示层判定
    // medicineReminderNotFoundTitle/Description 的稳定句柄
    // （`pages/reminder/detail.dart` 读 `failure.code`）。
    final failure = LucentFailure.business(
      code: kMedicineReminderNotFoundCode,
      message:
          'Medicine $currentMedicineId is not in the health-context '
          'snapshot.',
    );
    ref.read(talkerProvider).error('medicineReminderDetail: $failure');
    throw LucentFailureException(failure);
  }

  final reminders = await ref.watch(medicineReminderListProvider.future);
  final todayLogs = await ref.watch(medicineTodayDoseLogsProvider.future);
  final deliveryLogs = await ref.watch(
    medicineReminderDeliveryLogProvider.future,
  );
  final medicineReminders =
      reminders
          .where((item) => item.currentMedicineId == currentMedicineId)
          .toList()
        ..sort(compareReminderTime);
  final medicineLogs = todayLogs
      .where((item) => item.currentMedicineId == currentMedicineId)
      .toList(growable: false);
  final reminderIds = medicineReminders.map((item) => item.id).toSet();
  final medicineDeliveryLogs = deliveryLogs
      .where((item) {
        final reminderId = item.reminderId;
        return reminderId != null && reminderIds.contains(reminderId);
      })
      .toList(growable: false);

  return MedicineReminderDetailData(
    medicine: medicine,
    reminders: medicineReminders,
    todayLogs: medicineLogs,
    deliveryLogs: medicineDeliveryLogs,
  );
}

final medicineReminderSoundProvider =
    AsyncNotifierProvider<
      MedicineReminderSoundController,
      MedicineReminderSoundPreference
    >(MedicineReminderSoundController.new);

class MedicineReminderFormNotifier extends Notifier<MedicineReminderFormState> {
  @override
  MedicineReminderFormState build() => const MedicineReminderFormState();

  Future<bool> saveGroup({
    required List<MedicineReminderItem> existingReminders,
    required MedicineReminderGroupWriteInput input,
  }) async {
    state = const MedicineReminderFormState(isSaving: true);

    try {
      final dataSource = ref.read(medicineReminderRemoteDataSourceProvider);
      final existing = [...existingReminders]..sort(compareReminderTime);
      final times = [...input.times]
        ..sort((left, right) {
          final hour = left.hour.compareTo(right.hour);
          if (hour != 0) return hour;
          return left.minute.compareTo(right.minute);
        });

      final slots = <MedicineReminderSlotUpsertInput>[
        for (var index = 0; index < times.length; index += 1)
          MedicineReminderSlotUpsertInput(
            id: index < existing.length ? existing[index].id : null,
            scheduledHour: times[index].hour,
            scheduledMinute: times[index].minute,
          ),
      ];

      await dataSource
          .upsertGroup(
            MedicineReminderGroupUpsertInput(
              currentMedicineId: input.currentMedicineId,
              label: input.label,
              daysOfWeek: input.daysOfWeek,
              startDate: input.startDate,
              endDate: input.endDate,
              isActive: input.isActive,
              note: input.note,
              slots: slots,
            ),
          )
          .run()
          .then((result) => result.fold((failure) => throw failure, (_) {}));

      _invalidateReminderSurfaces();
      state = const MedicineReminderFormState(saved: true);
      return true;
    } catch (error) {
      ref
          .read(talkerProvider)
          .error('MedicineReminderFormNotifier.saveGroup: failed: $error');
      state = MedicineReminderFormState(
        errorMessage: userMessageFromError(error),
      );
      return false;
    }
  }

  Future<bool> deleteGroup(List<MedicineReminderItem> reminders) async {
    state = const MedicineReminderFormState(isSaving: true);

    try {
      final dataSource = ref.read(medicineReminderRemoteDataSourceProvider);
      for (final reminder in reminders) {
        await dataSource
            .delete(reminder.id)
            .run()
            .then((result) => result.fold((failure) => throw failure, (_) {}));
      }
      _invalidateReminderSurfaces();
      state = const MedicineReminderFormState(saved: true, deleted: true);
      return true;
    } catch (error) {
      ref
          .read(talkerProvider)
          .error('MedicineReminderFormNotifier.deleteGroup: failed: $error');
      state = MedicineReminderFormState(
        errorMessage: userMessageFromError(error),
      );
      return false;
    }
  }

  void _invalidateReminderSurfaces() {
    ref.invalidate(medicineReminderListProvider);
    ref.invalidate(medicineTodayDoseLogsProvider);
    ref.invalidate(medicineReminderDeliveryLogProvider);
    ref
        .read(dataChangeBusProvider.notifier)
        .emit(DataChangeTopic.medicineReminders);
  }
}

final medicineReminderFormProvider =
    NotifierProvider<MedicineReminderFormNotifier, MedicineReminderFormState>(
      MedicineReminderFormNotifier.new,
    );
