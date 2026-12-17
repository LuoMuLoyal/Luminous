import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/feedback/skeleton.dart';
import 'package:luminous/core/widgets/common/feedback/state_message.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/runners/detail.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:settings_ui/settings_ui.dart';

/// Workspace browser: [settings_ui] list chrome over remote `dir.list` data.
///
/// Local filesystem explorer packages do not apply — entries come from an
/// online lucent-runner via invoke, not the phone's disk.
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
          return SettingsList(
            applicationType: ApplicationType.material,
            sections: [
              SettingsSection(
                title: Text(_breadcrumbLabel(listing.path)),
                tiles: [
                  for (final entry in sorted)
                    if (entry.isDir)
                      SettingsTile.navigation(
                        key: Key('runner-file-${entry.path}'),
                        leading: const Icon(SemanticIcons.runnerFolder),
                        title: Text(entry.name),
                        onPressed: (_) => setState(() {
                          _path = _relativeFromListing(entry.path);
                        }),
                      )
                    else
                      SettingsTile(
                        key: Key('runner-file-${entry.path}'),
                        leading: const Icon(SemanticIcons.runnerFile),
                        title: Text(entry.name),
                        value: Text(_formatSize(entry.size)),
                      ),
                  if (listing.truncated)
                    SettingsTile(
                      title: Text(l10n.settingsRunnersFilesTruncated),
                      enabled: false,
                    ),
                ],
              ),
            ],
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
