/// mine feature 展示层的数据接缝。
///
/// 展示层不应直接 import `mine/data/`。这里把它再导出一次，作为展示层唯一入口。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/mine/domain/repositories/profile.dart';

export 'package:luminous/app/composition/mine/mine.dart';

/// Typed capability token for the Mine dashboard repository.
const PluginServiceToken<MineRepository> mineRepositoryToken =
    PluginServiceToken<MineRepository>('mine.repository');
