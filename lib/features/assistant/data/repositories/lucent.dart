import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/assistant/data/datasources/assistant.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lucent.g.dart';

@riverpod
AssistantRemoteDataSource assistantRemoteDataSource(Ref ref) {
  final client = ref.watch(lucentClientProvider);
  final dio = ref.watch(lucentDioClientProvider).dio;
  return AssistantRemoteDataSource(
    api: client.assistant,
    filesApi: client.files,
    dio: dio,
  );
}

@riverpod
AssistantRepository assistantRepository(Ref ref) {
  final dataSource = ref.watch(assistantRemoteDataSourceProvider);
  return LucentAssistantRepository(dataSource: dataSource);
}

@riverpod
AssistantAttachmentsRepository assistantAttachmentsRepository(Ref ref) {
  final dataSource = ref.watch(assistantRemoteDataSourceProvider);
  return LucentAssistantRepository(dataSource: dataSource);
}

class LucentAssistantRepository
    implements AssistantRepository, AssistantAttachmentsRepository {
  LucentAssistantRepository({required this.dataSource});

  final AssistantRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, AssistantCapabilities> getCapabilities() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.getCapabilities();
      return _mapCapabilities(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AssistantConversation?> getLatestConversation() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.getLatestConversation();
      if (dto == null) {
        return null;
      }
      return _mapConversation(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<AssistantConversationSummary>>
  listRecentConversations() {
    return TaskEither.tryCatch(() async {
      final items = await dataSource.listRecentConversations();
      return items.map(_mapConversationSummary).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, AssistantConversation> openConversation(
    String conversationId,
  ) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.openConversation(conversationId);
      return _mapConversation(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, bool> clearLatestConversation() {
    return TaskEither.tryCatch(
      dataSource.clearLatestConversation,
      (error, stackTrace) => LucentErrorMapper.fromObject(error),
    );
  }

  @override
  TaskEither<LucentFailure, void> renameConversation({
    required String conversationId,
    required String title,
  }) {
    return TaskEither.tryCatch(() async {
      await dataSource.renameConversation(
        conversationId: conversationId,
        title: title,
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteConversation(String conversationId) {
    return TaskEither.tryCatch(() async {
      await dataSource.deleteConversation(conversationId);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, String?> confirmProposals({
    required String conversationId,
    required List<String> proposalIds,
    required String decision,
    String? note,
  }) {
    return TaskEither.tryCatch(
      () => dataSource.confirmProposals(
        conversationId: conversationId,
        proposalIds: proposalIds,
        decision: decision,
        note: note,
      ),
      (error, stackTrace) => LucentErrorMapper.fromObject(error),
    );
  }

  @override
  TaskEither<LucentFailure, AssistantAttachmentView> uploadImageAttachment({
    required Uint8List bytes,
    required String contentType,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.uploadImageAttachment(
        bytes: bytes,
        contentType: contentType,
      );
      return AssistantAttachmentView(
        id: dto.id,
        status: dto.status.value,
        contentType: dto.contentType,
        sizeBytes: dto.sizeBytes,
        url: dto.url,
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  Stream<AssistantGenerationEvent> streamMessages(
    List<AssistantMessage> messages, {
    String? conversationId,
  }) async* {
    final requestMessages = messages
        .map(
          (message) => lucent.StreamMessagesRequestMessages(
            role: switch (message.role) {
              AssistantMessageRole.user =>
                lucent.StreamMessagesRequestMessagesRoleEnum.user,
              AssistantMessageRole.assistant =>
                lucent.StreamMessagesRequestMessagesRoleEnum.assistant,
            },
            content: message.content,
            attachmentIds: message.attachmentIds.isEmpty
                ? null
                : message.attachmentIds,
          ),
        )
        .toList(growable: false);

    await for (final event in dataSource.streamMessages(
      messages: requestMessages,
      conversationId: conversationId,
    )) {
      switch (event) {
        case AssistantRemoteChunkEvent():
          yield AssistantGenerationChunkEvent(event.content);
        case AssistantRemoteResultEvent():
          yield AssistantGenerationResultEvent(
            conversationId: event.conversationId,
            message: AssistantMessage(
              role: AssistantMessageRole.assistant,
              content: event.content,
              usedTools: event.usedTools,
              createdAt: event.generatedAt,
              toolDetails: event.toolDetails
                  .map(_mapToolDetail)
                  .toList(growable: false),
              proposedActions: event.proposedActions
                  .map(_mapProposedActionFromJson)
                  .whereType<AssistantProposedAction>()
                  .toList(growable: false),
              toolApprovals: event.toolApprovals
                  .map(_mapToolApprovalFromJson)
                  .whereType<AssistantToolApproval>()
                  .toList(growable: false),
              generatedBy: _mapGeneratedByJson(event.generatedBy),
            ),
          );
      }
    }
  }

  @override
  Stream<AssistantGenerationEvent> regenerateLastMessage(
    String conversationId, {
    required void Function(String content) onChunk,
  }) async* {
    await for (final event in dataSource.regenerateLastMessage(
      conversationId: conversationId,
    )) {
      switch (event) {
        case AssistantRemoteChunkEvent():
          onChunk(event.content);
          yield AssistantGenerationChunkEvent(event.content);
        case AssistantRemoteResultEvent():
          yield AssistantGenerationResultEvent(
            conversationId: event.conversationId,
            message: AssistantMessage(
              role: AssistantMessageRole.assistant,
              content: event.content,
              usedTools: event.usedTools,
              createdAt: event.generatedAt,
              toolDetails: event.toolDetails
                  .map(_mapToolDetail)
                  .toList(growable: false),
              proposedActions: event.proposedActions
                  .map(_mapProposedActionFromJson)
                  .whereType<AssistantProposedAction>()
                  .toList(growable: false),
              toolApprovals: event.toolApprovals
                  .map(_mapToolApprovalFromJson)
                  .whereType<AssistantToolApproval>()
                  .toList(growable: false),
              generatedBy: _mapGeneratedByJson(event.generatedBy),
            ),
          );
      }
    }
  }

  AssistantCapabilities _mapCapabilities(
    lucent.AssistantCapabilitiesResponse dto,
  ) {
    return AssistantCapabilities(
      phase: dto.phase.value,
      assistantEnabled: dto.assistantEnabled,
      assistantMemoryEnabled: dto.assistantMemoryEnabled,
      assistantContext: AssistantContextAccess(
        healthProfile: dto.assistantContext.healthProfile,
        dailyRecords: dto.assistantContext.records,
        sleepRecords: dto.assistantContext.sleepRecords,
        currentMedicines: dto.assistantContext.currentMedicines,
      ),
      chatModelConfigured: dto.chatModelConfigured,
      interactiveChatReady: dto.interactiveChatReady,
      langGraphReady: dto.langGraphReady,
      streamingSupported: dto.streamingSupported,
      streamingTransport: dto.streamingTransport.value,
      markdownRenderingRecommended: dto.markdownRenderingRecommended,
      ragEnabled: dto.ragEnabled,
      memoryAvailable: dto.memoryAvailable,
      memoryUnavailableReason: dto.memoryUnavailableReason,
      deploymentNotices: dto.deploymentNotices
          .map(
            (notice) => AssistantDeploymentNotice(
              code: notice.code,
              message: notice.message,
            ),
          )
          .toList(growable: false),
      model: dto.model == null
          ? null
          : AssistantEffectiveModel(
              source: dto.model!.source_.value,
              providerName: dto.model!.providerName,
              modelId: dto.model!.modelId,
              modelName: dto.model!.modelName,
              reasoningEffort: dto.model!.reasoningEffort,
              availableEfforts: dto.model!.availableEfforts,
              defaultEffort: dto.model!.defaultEffort,
              inputModalities: dto.model!.capabilities.input
                  .map((value) => value.value)
                  .toList(growable: false),
              toolUse: dto.model!.capabilities.toolUse,
              structuredOutput: dto.model!.capabilities.structuredOutput.value,
              configVersion: dto.model!.configVersion,
              usable: dto.model!.usable,
              unavailableReason: dto.model!.unavailableReason,
            ),
      inputModalities: dto.inputModalities
          .map((value) => value.value)
          .toList(growable: false),
      tools: dto.tools
          .map(
            (tool) => AssistantToolCapability(
              id:
                  tool.name ==
                      lucent
                          .AssistantCapabilitiesResponseToolsNameEnum
                          .unknownDefaultOpenApi
                  ? ''
                  : tool.name.value,
              requiredContextSources: tool.requiredContextSources
                  .map((source) => source.value)
                  .toList(growable: false),
              permittedByUser: tool.permittedByUser,
              enabled: tool.enabled,
              implemented: tool.implemented,
              disabledReason: tool.disabledReason?.value,
              disabledMessage: tool.disabledMessage,
            ),
          )
          .toList(growable: false),
      externalServers: dto.externalServers
          .map(_mapExternalServer)
          .toList(growable: false),
      skills: dto.skills.map(_mapSkill).toList(growable: false),
      updatedAt: DateTime.tryParse(dto.updatedAt ?? ''),
    );
  }

  AssistantExternalServer _mapExternalServer(
    lucent.AssistantCapabilitiesResponseExternalServers dto,
  ) {
    return AssistantExternalServer(
      slug: dto.slug,
      displayName: dto.displayName,
      status: switch (dto.status) {
        lucent.AssistantCapabilitiesResponseExternalServersStatusEnum.ready =>
          AssistantExternalServerStatus.ready,
        lucent
            .AssistantCapabilitiesResponseExternalServersStatusEnum
            .unreachable =>
          AssistantExternalServerStatus.unreachable,
        lucent
            .AssistantCapabilitiesResponseExternalServersStatusEnum
            .authExpired =>
          AssistantExternalServerStatus.authExpired,
        lucent
            .AssistantCapabilitiesResponseExternalServersStatusEnum
            .needsAuth =>
          AssistantExternalServerStatus.needsAuth,
        lucent
            .AssistantCapabilitiesResponseExternalServersStatusEnum
            .unknownDefaultOpenApi =>
          AssistantExternalServerStatus.unknown,
      },
      tools: dto.tools
          .map(
            (tool) => AssistantExternalServerTool(
              name: tool.name,
              enabled: tool.enabled,
            ),
          )
          .toList(growable: false),
    );
  }

  AssistantSkillCapability _mapSkill(
    lucent.AssistantCapabilitiesResponseSkills dto,
  ) {
    return AssistantSkillCapability(
      slug: dto.slug,
      name: dto.name,
      description: dto.description,
      enabled: dto.enabled,
    );
  }

  AssistantConversation _mapConversation(lucent.AssistantConversationData dto) {
    return AssistantConversation(
      id: dto.id,
      title: dto.title?.toString(),
      status: dto.status.value,
      messages: dto.messages
          .map(_mapConversationMessage)
          .toList(growable: false),
      lastMessageAt: _parseDateTime(dto.lastMessageAt),
      createdAt: _parseDateTime(dto.createdAt) ?? clock.now(),
      updatedAt: _parseDateTime(dto.updatedAt) ?? clock.now(),
    );
  }

  AssistantConversationSummary _mapConversationSummary(
    lucent.AssistantConversationSummaryItem dto,
  ) {
    return AssistantConversationSummary(
      id: dto.id,
      title: dto.title?.toString(),
      status: dto.status.value,
      lastMessageAt: _parseDateTime(dto.lastMessageAt),
      createdAt: _parseDateTime(dto.createdAt) ?? clock.now(),
      updatedAt: _parseDateTime(dto.updatedAt) ?? clock.now(),
    );
  }

  AssistantMessage _mapConversationMessage(
    lucent.AssistantConversationDataMessages dto,
  ) {
    return AssistantMessage(
      role: switch (dto.role) {
        lucent.AssistantConversationDataMessagesRoleEnum.user =>
          AssistantMessageRole.user,
        lucent.AssistantConversationDataMessagesRoleEnum.assistant =>
          AssistantMessageRole.assistant,
        lucent
            .AssistantConversationDataMessagesRoleEnum
            .unknownDefaultOpenApi =>
          AssistantMessageRole.assistant,
      },
      content: dto.content,
      createdAt: _parseDateTime(dto.createdAt) ?? clock.now(),
      usedTools: dto.usedTools,
      attachmentIds: dto.attachmentIds,
      attachments: dto.attachments
          .map(
            (item) => AssistantAttachmentView(
              id: item.id,
              status: item.status.value,
              contentType: item.contentType,
              sizeBytes: item.sizeBytes,
              url: item.url,
            ),
          )
          .toList(growable: false),
      generatedBy: dto.generatedBy == null
          ? null
          : AssistantGeneratedBy(
              providerName: dto.generatedBy!.providerName,
              modelId: dto.generatedBy!.modelId,
              modelName: dto.generatedBy!.modelName,
              reasoningEffort: dto.generatedBy!.reasoningEffort,
            ),
      // Persisted conversations predate the SSE toolDetails field and never
      // carry it; history messages have no source strip details.
      toolDetails: const <AssistantToolDetail>[],
    );
  }

  AssistantGeneratedBy? _mapGeneratedByJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final providerName = json['providerName']?.toString();
    final modelId = json['modelId']?.toString();
    final modelName = json['modelName']?.toString();
    if (providerName == null || modelId == null || modelName == null) {
      return null;
    }
    return AssistantGeneratedBy(
      providerName: providerName,
      modelId: modelId,
      modelName: modelName,
      reasoningEffort: json['reasoningEffort']?.toString(),
    );
  }

  AssistantToolDetail _mapToolDetail(Map<String, dynamic> json) {
    final coverage = _mapStringKeyedMap(json['coverage']);
    final confidence = _mapStringKeyedMap(json['confidence']);
    final source = _mapStringKeyedMap(json['source']);
    return AssistantToolDetail(
      name: json['name']?.toString() ?? '',
      label: json['label']?.toString(),
      coverageStatus: coverage?['status']?.toString(),
      coverageReason: coverage?['reason']?.toString(),
      confidenceLevel: confidence?['level']?.toString(),
      confidenceReason: confidence?['reason']?.toString(),
      ambiguities: switch (json['ambiguities']) {
        final List<Object?> items =>
          items.map((item) => item.toString()).toList(growable: false),
        _ => const <String>[],
      },
      sourceTool: source?['tool']?.toString(),
      sourceGeneratedAt: source?['generatedAt']?.toString(),
      sourceTables: switch (source?['tables']) {
        final List<Object?> items =>
          items.map((item) => item.toString()).toList(growable: false),
        _ => const <String>[],
      },
      // F-14:摘要工具(如 get_today_summary_by_date)的置信度说明与数据源版本,
      // 后端 buildToolDetails 可选透传;缺失时保持 null,来源条不渲染。
      confidenceNote: json['confidenceNote']?.toString(),
      sourceVersion: json['sourceVersion']?.toString(),
      disclaimer: json['disclaimer']?.toString(),
      citations: _mapCitations(json['citations']),
    );
  }

  /// 溯源引用列表。缺字段或形状不对时返回空表——引用区整块不渲染,
  /// 而不是让一条坏引用把整张工具卡打掉。
  ///
  /// 容错不等于静默:每一条被丢弃的引用都写一条 debug 日志(带原因与原始值),
  /// 后端把 `id` 改名或把 `citations` 改成非列表时,开发者能在日志里定位,
  /// 而不是只看到来源条少了一块。
  List<AssistantToolCitation> _mapCitations(Object? value) {
    if (value == null) {
      return const <AssistantToolCitation>[];
    }
    if (value is! List) {
      appLog.debug(
        'AssistantRepository.citations: expected a list, got '
        '${value.runtimeType}',
      );
      return const <AssistantToolCitation>[];
    }
    final citations = <AssistantToolCitation>[];
    for (final item in value) {
      final map = _mapStringKeyedMap(item);
      if (map == null) {
        appLog.debug(
          'AssistantRepository.citations: skipping non-map item '
          '(${item.runtimeType}): $item',
        );
        continue;
      }
      final id = map['id']?.toString() ?? '';
      if (id.isEmpty) {
        appLog.debug(
          'AssistantRepository.citations: skipping entry without an id: $map',
        );
        continue;
      }
      citations.add(
        AssistantToolCitation(
          id: id,
          entityType: map['entityType']?.toString(),
          sourceDocument: map['sourceDocument']?.toString(),
          sourceLocation: map['sourceLocation']?.toString(),
          sourceQuote: map['sourceQuote']?.toString(),
          agentId: map['agentId']?.toString(),
          confidence: switch (map['confidence']) {
            final num value => value.toDouble(),
            _ => null,
          },
          sequenceId: switch (map['sequenceId']) {
            final num value => value.toInt(),
            _ => null,
          },
          checksum: map['checksum']?.toString(),
        ),
      );
    }
    return List<AssistantToolCitation>.unmodifiable(citations);
  }

  AssistantToolApproval? _mapToolApprovalFromJson(Map<String, dynamic> json) {
    final approvalId = json['approvalId']?.toString() ?? '';
    if (approvalId.isEmpty) return null;
    final summary = json['summary']?.toString() ?? '';
    if (summary.isEmpty) return null;
    return AssistantToolApproval(
      approvalId: approvalId,
      toolName: json['toolName']?.toString() ?? '',
      summary: summary,
      fingerprint: json['fingerprint']?.toString(),
      kind: json['kind']?.toString(),
    );
  }

  AssistantProposedAction? _mapProposedActionFromJson(
    Map<String, dynamic> json,
  ) {
    final type = AssistantProposedActionType.fromValue(
      json['type']?.toString() ?? '',
    );
    if (type == null) {
      return null;
    }

    final payload = _mapProposalPayload(type, json['payload']);
    if (payload == null) {
      return null;
    }

    final previewFields = switch (json['previewFields']) {
      final List<Object?> items =>
        items
            .whereType<Map>()
            .map(
              (item) => AssistantProposalPreviewField(
                label: item['label']?.toString() ?? '',
                value: item['value']?.toString() ?? '',
              ),
            )
            .toList(growable: false),
      _ => const <AssistantProposalPreviewField>[],
    };

    final targetJson = _mapStringKeyedMap(json['target']);
    final target = AssistantProposalTarget(
      kind: targetJson?['kind']?.toString() ?? 'unknown',
      label: targetJson?['label']?.toString() ?? '',
      recordId: targetJson?['recordId']?.toString(),
      settingKeys: switch (targetJson?['settingKeys']) {
        final List<Object?> items =>
          items.map((item) => item.toString()).toList(growable: false),
        _ => const <String>[],
      },
      matchedBy: switch (targetJson?['matchedBy']) {
        final List<Object?> items =>
          items.map((item) => item.toString()).toList(growable: false),
        _ => const <String>[],
      },
      snapshot: _mapStringKeyedMap(targetJson?['snapshot']),
    );

    final constraints = switch (json['constraints']) {
      final List<Object?> items =>
        items.map((item) => item.toString()).toList(growable: false),
      _ => const <String>[],
    };

    final payloadVersion = switch (json['payloadVersion']) {
      final int value => value,
      final num value => value.toInt(),
      _ => 1,
    };

    return AssistantProposedAction(
      id: json['id']?.toString() ?? '',
      type: type,
      title: json['title']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      reason: json['reason']?.toString(),
      previewFields: previewFields,
      target: target,
      constraints: constraints,
      expiresAt: _parseDateTime(json['expiresAt']),
      payloadVersion: payloadVersion,
      payload: payload,
      confirmationRequired: json['confirmationRequired'] != false,
      backendStatus: json['status']?.toString() ?? 'proposed',
    );
  }

  AssistantProposalPayload? _mapProposalPayload(
    AssistantProposedActionType type,
    Object? rawPayload,
  ) {
    final payload = _mapStringKeyedMap(rawPayload);
    if (payload == null) {
      return null;
    }

    switch (type) {
      case AssistantProposedActionType.createDailyRecord:
        final draft = _mapStringKeyedMap(payload['draft']);
        final kind = draft?['kind']?.toString();
        final occurredAt = draft?['occurredAt']?.toString();
        if (draft == null || kind == null || occurredAt == null) {
          return null;
        }
        return AssistantCreateDailyRecordProposalPayload(
          draft: AssistantCreateDailyRecordDraft(
            kind: kind,
            occurredAt: occurredAt,
            title: draft['title']?.toString(),
            value: draft['value']?.toString(),
            unit: draft['unit']?.toString(),
            note: draft['note']?.toString(),
            payload: _mapStringKeyedMap(draft['payload']),
          ),
        );
      case AssistantProposedActionType.updateDailyRecord:
        final recordId = payload['recordId']?.toString();
        final draft = _mapStringKeyedMap(payload['draft']);
        if (recordId == null || draft == null) {
          return null;
        }
        return AssistantUpdateDailyRecordProposalPayload(
          recordId: recordId,
          draft: draft,
        );
      case AssistantProposedActionType.deleteDailyRecord:
        final recordId = payload['recordId']?.toString();
        if (recordId == null) {
          return null;
        }
        return AssistantDeleteDailyRecordProposalPayload(recordId: recordId);
      case AssistantProposedActionType.updateUserSettings:
        final draft = _mapStringKeyedMap(payload['draft']);
        if (draft == null) {
          return null;
        }
        final context = _mapStringKeyedMap(draft['assistantContext']);
        return AssistantUpdateUserSettingsProposalPayload(
          draft: AssistantUpdateUserSettingsDraft(
            assistantEnabled: draft['assistantEnabled'] as bool?,
            assistantMemoryEnabled: draft['assistantMemoryEnabled'] as bool?,
            assistantContext: context == null
                ? null
                : AssistantContextAccess(
                    healthProfile: context['healthProfile'] as bool? ?? false,
                    dailyRecords: context['records'] as bool? ?? false,
                    sleepRecords: context['sleepRecords'] as bool? ?? false,
                    currentMedicines:
                        context['currentMedicines'] as bool? ?? false,
                  ),
          ),
        );
    }
  }

  Map<String, dynamic>? _mapStringKeyedMap(Object? raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  DateTime? _parseDateTime(Object? raw) {
    if (raw == null) {
      return null;
    }
    return DateTime.tryParse(raw.toString());
  }
}
