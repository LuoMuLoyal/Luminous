import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/components/declarative_surface.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/shared/domain/composition/surface.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a plugin-contributed route with its declarative A2UI component.
class PluginRoutePage extends ConsumerWidget {
  const PluginRoutePage({super.key, required this.resolved});

  final ResolvedPluginRoute resolved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = _localized(resolved.route.title, locale);
    return PageScaffold(
      title: title,
      leading: null,
      child: SingleChildScrollView(
        child: PluginDeclarativeSurface(
          key: ValueKey('plugin-route-${resolved.route.id}'),
          pluginId: resolved.plugin.id,
          pluginPath: resolved.plugin.path,
          component: resolved.component,
          surface: SurfaceId.today,
        ),
      ),
    );
  }

  static String _localized(Map<String, String> map, String locale) =>
      map[locale] ??
      map['zh-CN'] ??
      map['en-US'] ??
      (map.isEmpty ? '' : map.values.first);
}
