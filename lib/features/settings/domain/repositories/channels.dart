import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/settings/domain/entities/channel.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Official IM channels against Lucent `ChannelsApi`.
abstract class ChannelsRepository {
  TaskEither<LucentFailure, List<ChannelDirectoryItem>> listDirectory();

  TaskEither<LucentFailure, List<ChannelBinding>> listBindings();

  TaskEither<LucentFailure, ChannelPairingCode> createPairingCode({
    String? channel,
  });

  TaskEither<LucentFailure, Unit> deleteBinding(String bindingId);
}
