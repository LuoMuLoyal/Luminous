/// reminder feature 展示层的数据接缝。
///
/// 展示层不直接 import `reminder/data/`，这里转出标准接缝。
library;

export 'package:luminous/app/composition/medicine/workspace.dart'
    show medicineReminderRemoteDataSourceProvider, reminderRepositoryProvider;
export 'package:luminous/features/reminder/data/datasources/local_preferences.dart';
export 'package:luminous/features/reminder/data/datasources/remote.dart';
