/// record feature 展示层的数据接缝。
library;

export 'package:luminous/app/composition/record/habit/health_habit.dart'
    show habitRepositoryProvider;
export 'package:luminous/app/composition/record/health_cycle.dart'
    show cycleRepositoryProvider;
export 'package:luminous/app/composition/record/health_labs.dart'
    show labsRepositoryProvider;
export 'package:luminous/app/composition/record/health_meds.dart'
    show medsRepositoryProvider;
export 'package:luminous/app/composition/record/health_plan.dart'
    show planRepositoryProvider;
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
