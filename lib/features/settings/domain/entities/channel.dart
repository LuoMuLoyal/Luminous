import 'package:flutter/foundation.dart';

@immutable
class ChannelDirectoryItem {
  const ChannelDirectoryItem({
    required this.id,
    required this.nameEn,
    required this.nameZh,
    required this.pluginId,
    required this.version,
  });

  final String id;
  final String nameEn;
  final String nameZh;
  final String pluginId;
  final String version;

  String localizedName(String localeTag) {
    final tag = localeTag.toLowerCase();
    if (tag.startsWith('zh')) return nameZh;
    return nameEn;
  }
}

@immutable
class ChannelBinding {
  const ChannelBinding({
    required this.id,
    required this.channel,
    required this.platformUserId,
    required this.platformConversationId,
    required this.conversationId,
    required this.enabled,
    required this.updatedAt,
  });

  final String id;
  final String channel;
  final String platformUserId;
  final String? platformConversationId;
  final String? conversationId;
  final bool enabled;
  final DateTime updatedAt;
}

@immutable
class ChannelPairingCode {
  const ChannelPairingCode({
    required this.code,
    required this.expiresAt,
    required this.channel,
  });

  final String code;
  final DateTime expiresAt;
  final String channel;
}

/// One directory row with binding count for the settings list.
@immutable
class ChannelListEntry {
  const ChannelListEntry({required this.directory, required this.bindings});

  final ChannelDirectoryItem directory;
  final List<ChannelBinding> bindings;

  int get bindingCount => bindings.length;
}
