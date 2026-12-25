import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/features/connectors/domain/entities/connector.dart';
import 'package:luminous/features/connectors/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'list.g.dart';

@riverpod
Future<List<ConnectorSummary>> connectorsList(Ref ref) {
  return unwrapFailure(
    ref.watch(connectorsRepositoryProvider).listInstalled().run(),
  );
}

@riverpod
Future<List<ConnectorCatalogItem>> connectorsCatalog(Ref ref) {
  return unwrapFailure(
    ref.watch(connectorsRepositoryProvider).listCatalog().run(),
  );
}
