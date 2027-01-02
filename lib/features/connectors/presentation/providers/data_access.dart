/// connectors feature 展示层的数据接缝。
///
/// 展示层不直接 import `connectors/data/`，这里转出标准接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';

export 'package:luminous/features/connectors/data/repositories/connectors.dart';

/// Typed capability token for the connectors repository.
const PluginServiceToken<ConnectorsRepository> connectorsRepositoryToken =
    PluginServiceToken<ConnectorsRepository>('connectors.repository');
