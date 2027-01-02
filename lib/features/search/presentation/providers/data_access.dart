/// search feature 展示层的数据接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/search/domain/repositories/search.dart';

///
/// 展示层不应直接 import `search/data/`。这里把它再导出一次，作为展示层唯一入口。

export 'package:luminous/features/search/data/datasources/recent_searches.dart';

export 'package:luminous/features/search/data/repositories/lucent.dart'
    show medicineSearchRepositoryProvider;

/// Typed capability token for the medicine search repository.
const PluginServiceToken<MedicineSearchRepository> searchRepositoryToken =
    PluginServiceToken<MedicineSearchRepository>('search.repository');
