import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/features/settings/domain/entities/connector.dart';
import 'package:luminous/features/settings/presentation/providers/connectors/list.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'detail.g.dart';

@riverpod
Future<ConnectorSummary?> connectorById(Ref ref, String id) async {
  try {
    return await unwrapFailure(
      ref.watch(connectorsRepositoryProvider).getById(id).run(),
    );
  } catch (_) {
    final list = await ref.watch(connectorsListProvider.future);
    for (final item in list) {
      if (item.id == id) return item;
    }
    return null;
  }
}

@riverpod
Future<List<ConnectorTool>> connectorTools(Ref ref, String id) {
  return unwrapFailure(
    ref.watch(connectorsRepositoryProvider).listTools(id).run(),
  );
}
