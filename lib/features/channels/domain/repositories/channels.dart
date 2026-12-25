import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/channels/domain/entities/channel.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Official IM channels against Lucent `ChannelsApi`.
abstract class ChannelsRepository {
  TaskEither<LucentFailure, List<ChannelDirectoryItem>> listDirectory();

  TaskEither<LucentFailure, List<ChannelBinding>> listBindings();

  TaskEither<LucentFailure, List<ChannelBot>> listBots();

  TaskEither<LucentFailure, ChannelPairingCode> createPairingCode({
    String? channel,
  });

  TaskEither<LucentFailure, Unit> deleteBinding(String bindingId);

  TaskEither<LucentFailure, ChannelBot> saveBot({
    required String channel,
    required bool enabled,
    Map<String, String>? secrets,
    bool? clearSecrets,
    Map<String, Object>? config,
  });

  TaskEither<LucentFailure, Unit> deleteBot(String channel);

  /// Active outbound via Lucent → channel sidecar.
  TaskEither<LucentFailure, Unit> sendMessage({
    required String channel,
    required String bindingId,
    required String text,
  });
}
