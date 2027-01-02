import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/channels/data/datasources/channels_remote.dart';
import 'package:luminous/features/channels/domain/entities/channel.dart';
import 'package:luminous/features/channels/domain/repositories/channels.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'channels.g.dart';

ChannelsRepository createHostChannelsRepository(Ref ref, {bool watch = true}) {
  final client = watch
      ? ref.watch(lucentClientProvider)
      : ref.read(lucentClientProvider);
  return LucentChannelsRepository(
    dataSource: ChannelsRemoteDataSource(api: client.channels),
  );
}

@riverpod
ChannelsRepository channelsRepository(Ref ref) =>
    createHostChannelsRepository(ref);

/// Lucent-backed [ChannelsRepository].
class LucentChannelsRepository implements ChannelsRepository {
  LucentChannelsRepository({required this.dataSource});

  final ChannelsRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, List<ChannelDirectoryItem>> listDirectory() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listDirectory();
      return dto.items.map(_mapDirectory).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<ChannelBinding>> listBindings() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listBindings();
      return dto.items.map(_mapBinding).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<ChannelBot>> listBots() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listBots();
      return dto.items.map(_mapBotListItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ChannelPairingCode> createPairingCode({
    String? channel,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.createPairingCode(channel: channel);
      return ChannelPairingCode(
        code: dto.code,
        expiresAt: DateTime.parse(dto.expiresAt),
        channel: dto.channel,
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> deleteBinding(String bindingId) {
    return TaskEither.tryCatch(() async {
      await dataSource.deleteBinding(bindingId);
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ChannelBot> saveBot({
    required String channel,
    required bool enabled,
    Map<String, String>? secrets,
    bool? clearSecrets,
    Map<String, Object>? config,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.saveBot(
        channel: channel,
        request: lucent.SaveChannelBotRequest(
          enabled: enabled,
          secrets: secrets,
          clearSecrets: clearSecrets,
          config: config,
        ),
      );
      return _mapBot(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> deleteBot(String channel) {
    return TaskEither.tryCatch(() async {
      await dataSource.deleteBot(channel);
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> sendMessage({
    required String channel,
    required String bindingId,
    required String text,
  }) {
    return TaskEither.tryCatch(() async {
      await dataSource.sendMessage(
        channel: channel,
        bindingId: bindingId,
        text: text,
      );
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }
}

ChannelDirectoryItem _mapDirectory(lucent.ChannelDirectoryResponseItems item) {
  return ChannelDirectoryItem(
    id: item.id,
    nameEn: item.name.en,
    nameZh: item.name.zh,
    pluginId: item.pluginId,
    version: item.version,
  );
}

ChannelBinding _mapBinding(lucent.ChannelBindingListResponseItems item) {
  return ChannelBinding(
    id: item.id,
    channel: item.channel,
    platformUserId: item.platformUserId,
    platformConversationId: item.platformConversationId,
    conversationId: item.conversationId,
    enabled: item.enabled,
    updatedAt: DateTime.parse(item.updatedAt),
  );
}

ChannelBot _mapBotListItem(lucent.ChannelBotListResponseItems item) {
  return ChannelBot(
    id: item.id,
    channel: item.channel,
    enabled: item.enabled,
    hasSecrets: item.hasSecrets,
    config: item.config,
    updatedAt: DateTime.parse(item.updatedAt),
  );
}

ChannelBot _mapBot(lucent.ChannelBotResponse item) {
  return ChannelBot(
    id: item.id,
    channel: item.channel,
    enabled: item.enabled,
    hasSecrets: item.hasSecrets,
    config: item.config,
    updatedAt: DateTime.parse(item.updatedAt),
  );
}
