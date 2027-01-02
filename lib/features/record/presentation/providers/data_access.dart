/// record feature 展示层的数据接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/domain/repositories/record.dart';

export 'package:luminous/app/composition/record/record_access.dart';
export 'package:luminous/app/composition/record/symptom_catalog.dart'
    show symptomCatalogProvider;
export 'package:luminous/app/composition/record/water_target.dart';
export 'package:luminous/features/record/data/datasources/quick_entry_preferences.dart'
    show QuickEntryPreferencesController;
export 'package:luminous/features/record/data/datasources/quick_entry_preferences.dart'
    show quickEntryPreferencesProvider;

///
/// 展示层不应直接 import `record/data/`。数据装配集中在 data 层的
/// `data/providers/record_access.dart`，这里把它再导出一次，作为展示层唯一入口。
///
/// 注意：这是中转再导出，不新增任何逻辑；等 data 层把 repository 装配下沉到
/// application 层后，本文件可以收窄成只导出读模型 provider。

export 'package:luminous/features/record/domain/entities/quick_entry_preferences.dart';
export 'package:luminous/features/record/presentation/providers/meal_analysis.dart'
    show mealAnalysisProvider;

/// Typed capability token for the daily-record repository.
const PluginServiceToken<DailyRecordRepository> recordDailyRepositoryToken =
    PluginServiceToken<DailyRecordRepository>('record.daily_repository');

/// Typed capability token for the record dashboard repository.
const PluginServiceToken<RecordRepository> recordRepositoryToken =
    PluginServiceToken<RecordRepository>('record.repository');
