import 'package:forui/forui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

String localizeToolName(String toolId, BuildContext context) {
  final l10n = context.l10n;
  return switch (toolId) {
    'get_today_records' => l10n.assistantToolTodayRecords,
    'get_records_by_date' => l10n.assistantToolRecordsByDate,
    'get_records_by_range' => l10n.assistantToolRecordsByRange,
    'get_today_summary' => l10n.assistantToolTodaySummaryByDate,
    'get_report_summary' => l10n.assistantToolReportSummaryByRange,
    'get_today_summaries' => l10n.assistantToolRecentTodaySummaries,
    'get_report_summaries' => l10n.assistantToolRecentReportSummaries,
    'get_user_profile' => l10n.assistantToolUserProfile,
    'get_user_settings' => l10n.assistantToolUserSettings,
    'get_medicines' => l10n.assistantToolCurrentMedicines,
    'get_sleep_summary' => l10n.assistantToolSleepByRange,
    'get_meal_digest' => l10n.assistantToolMealAnalysisDigest,
    'resolve_drugbank' => l10n.assistantToolResolveDrugbankEntity,
    'search_drugbank' => l10n.assistantToolSearchDrugbankPassages,
    'search_adverse_reactions' => l10n.assistantToolSearchAdverseReactions,
    'reason_ontology' => l10n.assistantToolReasonOverOntology,
    'reason_rules' => l10n.assistantToolReasonOverRules,
    'query_hypergraph' => l10n.assistantToolQueryHypergraph,
    'search_cn_products' => l10n.assistantToolSearchCnMedicineProducts,
    'search_cn_knowledge' => l10n.assistantToolSearchCnMedicineKnowledge,
    'get_cn_product_detail' => l10n.assistantToolCnMedicineDetail,
    'get_drugbank_detail' => l10n.assistantToolDrugbankDetail,
    'create_record_draft' => l10n.assistantToolProposeCreateRecord,
    'update_record_draft' => l10n.assistantToolProposeUpdateRecord,
    'delete_record_draft' => l10n.assistantToolProposeDeleteRecord,
    'update_settings_draft' => l10n.assistantToolProposeUpdateSettings,
    _ => toolId,
  };
}

/// F-10 能力详情:工具停用原因的用户话术。后端 `AssistantToolDisabledReason`
/// 枚举值映射为本地化文案,未知值显示原文(不硬造)。
String assistantToolDisabledReasonText(
  AppLocalizations l10n,
  String? reason, {
  required bool implemented,
}) {
  final raw = reason?.trim() ?? '';
  return switch (raw) {
    'chat_disabled' => l10n.assistantToolDisabledChat,
    'context_disabled' => l10n.assistantToolDisabledContext,
    'model_not_configured' => l10n.assistantToolDisabledModel,
    'model_auth_required' => l10n.assistantToolDisabledModelAuth,
    'model_tool_unsupported' => l10n.assistantToolDisabledModelToolUnsupported,
    'not_implemented' => l10n.assistantToolDisabledNotImplemented,
    'retrieval_unavailable' => l10n.assistantToolDisabledRetrievalUnavailable,
    'ontology_unavailable' => l10n.assistantToolDisabledOntologyUnavailable,
    'hypergraph_unavailable' => l10n.assistantToolDisabledHypergraphUnavailable,
    '' =>
      implemented
          ? l10n.assistantToolDisabledGeneric
          : l10n.assistantToolDisabledNotImplemented,
    _ => raw,
  };
}

/// F-10 能力详情:工具状态文案 —— enabled 显示「可用」;disabled 用
/// disabledReason 走 l10n。未知 reason 才回落服务端 disabledMessage（英文兜底）。
String assistantToolStatusText(
  AppLocalizations l10n,
  AssistantToolCapability tool,
) {
  if (tool.enabled) {
    return l10n.assistantToolEnabledLabel;
  }
  final raw = tool.disabledReason?.trim() ?? '';
  final localized = assistantToolDisabledReasonText(
    l10n,
    tool.disabledReason,
    implemented: tool.implemented,
  );
  // Unknown codes fall through as the raw string — prefer server prose then.
  if (raw.isNotEmpty && localized == raw) {
    final fallback = tool.disabledMessage?.trim();
    if (fallback != null && fallback.isNotEmpty) {
      return fallback;
    }
  }
  return localized;
}

/// Deployment notice code → l10n; unknown codes keep the server English message.
String assistantDeploymentNoticeText(
  AppLocalizations l10n,
  AssistantDeploymentNotice notice,
) {
  return switch (notice.code) {
    'retrieval_disabled' => l10n.assistantCapabilitiesNoticeRetrievalDisabled,
    'ontology_disabled' => l10n.assistantCapabilitiesNoticeOntologyDisabled,
    'hypergraph_disabled' => l10n.assistantCapabilitiesNoticeHypergraphDisabled,
    'memory_disabled' => l10n.assistantCapabilitiesNoticeMemoryDisabled,
    'operator_ai_unconfigured' =>
      l10n.assistantCapabilitiesNoticeModelUnconfigured,
    'vector_disabled' => l10n.assistantCapabilitiesNoticeVectorDisabled,
    'vector_extension_missing' =>
      l10n.assistantCapabilitiesNoticeVectorExtensionMissing,
    _ => notice.message,
  };
}

/// External connector status: ready → available; failures → actionable hints.
String assistantExternalServerStatusText(
  AppLocalizations l10n,
  AssistantExternalServerStatus status,
) {
  return switch (status) {
    AssistantExternalServerStatus.ready => l10n.assistantToolEnabledLabel,
    AssistantExternalServerStatus.unreachable =>
      l10n.assistantCapabilitiesConnectorUnreachableHint,
    AssistantExternalServerStatus.authExpired =>
      l10n.assistantCapabilitiesConnectorAuthExpiredHint,
    AssistantExternalServerStatus.needsAuth =>
      l10n.assistantCapabilitiesConnectorNeedsAuthHint,
    AssistantExternalServerStatus.unknown =>
      l10n.assistantCapabilitiesConnectorUnknownHint,
  };
}

/// External connector tool status. When the parent connector is not ready,
/// prefer the connector-level actionable hint over a bare 「停用」.
String assistantExternalServerToolStatusText(
  AppLocalizations l10n, {
  required AssistantExternalServerStatus serverStatus,
  required bool toolEnabled,
}) {
  if (serverStatus != AssistantExternalServerStatus.ready) {
    return assistantExternalServerStatusText(l10n, serverStatus);
  }
  return toolEnabled
      ? l10n.assistantToolEnabledLabel
      : l10n.assistantToolDisabledGeneric;
}

String formatAssistantDateTimeShort(Locale locale, DateTime dateTime) {
  final pattern = locale.languageCode == 'zh' ? 'M月d日 HH:mm' : 'MMM d, HH:mm';
  return intl.DateFormat(pattern, locale.toString()).format(dateTime.toLocal());
}

IconData proposalIcon(AssistantProposedActionType type) {
  return switch (type) {
    AssistantProposedActionType.createDailyRecord =>
      SemanticIcons.actionAddCard,
    AssistantProposedActionType.updateDailyRecord =>
      SemanticIcons.actionEditCard,
    AssistantProposedActionType.deleteDailyRecord => SemanticIcons.actionDelete,
    AssistantProposedActionType.updateUserSettings =>
      SemanticIcons.actionSettings,
  };
}

String proposalConfirmLabel(
  AppLocalizations l10n,
  AssistantProposedActionType type,
) {
  return switch (type) {
    AssistantProposedActionType.createDailyRecord =>
      l10n.assistantProposalConfirmCreateAction,
    AssistantProposedActionType.updateDailyRecord =>
      l10n.assistantProposalConfirmUpdateAction,
    AssistantProposedActionType.deleteDailyRecord =>
      l10n.assistantProposalConfirmDeleteAction,
    AssistantProposedActionType.updateUserSettings =>
      l10n.assistantProposalConfirmSettingsAction,
  };
}

String proposalStateText(
  AppLocalizations l10n,
  AssistantProposedAction proposal,
) {
  return switch (proposal.executionState) {
    AssistantProposalExecutionState.pending =>
      l10n.assistantProposalPendingState,
    AssistantProposalExecutionState.executing =>
      l10n.assistantProposalExecutingState,
    AssistantProposalExecutionState.confirmed =>
      l10n.assistantProposalConfirmedState,
    AssistantProposalExecutionState.dismissed =>
      l10n.assistantProposalDismissedState,
    AssistantProposalExecutionState.failed => l10n.assistantProposalFailedState,
  };
}

Color proposalStateColor(FColors colors, AssistantProposedAction proposal) {
  return switch (proposal.executionState) {
    AssistantProposalExecutionState.pending =>
      SemanticColor.primary.paletteFromColors(colors).solid,
    AssistantProposalExecutionState.executing =>
      SemanticColor.primary.paletteFromColors(colors).solid,
    AssistantProposalExecutionState.confirmed => colors.secondary,
    AssistantProposalExecutionState.dismissed =>
      SemanticColor.neutral.paletteFromColors(colors).solid,
    AssistantProposalExecutionState.failed =>
      SemanticColor.destructive.paletteFromColors(colors).solid,
  };
}

String sendErrorDescription(
  AppLocalizations l10n,
  AssistantSendErrorType? errorType,
  String fallback,
) {
  return switch (errorType) {
    AssistantSendErrorType.streamInterrupted =>
      l10n.assistantErrorStreamInterrupted,
    AssistantSendErrorType.emptyResult => l10n.assistantErrorEmptyResult,
    AssistantSendErrorType.server => l10n.assistantErrorServer,
    AssistantSendErrorType.dependency => l10n.assistantErrorDependency,
    AssistantSendErrorType.modelRejected => l10n.assistantErrorModelRejected,
    AssistantSendErrorType.unknown || null => fallback,
  };
}

IconData sendErrorIcon(AssistantSendErrorType? errorType) {
  return switch (errorType) {
    AssistantSendErrorType.streamInterrupted => SemanticIcons.statusUnavailable,
    AssistantSendErrorType.emptyResult => SemanticIcons.safetyLongTerm,
    AssistantSendErrorType.server => SemanticIcons.statusUnavailable,
    AssistantSendErrorType.dependency => SemanticIcons.statusUnavailable,
    AssistantSendErrorType.modelRejected => SemanticIcons.statusError,
    AssistantSendErrorType.unknown || null => SemanticIcons.statusError,
  };
}

String conversationTitle(
  BuildContext context,
  AssistantConversationSummary summary,
) {
  final title = summary.title?.trim();
  if (title != null && title.isNotEmpty) {
    return title;
  }
  return context.l10n.assistantUntitledConversation;
}

String conversationTimestampLabel(
  BuildContext context,
  AssistantConversationSummary summary,
) {
  final locale = Localizations.localeOf(context).toString();
  final value = summary.lastMessageAt ?? summary.updatedAt;
  final local = value.toLocal();
  return intl.DateFormat.MMMd(locale).add_Hm().format(local);
}

/// Title of a conversation day group: 今天 / 昨天 / a localized date.
///
/// [day] is a local midnight; callers bucket conversations by the local
/// calendar day of `updatedAt` (see `_groupByDay`).
String conversationDayGroupLabel(BuildContext context, DateTime day) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final l10n = context.l10n;

  if (day == today) {
    return l10n.assistantConversationTodayGroup;
  }
  // Built from the calendar date rather than `today - 24h`, which lands on the
  // wrong side of a DST shift.
  if (day == DateTime(now.year, now.month, now.day - 1)) {
    return l10n.assistantConversationYesterdayGroup;
  }

  final locale = Localizations.localeOf(context).toString();
  return intl.DateFormat.yMMMd(locale).format(day);
}

/// Trust tier of a knowledge-retrieval tool, used for source badges and the
/// low-trust hint on the source strip.
///
/// [hypergraph] is TypeDB-reorganized medicine knowledge (DrugBank + pathways).
/// It is its own tier — not labeled DrugBank, and not the open-corpus
/// [medicalQa] low-trust hint — because the graph is curated scientific
/// structure, not package-insert prose and not open Q&A.
enum AssistantKnowledgeSourceType { leaflet, drugbank, hypergraph, medicalQa }

/// Maps a tool id to its knowledge source tier, or null for non-knowledge
/// tools (record/sleep/profile reads, proposals, etc.).
///
/// [sourceTables] is the envelope's `source.tables` for that tool, when the
/// caller has it. It is only consulted for `search_cn_medicine_knowledge`,
/// which serves **two** tiers depending on its `source` argument: the backend
/// names its retrieval table `<workspace>:lightrag_chunks`, so the prefix
/// before `:` is the discriminator.
///
/// That tool defaults to [AssistantKnowledgeSourceType.medicalQa] when the
/// tables are missing or unrecognised (e.g. historical messages persisted
/// before the merge). That is deliberate: over-showing the low-trust hint on
/// package-insert content is a cosmetic inaccuracy, whereas dropping it on
/// open-corpus content would hide a safety-relevant warning.
///
/// The same fail-safe direction decides a *mixed* result: when one retrieval
/// covers both workspaces, the least-trusted workspace present is reported
/// (see [_lightragTierOf]) — showing the alert badge on package-insert
/// content is a cosmetic inaccuracy, missing it on open-corpus content would
/// hide a safety-relevant warning.
AssistantKnowledgeSourceType? knowledgeSourceTypeOf(
  String toolId, {
  List<String>? sourceTables,
}) {
  return switch (toolId) {
    'search_cn_knowledge' =>
      _lightragTierOf(sourceTables) ?? AssistantKnowledgeSourceType.medicalQa,
    'resolve_drugbank' ||
    'search_drugbank' ||
    'reason_ontology' => AssistantKnowledgeSourceType.drugbank,
    'query_hypergraph' => AssistantKnowledgeSourceType.hypergraph,
    _ => null,
  };
}

/// Resolves the LightRAG tier from `<workspace>:lightrag_chunks` table names.
///
/// A single retrieval can span **both** workspaces, so the whole list is
/// scanned and the *lowest* trust tier present wins — the same fail-safe
/// direction as the missing-tables default in [knowledgeSourceTypeOf].
/// Returning the first hit instead made the answer depend on the backend's
/// row order: `qa` before `leaflet` reported the package-insert content as
/// open corpus and *dropped* the safety-relevant warning, which is the one
/// failure mode the default above exists to prevent.
///
/// Ranking is explicit rather than the enum's declaration order, so a tier
/// inserted into [AssistantKnowledgeSourceType] later cannot silently change
/// which workspace wins.
AssistantKnowledgeSourceType? _lightragTierOf(List<String>? sourceTables) {
  if (sourceTables == null || sourceTables.isEmpty) {
    return null;
  }
  var lowest = 0;
  for (final table in sourceTables) {
    final rank = switch (table.split(':').first) {
      'leaflet' => 2,
      'qa' => 1,
      _ => 0,
    };
    // 0 means "unrecognised" and must not participate in the "lowest" choice:
    // a single junk row next to a real one leaves the real tier intact.
    if (rank != 0 && (lowest == 0 || rank < lowest)) {
      lowest = rank;
    }
  }
  return switch (lowest) {
    2 => AssistantKnowledgeSourceType.leaflet,
    1 => AssistantKnowledgeSourceType.medicalQa,
    _ => null,
  };
}
