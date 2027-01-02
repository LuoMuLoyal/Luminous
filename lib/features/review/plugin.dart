import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;
import 'package:luminous/features/review/presentation/pages/detail.dart';
import 'package:luminous/features/review/presentation/pages/page.dart';
import 'package:material_ui/material_ui.dart';

/// Builtin host plugin module for the Review feature.
class ReviewHostPlugin extends HostPluginModule {
  const ReviewHostPlugin();

  @override
  String get id => OfficialPluginIds.reviewCore;

  @override
  void activate(PluginContext context) {
    context
      ..registerTabPage('review', (_) => const ReviewPage())
      ..registerRoutes([
        GoRoute(
          path: Routes.reviewDetail,
          pageBuilder: (context, state) {
            final eventId = state.pathParameters['eventId'];
            if (eventId == null) {
              return slidePage(
                key: state.pageKey,
                child: Scaffold(
                  body: Center(
                    child: Text(context.l10n.commonInvalidLinkMissingEventId),
                  ),
                ),
              );
            }
            return slidePage(
              key: state.pageKey,
              child: ReviewDetailPage(eventId: eventId),
            );
          },
        ),
      ]);
  }
}

const reviewHostPlugin = ReviewHostPlugin();
