import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';

@immutable
class AssistantContextAccess {
  const AssistantContextAccess({
    required this.healthProfile,
    required this.dailyRecords,
    required this.sleepRecords,
    required this.currentMedicines,
  });

  final bool healthProfile;
  final bool dailyRecords;
  final bool sleepRecords;
  final bool currentMedicines;

  int get enabledCount => <bool>[
    healthProfile,
    dailyRecords,
    sleepRecords,
    currentMedicines,
  ].where((value) => value).length;

  /// Total number of context sources.
  int get total => 4;
}

@immutable
class AssistantToolCapability {
  const AssistantToolCapability({
    required this.id,
    required this.requiredContextSources,
    required this.permittedByUser,
    required this.enabled,
    required this.implemented,
    required this.disabledReason,
    this.disabledMessage,
  });

  final String id;
  final List<String> requiredContextSources;
  final bool permittedByUser;
  final bool enabled;
  final bool implemented;
  final String? disabledReason;
  final String? disabledMessage;
}

@immutable
class AssistantDeploymentNotice {
  const AssistantDeploymentNotice({required this.code, required this.message});

  final String code;
  final String message;
}

/// Read model for an MCP / external connector tool under capabilities.
@immutable
class AssistantExternalServerTool {
  const AssistantExternalServerTool({
    required this.name,
    required this.enabled,
  });

  final String name;
  final bool enabled;
}

/// Connector readiness reported by the capabilities endpoint.
enum AssistantExternalServerStatus {
  ready,
  unreachable,
  authExpired,
  needsAuth,
  unknown,
}

/// Read model for an installed external connector and its tools.
@immutable
class AssistantExternalServer {
  const AssistantExternalServer({
    required this.slug,
    required this.displayName,
    required this.status,
    required this.tools,
  });

  final String slug;
  final String displayName;
  final AssistantExternalServerStatus status;
  final List<AssistantExternalServerTool> tools;

  int get toolCount => tools.length;

  int get enabledToolCount => tools.where((tool) => tool.enabled).length;

  bool get isReady => status == AssistantExternalServerStatus.ready;
}

/// Read model for an installed assistant skill.
@immutable
class AssistantSkillCapability {
  const AssistantSkillCapability({
    required this.slug,
    required this.name,
    required this.description,
    required this.enabled,
  });

  final String slug;
  final String name;
  final String description;
  final bool enabled;
}

@immutable
class AssistantCapabilities {
  const AssistantCapabilities({
    required this.phase,
    required this.assistantEnabled,
    required this.assistantMemoryEnabled,
    required this.assistantContext,
    required this.chatModelConfigured,
    required this.interactiveChatReady,
    required this.langGraphReady,
    required this.streamingSupported,
    required this.streamingTransport,
    required this.markdownRenderingRecommended,
    required this.ragEnabled,
    this.memoryAvailable = false,
    this.memoryUnavailableReason,
    this.deploymentNotices = const <AssistantDeploymentNotice>[],
    required this.tools,
    this.externalServers = const <AssistantExternalServer>[],
    this.skills = const <AssistantSkillCapability>[],
    this.model,
    this.inputModalities = const <String>[],
    required this.updatedAt,
  });

  final String phase;
  final bool assistantEnabled;
  final bool assistantMemoryEnabled;
  final AssistantContextAccess assistantContext;
  final bool chatModelConfigured;
  final bool interactiveChatReady;
  final bool langGraphReady;
  final bool streamingSupported;
  final String streamingTransport;
  final bool markdownRenderingRecommended;
  final bool ragEnabled;
  final bool memoryAvailable;

  /// Stable code (e.g. memory_disabled); localize in presentation, never show raw.
  final String? memoryUnavailableReason;
  final List<AssistantDeploymentNotice> deploymentNotices;
  final List<AssistantToolCapability> tools;
  final List<AssistantExternalServer> externalServers;
  final List<AssistantSkillCapability> skills;
  final AssistantEffectiveModel? model;
  final List<String> inputModalities;
  final DateTime? updatedAt;

  bool get canSendMessages =>
      assistantEnabled &&
      chatModelConfigured &&
      interactiveChatReady &&
      streamingSupported;

  int get enabledToolCount => tools.where((tool) => tool.enabled).length;

  bool get hasExternalSources =>
      externalServers.isNotEmpty || skills.isNotEmpty;

  bool get supportsImages => inputModalities.contains('image');

  /// Effective model display name for the chat selector / status.
  String? get currentModelName => model?.modelName ?? model?.modelId;
}

enum AssistantMessageRole { user, assistant }

enum AssistantProposalExecutionState {
  pending,
  executing,
  confirmed,
  dismissed,
  failed,
}

enum AssistantProposedActionType {
  createDailyRecord('create_daily_record'),
  updateDailyRecord('update_daily_record'),
  deleteDailyRecord('delete_daily_record'),
  updateUserSettings('update_user_settings');

  const AssistantProposedActionType(this.value);

  final String value;

  static AssistantProposedActionType? fromValue(String raw) {
    for (final value in values) {
      if (value.value == raw) {
        return value;
      }
    }
    return null;
  }
}

@immutable
class AssistantProposalPreviewField {
  const AssistantProposalPreviewField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

@immutable
class AssistantProposalTarget {
  const AssistantProposalTarget({
    required this.kind,
    required this.label,
    this.recordId,
    this.settingKeys = const <String>[],
    this.matchedBy = const <String>[],
    this.snapshot,
  });

  final String kind;
  final String label;
  final String? recordId;
  final List<String> settingKeys;
  final List<String> matchedBy;
  final Map<String, dynamic>? snapshot;
}

sealed class AssistantProposalPayload {
  const AssistantProposalPayload(this.type);

  final AssistantProposedActionType type;
}

@immutable
class AssistantCreateDailyRecordDraft {
  const AssistantCreateDailyRecordDraft({
    required this.kind,
    required this.occurredAt,
    required this.title,
    required this.value,
    required this.unit,
    required this.note,
    required this.payload,
  });

  final String kind;
  final String occurredAt;
  final String? title;
  final String? value;
  final String? unit;
  final String? note;
  final Map<String, dynamic>? payload;
}

class AssistantCreateDailyRecordProposalPayload
    extends AssistantProposalPayload {
  const AssistantCreateDailyRecordProposalPayload({required this.draft})
    : super(AssistantProposedActionType.createDailyRecord);

  final AssistantCreateDailyRecordDraft draft;
}

class AssistantUpdateDailyRecordProposalPayload
    extends AssistantProposalPayload {
  const AssistantUpdateDailyRecordProposalPayload({
    required this.recordId,
    required this.draft,
  }) : super(AssistantProposedActionType.updateDailyRecord);

  final String recordId;
  final Map<String, dynamic> draft;

  bool get hasOccurredAt => draft.containsKey('occurredAt');
  bool get hasTitle => draft.containsKey('title');
  bool get hasValue => draft.containsKey('value');
  bool get hasUnit => draft.containsKey('unit');
  bool get hasNote => draft.containsKey('note');
  bool get hasPayload => draft.containsKey('payload');

  String? get occurredAt => draft['occurredAt']?.toString();
  String? get title => draft['title']?.toString();
  String? get value => draft['value']?.toString();
  String? get unit => draft['unit']?.toString();
  String? get note => draft['note']?.toString();
  Map<String, dynamic>? get payload => switch (draft['payload']) {
    final Map<Object?, Object?> raw => raw.map(
      (key, value) => MapEntry(key.toString(), value),
    ),
    _ => null,
  };
}

class AssistantDeleteDailyRecordProposalPayload
    extends AssistantProposalPayload {
  const AssistantDeleteDailyRecordProposalPayload({required this.recordId})
    : super(AssistantProposedActionType.deleteDailyRecord);

  final String recordId;
}

@immutable
class AssistantUpdateUserSettingsDraft {
  const AssistantUpdateUserSettingsDraft({
    this.assistantEnabled,
    this.assistantMemoryEnabled,
    this.assistantContext,
  });

  final bool? assistantEnabled;
  final bool? assistantMemoryEnabled;
  final AssistantContextAccess? assistantContext;

  bool get isEmpty =>
      assistantEnabled == null &&
      assistantMemoryEnabled == null &&
      assistantContext == null;
}

class AssistantUpdateUserSettingsProposalPayload
    extends AssistantProposalPayload {
  const AssistantUpdateUserSettingsProposalPayload({required this.draft})
    : super(AssistantProposedActionType.updateUserSettings);

  final AssistantUpdateUserSettingsDraft draft;
}

@freezed
abstract class AssistantProposedAction with _$AssistantProposedAction {
  const AssistantProposedAction._();

  const factory AssistantProposedAction({
    required String id,
    required AssistantProposedActionType type,
    required String title,
    required String summary,
    required String? reason,
    required List<AssistantProposalPreviewField> previewFields,
    required AssistantProposalTarget target,
    required List<String> constraints,
    required DateTime? expiresAt,
    required int payloadVersion,
    required AssistantProposalPayload payload,
    @Default(true) bool confirmationRequired,
    @Default('proposed') String backendStatus,
    @Default(AssistantProposalExecutionState.pending)
    AssistantProposalExecutionState executionState,
    String? executionError,
  }) = _AssistantProposedAction;

  bool get isExpired {
    final e = expiresAt;
    return e != null && e.isBefore(clock.now());
  }

  bool get isVisible =>
      executionState != AssistantProposalExecutionState.dismissed;
  bool get isActionable =>
      !isExpired &&
      (executionState == AssistantProposalExecutionState.pending ||
          executionState == AssistantProposalExecutionState.failed);
}

@freezed
abstract class AssistantToolDetail with _$AssistantToolDetail {
  const factory AssistantToolDetail({
    required String name,
    String? label,
    String? coverageStatus,
    String? coverageReason,
    String? confidenceLevel,
    String? confidenceReason,
    @Default(<String>[]) List<String> ambiguities,
    String? sourceTool,
    String? sourceGeneratedAt,
    @Default(<String>[]) List<String> sourceTables,
    String? disclaimer,
    // F-14:摘要工具(如 get_today_summary_by_date)的置信度说明与数据源版本。
    // 后端 buildToolDetails 可选透传;无数据时为 null,来源条不渲染该行。
    String? confidenceNote,
    String? sourceVersion,
    // 溯源引用:本体推理(reason_over_ontology)为每条行返回其所依赖断言的
    // 可回溯 id。其它工具无此字段;列表为空时来源条不渲染引用区。
    @Default(<AssistantToolCitation>[]) List<AssistantToolCitation> citations,
  }) = _AssistantToolDetail;
}

/// 一条溯源引用。
///
/// [id] 形如 `lucent:drugbank_drugs/DB00004/drug_interactions/DB14766`:它指向
/// 来源表与来源行,所以引用本身就是可核对的凭据,而不是一句"来自 DrugBank"。
/// [sourceQuote] 是来源原文,[checksum] 指回导入期写入的哈希链。
@freezed
abstract class AssistantToolCitation with _$AssistantToolCitation {
  const factory AssistantToolCitation({
    required String id,
    String? entityType,
    String? sourceDocument,
    String? sourceLocation,
    String? sourceQuote,
    String? agentId,
    double? confidence,
    int? sequenceId,
    String? checksum,
  }) = _AssistantToolCitation;
}

/// Server-issued runner/connector tool approval shown as an in-chat card.
@immutable
class AssistantToolApproval {
  const AssistantToolApproval({
    required this.approvalId,
    required this.toolName,
    required this.summary,
    this.fingerprint,
    this.kind,
    this.executionState = AssistantToolApprovalExecutionState.pending,
  });

  final String approvalId;
  final String toolName;
  final String summary;
  final String? fingerprint;
  final String? kind;
  final AssistantToolApprovalExecutionState executionState;

  bool get isActionable =>
      executionState == AssistantToolApprovalExecutionState.pending ||
      executionState == AssistantToolApprovalExecutionState.failed;

  AssistantToolApproval copyWith({
    AssistantToolApprovalExecutionState? executionState,
  }) {
    return AssistantToolApproval(
      approvalId: approvalId,
      toolName: toolName,
      summary: summary,
      fingerprint: fingerprint,
      kind: kind,
      executionState: executionState ?? this.executionState,
    );
  }
}

enum AssistantToolApprovalExecutionState { pending, allowed, denied, failed }

enum AssistantToolApprovalDecision { allowOnce, allowAlways, deny }

@freezed
abstract class AssistantMessage with _$AssistantMessage {
  const factory AssistantMessage({
    required AssistantMessageRole role,
    required String content,
    required DateTime createdAt,
    @Default(<String>[]) List<String> usedTools,
    @Default(<AssistantToolDetail>[]) List<AssistantToolDetail> toolDetails,
    @Default(<AssistantProposedAction>[])
    List<AssistantProposedAction> proposedActions,
    @Default(<AssistantToolApproval>[])
    List<AssistantToolApproval> toolApprovals,
    @Default(<String>[]) List<String> attachmentIds,
    @Default(<AssistantAttachmentView>[])
    List<AssistantAttachmentView> attachments,
    AssistantGeneratedBy? generatedBy,
    // F-5b 旧回答灰态:重新生成成功后,被替换的旧回答标记为 true,气泡整体
    // 置灰并显示「已替换」标签。这是当前会话内的本地展示状态:不持久化、
    // 不随历史会话恢复、不回传后端,重新加载会话后所有消息回到 false。
    @Default(false) bool replaced,
  }) = _AssistantMessage;
}

@immutable
class AssistantConversation {
  const AssistantConversation({
    required this.id,
    required this.title,
    required this.status,
    required this.messages,
    required this.lastMessageAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? title;
  final String status;
  final List<AssistantMessage> messages;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

@immutable
class AssistantConversationSummary {
  const AssistantConversationSummary({
    required this.id,
    required this.title,
    required this.status,
    required this.lastMessageAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? title;
  final String status;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

@immutable
class AssistantEffectiveModel {
  const AssistantEffectiveModel({
    required this.source,
    required this.providerName,
    required this.modelId,
    required this.modelName,
    required this.reasoningEffort,
    required this.availableEfforts,
    required this.defaultEffort,
    required this.inputModalities,
    required this.toolUse,
    required this.structuredOutput,
    required this.configVersion,
    required this.usable,
    required this.unavailableReason,
  });

  final String source;
  final String? providerName;
  final String? modelId;
  final String? modelName;
  final String? reasoningEffort;
  final List<String> availableEfforts;
  final String? defaultEffort;
  final List<String> inputModalities;
  final bool toolUse;
  final String structuredOutput;
  final String? configVersion;
  final bool usable;
  final String? unavailableReason;

  bool get supportsImages => inputModalities.contains('image');
}

@immutable
class AssistantGeneratedBy {
  const AssistantGeneratedBy({
    required this.providerName,
    required this.modelId,
    required this.modelName,
    required this.reasoningEffort,
  });

  final String providerName;
  final String modelId;
  final String modelName;
  final String? reasoningEffort;
}

@immutable
class AssistantAttachmentView {
  const AssistantAttachmentView({
    required this.id,
    required this.status,
    required this.contentType,
    required this.sizeBytes,
    required this.url,
  });

  final String id;
  final String status;
  final String? contentType;
  final int? sizeBytes;
  final String? url;

  bool get isReady => status == 'ready' && url != null;
}

enum AssistantPendingImageStatus { uploading, ready, failed }

/// A picked image in the composer before/while it is uploaded as a private
/// attachment. [bytes] stay in memory for the thumbnail and for retry; they
/// are never persisted or logged.
@immutable
class AssistantPendingImage {
  const AssistantPendingImage({
    required this.localId,
    required this.bytes,
    required this.contentType,
    required this.status,
    this.attachmentId,
    this.url,
  });

  final String localId;
  final Uint8List bytes;
  final String contentType;
  final AssistantPendingImageStatus status;
  final String? attachmentId;
  final String? url;

  int get sizeBytes => bytes.length;

  bool get isReady =>
      status == AssistantPendingImageStatus.ready &&
      attachmentId != null &&
      url != null;

  AssistantAttachmentView? toAttachmentView() {
    final id = attachmentId;
    final viewUrl = url;
    if (!isReady || id == null || viewUrl == null) return null;
    return AssistantAttachmentView(
      id: id,
      status: 'ready',
      contentType: contentType,
      sizeBytes: sizeBytes,
      url: viewUrl,
    );
  }

  AssistantPendingImage copyWith({
    AssistantPendingImageStatus? status,
    String? attachmentId,
    String? url,
  }) {
    return AssistantPendingImage(
      localId: localId,
      bytes: bytes,
      contentType: contentType,
      status: status ?? this.status,
      attachmentId: attachmentId ?? this.attachmentId,
      url: url ?? this.url,
    );
  }
}

/// Why an image could not be added to the composer.
enum AssistantImageAddFailure {
  unsupportedModel,
  tooMany,
  tooLarge,
  unsupportedType,
}
