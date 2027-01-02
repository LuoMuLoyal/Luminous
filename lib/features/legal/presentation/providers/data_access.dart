/// legal feature 展示层的数据接缝。
///
/// 展示层不应直接 import `legal/data/`。这里把它再导出一次，作为展示层唯一入口。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/legal/domain/repositories/documents.dart';

export 'package:luminous/features/legal/data/repositories/lucent.dart';

/// Typed capability token for the legal documents repository.
const PluginServiceToken<LegalRepository> legalRepositoryToken =
    PluginServiceToken<LegalRepository>('legal.repository');
