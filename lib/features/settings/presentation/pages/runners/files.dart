import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/runners/detail.dart';
import 'package:luminous/features/settings/presentation/utils/page_padding.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Files-like browser for a runner workspace (Apple HIG file management).
class RunnerFilesPage extends ConsumerStatefulWidget {
  const RunnerFilesPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<RunnerFilesPage> createState() => _RunnerFilesPageState();
}

class _RunnerFilesPageState extends ConsumerState<RunnerFilesPage> {
  /// Relative path from workspace root; `.` lists the root.
  String _path = '.';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final runnerAsync = ref.watch(runnerByIdProvider(widget.id));
    final listingAsync = ref.watch(runnerDirectoryProvider(widget.id, _path));

    final online = runnerAsync.asData?.value?.online ?? false;
    if (runnerAsync.hasValue && !online) {
      return PageScaffold(
        title: l10n.settingsRunnersFilesTitle,
        child: StateMessageView(
          title: l10n.settingsRunnersFilesOfflineTitle,
          description: l10n.settingsRunnersFilesOfflineDescription,
          icon: SemanticIcons.settingsRunner,
        ),
      );
    }

    return PageScaffold(
      title: l10n.settingsRunnersFilesTitle,
      actions: [
        if (_path != '.')
          FButton(
            variant: FButtonVariant.ghost,
            onPress: _goUp,
            child: Text(l10n.settingsRunnersFilesUpAction),
          ),
      ],
      child: listingAsync.when(
        loading: () => const StateSkeletonView(
          blocks: <StateSkeletonBlock>[
            StateSkeletonBlock(height: 48),
            StateSkeletonBlock(height: 48),
            StateSkeletonBlock(height: 48),
          ],
        ),
        error: (error, _) => StateErrorView(
          title: l10n.settingsRunnersFilesLoadErrorTitle,
          description: userMessageFromError(
            error,
            fallback: l10n.settingsRunnersFilesLoadErrorDescription,
            l10n: l10n,
          ),
          icon: SemanticIcons.statusWarning,
          tone: StateTone.danger,
          actionLabel: l10n.commonRetry,
          onAction: () =>
              ref.invalidate(runnerDirectoryProvider(widget.id, _path)),
        ),
        data: (listing) {
          if (listing.entries.isEmpty) {
            return StateMessageView(
              title: l10n.settingsRunnersFilesEmptyTitle,
              description: l10n.settingsRunnersFilesEmptyDescription,
              icon: SemanticIcons.runnerFolder,
            );
          }
          final sorted = List<RunnerDirEntry>.from(listing.entries)
            ..sort((a, b) {
              if (a.isDir != b.isDir) return a.isDir ? -1 : 1;
              return a.name.toLowerCase().compareTo(b.name.toLowerCase());
            });
          return SingleChildScrollView(
            child: ResponsiveContentFrame(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: settingsPageVerticalPadding(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        left: Spacing.sm,
                        right: Spacing.sm,
                        bottom: Spacing.md,
                      ),
                      child: Text(
                        _breadcrumbLabel(listing.path),
                        style: context.theme.typography.body.xs.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    FTileGroup(
                      style: settingsTileGroup(context.theme),
                      children: [
                        for (final entry in sorted)
                          FTile(
                            key: Key('runner-file-${entry.path}'),
                            title: Text(entry.name),
                            subtitle: entry.isDir
                                ? null
                                : Text(_formatSize(entry.size)),
                            prefix: Icon(
                              entry.isDir
                                  ? SemanticIcons.runnerFolder
                                  : SemanticIcons.runnerFile,
                            ),
                            suffix: entry.isDir
                                ? const Icon(SemanticIcons.actionNext)
                                : null,
                            onPress: entry.isDir
                                ? () => setState(() {
                                    _path = _relativeFromListing(entry.path);
                                  })
                                : null,
                          ),
                      ],
                    ),
                    if (listing.truncated)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: Spacing.lg,
                          left: Spacing.sm,
                          right: Spacing.sm,
                        ),
                        child: Text(
                          l10n.settingsRunnersFilesTruncated,
                          style: context.theme.typography.body.xs.copyWith(
                            color: SemanticColor.neutral.solid(context),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _goUp() {
    if (_path == '.' || _path.isEmpty) return;
    final parent = p.dirname(_path);
    setState(() {
      _path = parent == '.' || parent == '/' || parent.isEmpty ? '.' : parent;
    });
  }

  /// Prefer a workspace-relative path for the next dir.list call.
  String _relativeFromListing(String entryAbs) {
    if (_path == '.' || _path.isEmpty) {
      return p.basename(entryAbs);
    }
    final name = p.basename(entryAbs);
    return p.posix.join(_path.replaceAll(r'\', '/'), name);
  }

  String _breadcrumbLabel(String absolutePath) {
    if (_path == '.' || _path.isEmpty) {
      return absolutePath.isEmpty ? '~' : absolutePath;
    }
    return _path;
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
