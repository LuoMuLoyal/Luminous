import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/settings/data/datasources/channels_remote.dart';
import 'package:luminous/features/settings/domain/entities/channel.dart';
import 'package:luminous/features/settings/domain/repositories/channels.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'channels.g.dart';

@riverpod
ChannelsRepository channelsRepository(Ref ref) {
  return LucentChannelsRepository(
    dataSource: ChannelsRemoteDataSource(
      api: ref.watch(lucentClientProvider).channels,
    ),
  );
}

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
