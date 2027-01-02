/// medicine feature 展示层的数据接缝。
///
/// 展示层不应直接 import `medicine/data/`。这里把它再导出一次，作为
/// 展示层唯一入口（编译器只告警未用导入，未用符号不会报错）。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/medicine/domain/repositories/workspace.dart';
import 'package:luminous/features/reminder/domain/repositories/reminder.dart';

export 'package:luminous/app/composition/medicine/workspace.dart';
export 'package:luminous/features/medicine/data/datasources/medicine_detail_remote.dart';
export 'package:luminous/features/medicine/data/repositories/adverse_reaction.dart';

/// Typed capability token for the medicine workspace repository.
const PluginServiceToken<MedicineWorkspaceRepository>
medicineWorkspaceRepositoryToken =
    PluginServiceToken<MedicineWorkspaceRepository>(
      'medicine.workspace_repository',
    );

/// Typed capability token for the medicine reminder repository.
const PluginServiceToken<ReminderRepository> reminderRepositoryToken =
    PluginServiceToken<ReminderRepository>('medicine.reminder_repository');
