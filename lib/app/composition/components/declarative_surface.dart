import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/a2ui/a2ui.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/features/generative/presentation/providers/surface_state.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/externals.dart';
import 'package:luminous/shared/domain/composition/surface.dart';

/// Renders one declarative plugin component through the A2UI v1.0 engine.
///
/// The manifest's `render.messages` can carry an inline A2UI message array, or
/// `render.entry` can point at a JSON asset relative to the plugin root.
class PluginDeclarativeSurface extends ConsumerWidget {
  const PluginDeclarativeSurface({
    super.key,
    required this.pluginId,
    required this.pluginPath,
    required this.component,
    required this.surface,
  });

  final String pluginId;
  final String pluginPath;
  final PluginComponentContribution component;
  final SurfaceId surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final render = component.render ?? const <String, Object?>{};
    final inline = render['messages'];
    if (inline is List) {
      return _DeclarativeMessagesView(
        pluginId: pluginId,
        componentId: component.id,
        surface: surface,
        rawMessages: inline,
      );
    }
    final entry = render['entry'];
    if (entry is! String || entry.isEmpty) return const SizedBox.shrink();
    return _DeclarativeEntryLoader(
      pluginPath: pluginPath,
      pluginId: pluginId,
      componentId: component.id,
      entry: entry,
      surface: surface,
    );
  }
}

class _DeclarativeEntryLoader extends ConsumerStatefulWidget {
  const _DeclarativeEntryLoader({
    required this.pluginPath,
    required this.pluginId,
    required this.componentId,
    required this.entry,
    required this.surface,
  });

  final String pluginPath;
  final String pluginId;
  final String componentId;
  final String entry;
  final SurfaceId surface;

  @override
  ConsumerState<_DeclarativeEntryLoader> createState() =>
      _DeclarativeEntryLoaderState();
}

class _DeclarativeEntryLoaderState
    extends ConsumerState<_DeclarativeEntryLoader> {
  late Future<List<Object?>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant _DeclarativeEntryLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pluginPath != widget.pluginPath ||
        oldWidget.entry != widget.entry) {
      _future = _load();
    }
  }

  Future<List<Object?>> _load() async {
    try {
      final root = widget.pluginPath.endsWith('/')
          ? widget.pluginPath.substring(0, widget.pluginPath.length - 1)
          : widget.pluginPath;
      final entry = widget.entry.startsWith('/')
          ? widget.entry.substring(1)
          : widget.entry;
      String? raw;
      for (final record in ref.read(externalPluginsProvider)) {
        if (record.directory.id == widget.pluginId) {
          raw = record.assets[entry];
          break;
        }
      }
      raw ??= await rootBundle.loadString('$root/$entry');
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
      if (decoded is Map && decoded['messages'] is List) {
        return decoded['messages'] as List<Object?>;
      }
      return const [];
    } catch (error) {
      appLog.warning(
        'Declarative plugin ${widget.pluginId}/${widget.componentId}: '
        'failed to load ${widget.entry}: $error',
      );
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Object?>>(
      future: _future,
      builder: (context, snapshot) {
        final messages = snapshot.data;
        if (messages == null || messages.isEmpty) {
          return const SizedBox.shrink();
        }
        return _DeclarativeMessagesView(
          pluginId: widget.pluginId,
          componentId: widget.componentId,
          surface: widget.surface,
          rawMessages: messages,
        );
      },
    );
  }
}

class _DeclarativeMessagesView extends ConsumerStatefulWidget {
  const _DeclarativeMessagesView({
    required this.pluginId,
    required this.componentId,
    required this.surface,
    required this.rawMessages,
  });

  final String pluginId;
  final String componentId;
  final SurfaceId surface;
  final List<Object?> rawMessages;

  @override
  ConsumerState<_DeclarativeMessagesView> createState() =>
      _DeclarativeMessagesViewState();
}

class _DeclarativeMessagesViewState
    extends ConsumerState<_DeclarativeMessagesView> {
  GenerativeTransport? _transport;
  GenerativeCatalog? _catalog;
  List<Map<String, Object?>> _messages = const [];

  String get _surfaceId => 'plugin.${widget.pluginId}.${widget.componentId}';

  @override
  void initState() {
    super.initState();
    _messages = _prepareMessages(widget.rawMessages);
  }

  @override
  void didUpdateWidget(covariant _DeclarativeMessagesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pluginId != widget.pluginId ||
        oldWidget.componentId != widget.componentId ||
        oldWidget.rawMessages != widget.rawMessages) {
      _messages = _prepareMessages(widget.rawMessages);
      _rebuildTransport();
    }
  }

  void _rebuildTransport() {
    _transport?.dispose();
    _transport = null;
    _catalog = null;
  }

  void _ensureTransport(GenerativeCatalog catalog) {
    if (_transport != null && identical(_catalog, catalog)) return;
    _rebuildTransport();
    if (_messages.isEmpty) return;
    final transport = GenerativeTransport(catalog: catalog);
    transport.processMessages(_messages);
    _transport = transport;
    _catalog = catalog;
  }

  List<Map<String, Object?>> _prepareMessages(List<Object?> raw) {
    final out = <Map<String, Object?>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final message = Map<String, Object?>.from(item);
      for (final key in const [
        'createSurface',
        'updateComponents',
        'updateDataModel',
        'deleteSurface',
      ]) {
        final payload = message[key];
        if (payload is! Map) continue;
        final copy = Map<String, Object?>.from(payload);
        copy['surfaceId'] = _surfaceId;
        if (key == 'createSurface') {
          copy['catalogId'] = GenerativeCatalog.catalogId;
        }
        message[key] = copy;
      }
      out.add(message);
    }
    return out;
  }

  @override
  void dispose() {
    _transport?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(generativeCatalogProvider(widget.surface));
    _ensureTransport(catalog);
    final transport = _transport;
    if (transport == null) return const SizedBox.shrink();
    return GenerativeSurfaceRenderer(
      transport: transport,
      surfaceId: _surfaceId,
    );
  }
}
