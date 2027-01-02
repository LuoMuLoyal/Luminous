import 'package:go_router/go_router.dart';
import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/assistant/presentation/pages/page.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;

/// Builtin host plugin module for the Assistant feature.
class AssistantHostPlugin extends HostPluginModule {
  const AssistantHostPlugin();

  @override
  String get id => OfficialPluginIds.assistantCore;

  @override
  void activate(PluginContext context) {
    context.registerTabPage('assistant', (context) {
      final prompt = GoRouterState.of(
        context,
      ).uri.queryParameters['prompt']?.trim();
      return AssistantPage(
        initialPrompt: prompt == null || prompt.isEmpty ? null : prompt,
      );
    });
  }
}

const assistantHostPlugin = AssistantHostPlugin();
