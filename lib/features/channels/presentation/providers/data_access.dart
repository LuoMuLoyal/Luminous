/// channels feature 展示层的数据接缝。
///
/// 展示层不直接 import `channels/data/`，这里转出标准接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/channels/domain/repositories/channels.dart';

export 'package:luminous/features/channels/data/repositories/channels.dart';

/// Typed capability token for the channels repository.
const PluginServiceToken<ChannelsRepository> channelsRepositoryToken =
    PluginServiceToken<ChannelsRepository>('channels.repository');
