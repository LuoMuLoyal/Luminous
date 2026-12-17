import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/features/settings/domain/entities/channel.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'list.g.dart';

@riverpod
Future<List<ChannelListEntry>> channelsList(Ref ref) async {
  final repo = ref.watch(channelsRepositoryProvider);
  final directory = await unwrapFailure(repo.listDirectory().run());
  final bindings = await unwrapFailure(repo.listBindings().run());
  final byChannel = <String, List<ChannelBinding>>{};
  for (final binding in bindings) {
    byChannel
        .putIfAbsent(binding.channel, () => <ChannelBinding>[])
        .add(binding);
  }
  return [
    for (final item in directory)
      ChannelListEntry(
        directory: item,
        bindings: List<ChannelBinding>.unmodifiable(
          byChannel[item.id] ?? const <ChannelBinding>[],
        ),
      ),
  ];
}

@riverpod
Future<ChannelListEntry?> channelDetail(Ref ref, String channelId) async {
  final items = await ref.watch(channelsListProvider.future);
  for (final item in items) {
    if (item.directory.id == channelId) return item;
  }
  return null;
}
