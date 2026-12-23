import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/session/sensitive_action_resolver.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/presentation/providers/data_export.dart';
import 'package:luminous/features/settings/presentation/providers/raw_data_export.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class DataExportPage extends ConsumerWidget {
  const DataExportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.theme.colors;

    final exportAsync = ref.watch(dataExportControllerProvider);
    final export = exportAsync.asData?.value;

    final width = MediaQuery.sizeOf(context).width;
    final content = ResponsiveContentFrame(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsExportDescription,
                    style: context.theme.typography.body.sm.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: Spacing.xl),
                  _StatusRow(
                    label: l10n.mineSettingExportValue,
                    value: _statusLabel(l10n, export),
                  ),
                  const SizedBox(height: Spacing.xl),
                  _buildActionButton(context, ref, export, l10n),
                ],
              ),
            ),
            const SizedBox(height: Spacing.xl),
            FCard(
              key: const Key('raw-health-data-export-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsRawExportTitle,
                    style: context.theme.typography.body.md.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  Text(
                    l10n.settingsRawExportDescription,
                    style: context.theme.typography.body.sm.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        SemanticIcons.statusInfo,
                        size: IconSizeTokens.sm,
                        color: SemanticColor.neutral.solid(context),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Text(
                          l10n.settingsRawExportPrivacy,
                          style: context.theme.typography.body.xs.copyWith(
                            color: SemanticColor.neutral.solid(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.xl),
                  _buildRawExportButton(context, ref, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return PageScaffold(
      title: l10n.mineSettingExportTitle,
      child: SingleChildScrollView(child: content),
    );
  }

  Widget _buildRawExportButton(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final inFlight = ref.watch(rawDataExportInFlightProvider);
    return SizedBox(
      width: double.infinity,
      child: FButton(
        key: const Key('raw-data-export-button'),
        onPress: inFlight ? null : () => _exportRawHealthData(context, ref),
        child: inFlight
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: Center(child: FCircularProgress()),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Flexible(
                    child: Text(
                      l10n.settingsRawExportLoading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            : Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      SemanticIcons.actionExport,
                      size: IconSizeTokens.md,
                    ),
                    const SizedBox(width: Spacing.sm),
                    Flexible(
                      child: Text(
                        l10n.settingsRawExportAction,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _exportRawHealthData(BuildContext context, WidgetRef ref) async {
    if (ref.read(rawDataExportInFlightProvider)) return;
    final l10n = context.l10n;
    final inFlight = ref.read(rawDataExportInFlightProvider.notifier);
    inFlight.setInFlight(true);
    try {
      await ref
          .read(rawHealthDataExporterProvider)
          .exportAndShare(subject: l10n.settingsRawExportShareSubject);
    } catch (error, stackTrace) {
      appTalker.handle(
        error,
        stackTrace,
        'DataExportPage._exportRawHealthData: failed',
      );
      if (!context.mounted) return;
      await Toast.show(
        context,
        error is LucentFailure
            ? userMessageFromError(
                error,
                l10n: l10n,
                fallback: l10n.settingsRawExportFailedToast,
              )
            : l10n.settingsRawExportFailedToast,
      );
    } finally {
      inFlight.setInFlight(false);
    }
  }

  Widget _buildActionButton(
    BuildContext context,
    WidgetRef ref,
    ExportRequestData? export,
    AppLocalizations l10n,
  ) {
    final status = dataExportUiStatusForRequest(export);
    final downloadUrl = export?.downloadUrl;
    final hasDownloadLink =
        downloadUrl != null && downloadUrl.trim().isNotEmpty;
    final requestInFlight = ref.watch(dataExportRequestInFlightProvider);

    if (requestInFlight.inFlight) {
      return SizedBox(
        width: double.infinity,
        child: FButton(
          onPress: null,
          // FButton 内部 Row 给非 flex 子节点无界主轴约束:整块内容必须
          // Flexible 收口,标签再省略,长文案才不会顶出按钮。
          child: Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: Center(child: FCircularProgress()),
                ),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    l10n.settingsExportStatusLoading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (status == DataExportUiStatus.completed && hasDownloadLink) {
      return SizedBox(
        width: double.infinity,
        child: FButton(
          onPress: () => launchUrl(
            Uri.parse(downloadUrl),
            mode: LaunchMode.externalApplication,
          ),
          child: Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(SemanticIcons.actionExpand, size: IconSizeTokens.md),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    l10n.mineExportDownloadButton,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (status == DataExportUiStatus.completedLinkMissing ||
        status == DataExportUiStatus.failed) {
      return SizedBox(
        width: double.infinity,
        child: FButton(
          variant: FButtonVariant.outline,
          onPress: () => _requestExport(context, ref),
          child: Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(SemanticIcons.actionMore, size: IconSizeTokens.md),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    l10n.mineExportRegenerateButton,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FButton(
        onPress:
            status == DataExportUiStatus.idle ||
                status == DataExportUiStatus.unavailable
            ? () => _requestExport(context, ref)
            : null,
        child: Flexible(
          child: Text(
            status == DataExportUiStatus.idle
                ? l10n.settingsExportRequestButton
                : l10n.mineExportStatusPending,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, ExportRequestData? export) {
    return switch (dataExportUiStatusForRequest(export)) {
      DataExportUiStatus.idle => l10n.settingsExportStatusIdle,
      DataExportUiStatus.requested => l10n.mineExportStatusRequested,
      DataExportUiStatus.processing => l10n.mineExportStatusPending,
      DataExportUiStatus.completed => l10n.mineExportStatusCompleted,
      DataExportUiStatus.completedLinkMissing =>
        l10n.mineExportStatusLinkMissing,
      DataExportUiStatus.failed => l10n.mineExportStatusFailed,
      DataExportUiStatus.unavailable => l10n.mineExportStatusUnavailable,
    };
  }

  Future<void> _requestExport(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;

    // Resolve account password re-authentication, respecting the user's
    // `passwordReauthenticationRequired` setting. Awaits settings readiness
    // to avoid forcing the prompt on OAuth-only users while settings load.
    final password = await resolveSensitiveActionPassword(ref, context);
    if (password == null || !context.mounted) return;

    final ExportRequestData? value;
    try {
      value = await ref
          .read(dataExportControllerProvider.notifier)
          .requestExport(
            reviewHospitalPdfLast7DaysExportRequest,
            password: password,
          );
    } catch (error) {
      if (!context.mounted) return;
      await handleSensitiveActionFailure(
        context: context,
        l10n: l10n,
        error: error,
        failurePrefix: l10n.mineExportStatusFailed,
      );
      return;
    }
    if (!context.mounted) return;
    switch (dataExportUiStatusForRequest(value)) {
      case DataExportUiStatus.completed:
        await Toast.show(context, l10n.mineExportStatusCompleted);
      case DataExportUiStatus.completedLinkMissing:
        await Toast.show(context, l10n.reviewExportLinkMissingToast);
      case DataExportUiStatus.failed:
      case DataExportUiStatus.unavailable:
        await Toast.show(
          context,
          value?.errorMessage?.isNotEmpty == true
              ? value?.errorMessage ?? ''
              : dataExportUiStatusForRequest(value) ==
                    DataExportUiStatus.unavailable
              ? l10n.mineExportStatusUnavailable
              : l10n.mineExportStatusFailed,
        );
      case DataExportUiStatus.requested:
        await Toast.show(context, l10n.mineExportRequested);
      case DataExportUiStatus.processing:
        await Toast.show(context, l10n.mineExportStatusPending);
      case DataExportUiStatus.idle:
        await Toast.show(context, l10n.mineExportStatusFailed);
    }
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return Row(
      children: [
        Text(
          label,
          style: typography.body.sm.copyWith(color: colors.foreground),
        ),
        const Spacer(),
        Text(
          value,
          style: typography.body.sm.copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
