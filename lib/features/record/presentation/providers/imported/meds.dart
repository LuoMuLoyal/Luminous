import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'meds.g.dart';

/// Stock rows for blister strip and taper discovery.
@riverpod
Future<MedStockListData> importedMedStock(Ref ref) async {
  final result = await ref.watch(medsRepositoryProvider).listStock().run();
  return result.fold((failure) => throw failure, (data) => data);
}

/// Taper plan for one medicine.
@riverpod
Future<TaperData> importedMedTaper(Ref ref, String medId) async {
  final result = await ref.watch(medsRepositoryProvider).getTaper(medId).run();
  return result.fold((failure) => throw failure, (data) => data);
}

/// First medicine in stock with a configured taper, or null when none exists.
@riverpod
Future<TaperData?> importedFirstTaper(Ref ref) async {
  final stock = await ref.watch(importedMedStockProvider.future);
  for (final item in stock.items.take(10)) {
    try {
      final taper = await ref.read(importedMedTaperProvider(item.medId).future);
      if (taper.phases.isNotEmpty) return taper;
    } catch (_) {
      // A single medicine's taper lookup failure must not hide the rest.
      continue;
    }
  }
  return null;
}

/// Monthly dose history for the selected `YYYY-MM` month.
@riverpod
Future<DoseHistoryData> importedDoseHistory(Ref ref, DateTime month) async {
  final result = await ref
      .watch(medsRepositoryProvider)
      .getDoseHistory(month)
      .run();
  return result.fold((failure) => throw failure, (data) => data);
}
