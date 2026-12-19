import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' as intl;
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/widgets/dialogs/capabilities_panel.dart';
import 'package:luminous/features/assistant/presentation/widgets/dialogs/conversation_drawer.dart';
import 'package:luminous/features/assistant/presentation/widgets/dialogs/conversation_drawer_state.dart';
import 'package:luminous/features/assistant/presentation/widgets/disclaimer_bar.dart';
import 'package:luminous/features/assistant/presentation/widgets/sections/above_composer.dart';
import 'package:luminous/features/assistant/presentation/widgets/shared/chips.dart';
import 'package:luminous/features/assistant/presentation/widgets/shared/loading_view.dart';
import 'package:luminous/features/assistant/presentation/widgets/shared/proposal_card.dart';
import 'package:luminous/features/assistant/presentation/widgets/source_strip.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

Widget _shell(Widget child) {
  return TestForuiApp(home: Scaffold(body: child));
}

const _disclaimerText = 'AI 回答仅供参考，不构成医疗建议；用药调整请咨询医生';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  group('AssistantToolChip', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(
        _shell(const AssistantToolChip(label: 'Today Records')),
      );
      expect(find.text('Today Records'), findsOneWidget);
    });
  });

  group('AssistantDisclaimerBar', () {
    testWidgets('renders nothing for empty text', (tester) async {
      await tester.pumpWidget(_shell(const AssistantDisclaimerBar(text: '')));
      expect(find.byType(AssistantDisclaimerBar), findsOneWidget);
      expect(find.text(''), findsNothing);
    });

    testWidgets('renders single-line disclaimer text', (tester) async {
      await tester.pumpWidget(
        _shell(const AssistantDisclaimerBar(text: _disclaimerText)),
      );
      final text = tester.widget<Text>(find.text(_disclaimerText));
      expect(text.maxLines, 1);
    });
  });

  group('AssistantLoadingView', () {
    testWidgets('renders', (tester) async {
      await tester.pumpWidget(
        _shell(
          const SizedBox(
            height: 800,
            child: SingleChildScrollView(child: AssistantLoadingView()),
          ),
        ),
      );
      expect(find.byType(AssistantLoadingView), findsOneWidget);
    });
  });

  group('AssistantProposalCard', () {
    AssistantProposedAction proposal({
      required String id,
      required DateTime? expiresAt,
    }) {
      return AssistantProposedAction(
        id: id,
        type: AssistantProposedActionType.createDailyRecord,
        title: '保存这条记录',
        summary: '准备保存一条 water 记录。',
        reason: null,
        previewFields: const <AssistantProposalPreviewField>[],
        target: const AssistantProposalTarget(
          kind: 'daily_record_draft',
          label: 'water',
        ),
        constraints: const <String>[],
        expiresAt: expiresAt,
        payloadVersion: 1,
        payload: const AssistantCreateDailyRecordProposalPayload(
          draft: AssistantCreateDailyRecordDraft(
            kind: 'water',
            occurredAt: '2026-06-18',
            title: null,
            value: '300',
            unit: 'ml',
            note: null,
            payload: null,
          ),
        ),
      );
    }

    testWidgets(
      'expired proposal shows a regenerate button that forwards ids',
      (tester) async {
        final expired = proposal(
          id: 'proposal-expired',
          expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
        );
        String? capturedMessageId;
        String? capturedProposalId;

        await tester.pumpWidget(
          _shell(
            AssistantProposalCard(
              messageId: 'msg-1',
              proposal: expired,
              onConfirmProposal: null,
              onDismissProposal: null,
              onRegenerateProposal:
                  ({required messageId, required proposalId}) {
                    capturedMessageId = messageId;
                    capturedProposalId = proposalId;
                  },
            ),
          ),
        );

        final button = find.byKey(
          const Key('assistant-proposal-regenerate-proposal-expired'),
        );
        expect(button, findsOneWidget);
        expect(find.text('重新生成'), findsOneWidget);

        await tester.tap(button);
        await tester.pump(const Duration(milliseconds: 200));

        expect(capturedMessageId, 'msg-1');
        expect(capturedProposalId, 'proposal-expired');
      },
    );

    testWidgets('non-expired proposal does not show a regenerate button', (
      tester,
    ) async {
      final active = proposal(
        id: 'proposal-active',
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      );

      await tester.pumpWidget(
        _shell(
          AssistantProposalCard(
            messageId: 'msg-2',
            proposal: active,
            onConfirmProposal: null,
            onDismissProposal: null,
            onRegenerateProposal:
                ({required messageId, required proposalId}) {},
          ),
        ),
      );

      expect(
        find.byKey(const Key('assistant-proposal-regenerate-proposal-active')),
        findsNothing,
      );
      expect(find.text('重新生成'), findsNothing);
    });
  });

  group('AssistantSourceStrip', () {
    testWidgets('renders nothing when usedTools is empty', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>[],
            toolDetails: <AssistantToolDetail>[],
          ),
        ),
      );

      expect(find.byKey(const Key('assistant-source-strip')), findsNothing);
      expect(find.textContaining('参考来源:'), findsNothing);
    });

    testWidgets('collapsed state lists localized tool names', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['search_cn_knowledge', 'resolve_drugbank'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'search_cn_knowledge',
                sourceTables: <String>['leaflet:lightrag_chunks'],
              ),
            ],
          ),
        ),
      );

      expect(find.textContaining('参考来源:'), findsOneWidget);
      expect(find.textContaining('中医药知识检索'), findsOneWidget);
      expect(find.textContaining('DrugBank 实体定位'), findsOneWidget);
      expect(find.byKey(const Key('assistant-source-tool-')), findsNothing);
    });

    testWidgets('appends label to tool name when present', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['search_cn_knowledge'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'search_cn_knowledge',
                label: '布洛芬缓释胶囊',
                sourceTables: <String>['leaflet:lightrag_chunks'],
              ),
            ],
          ),
        ),
      );

      expect(find.textContaining('参考来源: 中医药知识检索(布洛芬缓释胶囊)'), findsOneWidget);
    });

    testWidgets('expands to show envelope fields', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['search_cn_knowledge'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'search_cn_knowledge',
                label: '布洛芬缓释胶囊',
                coverageStatus: 'complete',
                coverageReason: null,
                confidenceLevel: 'high',
                confidenceReason: '向量检索命中',
                ambiguities: <String>['候选A', '候选B'],
                sourceTool: 'search_cn_knowledge',
                sourceGeneratedAt: '2026-08-17T10:00:00.000Z',
                sourceTables: <String>['leaflet:lightrag_chunks'],
                disclaimer: '仅供参考，不构成诊疗建议。',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.textContaining('覆盖: 完整'), findsOneWidget);
      expect(find.textContaining('置信: 高 向量检索命中'), findsOneWidget);
      expect(find.textContaining('不确定项: 候选A, 候选B'), findsOneWidget);
      expect(
        find.textContaining('来源: leaflet:lightrag_chunks'),
        findsOneWidget,
      );
      expect(find.textContaining('生成时间: '), findsOneWidget);
      expect(find.text('仅供参考，不构成诊疗建议。'), findsOneWidget);
    });

    testWidgets('renders provenance citations when the tool returned them', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['reason_ontology'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'reason_ontology',
                sourceTables: <String>['lucent_graph (Apache AGE)'],
                citations: <AssistantToolCitation>[
                  AssistantToolCitation(
                    id: 'lucent:drugbank_drugs/DB00682/drug_interactions/DB00945',
                    sourceDocument: 'lucent.drugbank_drugs.drug_interactions',
                    sourceLocation: 'drugbank_id=DB00682, drugbankId=DB00945',
                    sourceQuote: '出血风险可能升高。',
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.text('溯源引用'), findsOneWidget);
      expect(find.text('出血风险可能升高。'), findsOneWidget);
      expect(
        find.text(
          'lucent.drugbank_drugs.drug_interactions · '
          'drugbank_id=DB00682, drugbankId=DB00945',
        ),
        findsOneWidget,
      );
      expect(
        find.text('lucent:drugbank_drugs/DB00682/drug_interactions/DB00945'),
        findsOneWidget,
      );
    });

    testWidgets('omits the citations section when there are none', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_user_profile'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'get_user_profile',
                sourceTables: <String>['users'],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.text('溯源引用'), findsNothing);
    });

    testWidgets('shows placeholder when tool has no details', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_user_profile'],
            toolDetails: <AssistantToolDetail>[],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.text('该消息的工具详情暂不可用'), findsOneWidget);
    });

    testWidgets('shows badges for the three knowledge tiers', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['search_cn_knowledge', 'resolve_drugbank'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'search_cn_knowledge',
                sourceTables: <String>['leaflet:lightrag_chunks'],
              ),
            ],
          ),
        ),
      );

      expect(find.text('说明书'), findsOneWidget);
      expect(find.text('DrugBank'), findsOneWidget);
      expect(find.text('医疗问答'), findsNothing);
    });

    testWidgets(
      'query_hypergraph shows hypergraph badge without low-trust hint',
      (tester) async {
        await tester.pumpWidget(
          _shell(
            const AssistantSourceStrip(
              usedTools: <String>['query_hypergraph'],
              toolDetails: <AssistantToolDetail>[
                AssistantToolDetail(name: 'query_hypergraph'),
              ],
            ),
          ),
        );

        // 工具显示名与来源徽标共用「药品知识超图」文案。
        expect(find.text('药品知识超图'), findsWidgets);
        expect(find.text('DrugBank'), findsNothing);
        expect(find.text('医疗问答'), findsNothing);
        expect(find.text('低可信教育参考'), findsNothing);
      },
    );

    testWidgets('shows low-trust hint in collapsed state for medical QA tool', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['search_cn_knowledge'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'search_cn_knowledge',
                sourceTables: <String>['qa:lightrag_chunks'],
              ),
            ],
          ),
        ),
      );

      expect(find.text('低可信教育参考'), findsOneWidget);
    });

    testWidgets('shows no badges or hint for non-knowledge tools', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_user_profile'],
            toolDetails: <AssistantToolDetail>[],
          ),
        ),
      );

      expect(find.text('说明书'), findsNothing);
      expect(find.text('DrugBank'), findsNothing);
      expect(find.text('医疗问答'), findsNothing);
      expect(find.text('低可信教育参考'), findsNothing);
    });
  });

  group('AssistantConversationDrawer', () {
    testWidgets('renders with empty state', (tester) async {
      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: const AssistantDrawerState(
              conversationId: null,
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
          ),
        ),
      );
      expect(find.text('No conversations'), findsOneWidget);
    });

    testWidgets('groups conversations by day and highlights current', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = AssistantConversationSummary(
        id: 'today',
        title: 'Today chat',
        status: 'active',
        lastMessageAt: now,
        createdAt: now,
        updatedAt: now,
      );
      final yesterdayAt = DateTime(now.year, now.month, now.day - 1, 12);
      final yesterday = AssistantConversationSummary(
        id: 'yesterday',
        title: 'Yesterday chat',
        status: 'active',
        lastMessageAt: yesterdayAt,
        createdAt: yesterdayAt,
        updatedAt: yesterdayAt,
      );
      final olderAt = DateTime(now.year, now.month, now.day - 9, 12);
      final older = AssistantConversationSummary(
        id: 'older',
        title: 'Older chat',
        status: 'active',
        lastMessageAt: olderAt,
        createdAt: olderAt,
        updatedAt: olderAt,
      );
      final olderDayLabel = intl.DateFormat.yMMMd(
        'zh',
      ).format(DateTime(now.year, now.month, now.day - 9));

      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: AssistantDrawerState(
              conversationId: 'today',
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [today, yesterday, older],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
          ),
        ),
      );

      expect(find.text('今天'), findsOneWidget);
      expect(find.text('昨天'), findsOneWidget);
      expect(find.text(olderDayLabel), findsOneWidget);
      expect(find.text('当前'), findsOneWidget);
      expect(find.text('Today chat'), findsOneWidget);
      expect(find.text('Yesterday chat'), findsOneWidget);
      expect(find.text('Older chat'), findsOneWidget);

      // Newest day first.
      expect(
        tester.getTopLeft(find.text('今天')).dy,
        lessThan(tester.getTopLeft(find.text(olderDayLabel)).dy),
      );
    });

    testWidgets('new conversation button is shown when callback is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: const AssistantDrawerState(
              conversationId: null,
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
            onNewConversation: () {},
          ),
        ),
      );
      expect(
        find.byKey(const Key('assistant-sidebar-new-conversation')),
        findsOneWidget,
      );
    });

    testWidgets('long-press menu offers rename and delete and forwards ids', (
      tester,
    ) async {
      final now = DateTime.now();
      String? renamedId;
      String? deletedId;

      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: AssistantDrawerState(
              conversationId: null,
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [
                AssistantConversationSummary(
                  id: 'conv-1',
                  title: 'Sleep chat',
                  status: 'active',
                  lastMessageAt: now,
                  createdAt: now,
                  updatedAt: now,
                ),
              ],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
            onRename: (id) => renamedId = id,
            onDelete: (id) => deletedId = id,
          ),
        ),
      );

      await tester.longPress(
        find.byKey(const Key('assistant-recent-conversation-conv-1')),
      );
      await tester.pumpAndSettle();

      expect(find.text('重命名'), findsOneWidget);
      expect(find.text('删除'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('assistant-conversation-rename-conv-1')),
      );
      expect(renamedId, 'conv-1');

      await tester.longPress(
        find.byKey(const Key('assistant-recent-conversation-conv-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('assistant-conversation-delete-conv-1')),
      );
      expect(deletedId, 'conv-1');

      // Flush the Forui tappable hold timer so no timer is left pending.
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('untitled conversations show tap-to-name and route to rename', (
      tester,
    ) async {
      final now = DateTime.now();
      String? renamedId;

      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: AssistantDrawerState(
              conversationId: null,
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [
                AssistantConversationSummary(
                  id: 'conv-untitled',
                  title: null,
                  status: 'active',
                  lastMessageAt: now,
                  createdAt: now,
                  updatedAt: now,
                ),
              ],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
            onRename: (id) => renamedId = id,
            onDelete: (_) {},
          ),
        ),
      );

      expect(find.text('点击命名'), findsOneWidget);
      expect(find.text('未命名会话'), findsNothing);

      await tester.tap(find.text('点击命名'));
      expect(renamedId, 'conv-untitled');

      // Flush the Forui tappable hold timer so no timer is left pending.
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('current conversation shows archiving label while clearing', (
      tester,
    ) async {
      final now = DateTime.now();

      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: AssistantDrawerState(
              conversationId: 'conv-1',
              isOpeningConversation: false,
              isClearingConversation: true,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [
                AssistantConversationSummary(
                  id: 'conv-1',
                  title: 'Sleep chat',
                  status: 'active',
                  lastMessageAt: now,
                  createdAt: now,
                  updatedAt: now,
                ),
              ],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
          ),
        ),
      );

      expect(find.text('归档中…'), findsOneWidget);
      expect(find.text('当前'), findsNothing);
    });

    testWidgets('filters conversations by title in the drawer search', (
      tester,
    ) async {
      final now = DateTime.now();
      final conversations = <AssistantConversationSummary>[
        AssistantConversationSummary(
          id: 'today',
          title: 'Today chat',
          status: 'active',
          lastMessageAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        AssistantConversationSummary(
          id: 'this-week',
          title: 'This week chat',
          status: 'active',
          lastMessageAt: now.subtract(const Duration(days: 2)),
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        AssistantConversationSummary(
          id: 'older',
          title: 'Older chat',
          status: 'active',
          lastMessageAt: now.subtract(const Duration(days: 8)),
          createdAt: now.subtract(const Duration(days: 8)),
          updatedAt: now.subtract(const Duration(days: 8)),
        ),
      ];

      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: AssistantDrawerState(
              conversationId: null,
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: conversations,
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('assistant-conversation-search')),
        'Older',
      );
      await tester.pump();

      expect(find.text('Older chat'), findsOneWidget);
      expect(find.text('Today chat'), findsNothing);
      expect(find.text('This week chat'), findsNothing);
      expect(find.text('今天'), findsNothing);
      expect(find.text('昨天'), findsNothing);
    });

    testWidgets('shows an empty state when the search has no matches', (
      tester,
    ) async {
      final now = DateTime.now();

      await tester.pumpWidget(
        _shell(
          AssistantConversationDrawer(
            state: AssistantDrawerState(
              conversationId: null,
              isOpeningConversation: false,
              isLoadingRecentConversations: false,
              recentConversationError: null,
              recentConversations: [
                AssistantConversationSummary(
                  id: 'today',
                  title: 'Today chat',
                  status: 'active',
                  lastMessageAt: now,
                  createdAt: now,
                  updatedAt: now,
                ),
              ],
            ),
            title: 'History',
            emptyTitle: 'No conversations',
            emptyDescription: 'Start a new chat',
            searchHint: 'Search chat content…',
            searchEmptyTitle: 'No matching chats',
            searchEmptyDescription: 'Try another search.',
            onClose: () {},
            onRetry: () {},
            onSelect: (_) {},
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('assistant-conversation-search')),
        'missing',
      );
      await tester.pump();

      expect(find.text('No matching chats'), findsOneWidget);
      expect(find.text('Today chat'), findsNothing);
    });
  });

  group('Assistant state message', () {
    testWidgets('renders title and description with maxWidth', (tester) async {
      await tester.pumpWidget(
        _shell(
          const StateMessageView(
            maxWidth: 560,
            title: 'Ready',
            description: 'Assistant is active',
            icon: SemanticIcons.statusDone,
          ),
        ),
      );
      expect(find.text('Ready'), findsOneWidget);
      expect(find.text('Assistant is active'), findsOneWidget);
    });

    testWidgets('renders action button', (tester) async {
      await tester.pumpWidget(
        _shell(
          StateMessageView(
            maxWidth: 560,
            title: 'Error',
            description: 'Something went wrong',
            icon: SemanticIcons.statusError,
            actionLabel: 'Retry',
            onAction: () {},
            tone: StateTone.danger,
          ),
        ),
      );
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('AssistantSourceStrip data-as-of (F-14)', () {
    testWidgets('shows the data-as-of row from confidenceNote', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_today_summary'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'get_today_summary',
                confidenceNote: '截至 2026-08-17',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.textContaining('数据截至: 截至 2026-08-17'), findsOneWidget);
    });

    testWidgets('falls back to the source version when no note exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_today_summary'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'get_today_summary',
                sourceVersion: '7',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.textContaining('数据截至: 版本 7'), findsOneWidget);
    });

    testWidgets('prefers confidenceNote over sourceVersion', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_today_summary'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(
                name: 'get_today_summary',
                confidenceNote: '基于持久化摘要',
                sourceVersion: '3',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.textContaining('数据截至: 基于持久化摘要'), findsOneWidget);
      expect(find.textContaining('数据截至: 版本'), findsNothing);
    });

    testWidgets('hides the row when neither field exists', (tester) async {
      await tester.pumpWidget(
        _shell(
          const AssistantSourceStrip(
            usedTools: <String>['get_today_summary'],
            toolDetails: <AssistantToolDetail>[
              AssistantToolDetail(name: 'get_today_summary'),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('assistant-source-strip')));
      await tester.pump();

      expect(find.textContaining('数据截至'), findsNothing);
    });
  });

  group('AssistantCapabilitiesPanel (F-10)', () {
    const capabilities = AssistantCapabilities(
      phase: 'production',
      assistantEnabled: true,
      assistantMemoryEnabled: false,
      memoryAvailable: false,
      assistantContext: AssistantContextAccess(
        healthProfile: true,
        dailyRecords: true,
        sleepRecords: true,
        currentMedicines: true,
      ),
      chatModelConfigured: true,
      interactiveChatReady: true,
      langGraphReady: true,
      streamingSupported: true,
      streamingTransport: 'sse',
      markdownRenderingRecommended: true,
      ragEnabled: true,
      tools: <AssistantToolCapability>[
        AssistantToolCapability(
          id: 'get_today_records',
          requiredContextSources: <String>[],
          permittedByUser: true,
          enabled: true,
          implemented: true,
          disabledReason: null,
        ),
        AssistantToolCapability(
          id: 'get_user_profile',
          requiredContextSources: <String>['health_profile'],
          permittedByUser: false,
          enabled: false,
          implemented: true,
          disabledReason: 'context_disabled',
        ),
        AssistantToolCapability(
          id: 'search_drugbank',
          requiredContextSources: <String>[],
          permittedByUser: true,
          enabled: false,
          implemented: false,
          disabledReason: 'not_implemented',
        ),
        AssistantToolCapability(
          id: 'update_record_draft',
          requiredContextSources: <String>['daily_records'],
          permittedByUser: true,
          enabled: false,
          implemented: true,
          disabledReason: 'some_future_reason',
        ),
      ],
      updatedAt: null,
    );

    testWidgets('renders summary rows and tool statuses', (tester) async {
      await tester.pumpWidget(
        _shell(
          const SizedBox(
            height: 800,
            child: AssistantCapabilitiesPanel(capabilities: capabilities),
          ),
        ),
      );

      // 摘要区:AI 对话与 RAG 已启用,持久化记忆与记忆服务已关闭。
      expect(find.text('能力详情'), findsOneWidget);
      expect(find.text('能力摘要'), findsOneWidget);
      expect(find.text('启用 AI 对话'), findsOneWidget);
      expect(find.text('启用持久化记忆'), findsOneWidget);
      expect(find.text('记忆服务'), findsOneWidget);
      expect(find.text('RAG 检索'), findsOneWidget);
      expect(find.text('已启用'), findsNWidgets(2));
      expect(find.text('已关闭'), findsNWidgets(2));

      // 内置工具 + 连接器/技能分组（含管理入口，空列表也显示标题）。
      expect(find.text('内置工具'), findsOneWidget);
      expect(find.text('外部连接器'), findsOneWidget);
      expect(find.text('技能'), findsOneWidget);
      expect(find.text('管理'), findsNWidgets(2));

      // 工具行:enabled → 可用;disabled → disabledReason 翻译。
      expect(
        find.byKey(const Key('assistant-capability-tool-get_today_records')),
        findsOneWidget,
      );
      expect(find.text('可用'), findsOneWidget);
      expect(find.text('未开放所需健康上下文'), findsOneWidget);
      expect(find.text('暂未开放'), findsOneWidget);
      // 未知 disabledReason 显示原文,不硬造。
      expect(find.text('some_future_reason'), findsOneWidget);
      // 计数经 ARB 渲染,不再硬编码。
      expect(find.text('可用 1/4'), findsOneWidget);
      // 「按每轮选取」说明必须出现在工具列表之前——否则面板显示全部可用,
      // 与助手自述「本轮没有可用的记录类工具」互相矛盾(真机反馈,
      // per-turn 说明：全局能力列表 ≠ 本轮实际调用的工具。
      expect(find.text('助手按问题选用工具，单次回答可能只用其中一部分'), findsOneWidget);
    });

    testWidgets('renders empty tools list gracefully', (tester) async {
      await tester.pumpWidget(
        _shell(
          const SizedBox(
            height: 800,
            child: AssistantCapabilitiesPanel(
              capabilities: AssistantCapabilities(
                phase: 'production',
                assistantEnabled: true,
                assistantMemoryEnabled: true,
                assistantContext: AssistantContextAccess(
                  healthProfile: true,
                  dailyRecords: true,
                  sleepRecords: true,
                  currentMedicines: true,
                ),
                chatModelConfigured: true,
                interactiveChatReady: true,
                langGraphReady: true,
                streamingSupported: true,
                streamingTransport: 'sse',
                markdownRenderingRecommended: true,
                ragEnabled: true,
                tools: <AssistantToolCapability>[],
                updatedAt: null,
              ),
            ),
          ),
        ),
      );

      expect(find.text('可用 0/0'), findsOneWidget);
      expect(find.text('外部连接器'), findsOneWidget);
      expect(find.text('技能'), findsOneWidget);
      expect(find.text('管理'), findsNWidgets(2));
    });

    testWidgets('renders ready connector and skills in separate groups', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const SizedBox(
            height: 900,
            child: AssistantCapabilitiesPanel(
              capabilities: AssistantCapabilities(
                phase: 'production',
                assistantEnabled: true,
                assistantMemoryEnabled: true,
                assistantContext: AssistantContextAccess(
                  healthProfile: true,
                  dailyRecords: true,
                  sleepRecords: true,
                  currentMedicines: true,
                ),
                chatModelConfigured: true,
                interactiveChatReady: true,
                langGraphReady: true,
                streamingSupported: true,
                streamingTransport: 'sse',
                markdownRenderingRecommended: true,
                ragEnabled: true,
                tools: <AssistantToolCapability>[
                  AssistantToolCapability(
                    id: 'get_today_records',
                    requiredContextSources: <String>[],
                    permittedByUser: true,
                    enabled: true,
                    implemented: true,
                    disabledReason: null,
                  ),
                ],
                externalServers: <AssistantExternalServer>[
                  AssistantExternalServer(
                    slug: 'github',
                    displayName: 'GitHub',
                    status: AssistantExternalServerStatus.ready,
                    tools: <AssistantExternalServerTool>[
                      AssistantExternalServerTool(
                        name: 'list_repos',
                        enabled: true,
                      ),
                    ],
                  ),
                ],
                skills: <AssistantSkillCapability>[
                  AssistantSkillCapability(
                    slug: 'summarize',
                    name: 'Summarize',
                    description: 'Summarize long text',
                    enabled: true,
                  ),
                ],
                updatedAt: null,
              ),
            ),
          ),
        ),
      );

      expect(find.text('内置工具'), findsOneWidget);
      expect(find.text('外部连接器'), findsOneWidget);
      expect(find.text('技能'), findsOneWidget);
      expect(
        find.byKey(const Key('assistant-capability-connector-github')),
        findsOneWidget,
      );
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('1 个工具'), findsOneWidget);
      expect(
        find.byKey(
          const Key('assistant-capability-connector-tool-github-list_repos'),
        ),
        findsOneWidget,
      );
      expect(find.text('list_repos'), findsOneWidget);
      expect(
        find.byKey(const Key('assistant-capability-skill-summarize')),
        findsOneWidget,
      );
      expect(find.text('Summarize'), findsOneWidget);
      expect(find.text('Summarize long text'), findsOneWidget);
    });

    testWidgets('renders actionable hint when connector is unreachable', (
      tester,
    ) async {
      await tester.pumpWidget(
        _shell(
          const SizedBox(
            height: 800,
            child: AssistantCapabilitiesPanel(
              capabilities: AssistantCapabilities(
                phase: 'production',
                assistantEnabled: true,
                assistantMemoryEnabled: true,
                assistantContext: AssistantContextAccess(
                  healthProfile: true,
                  dailyRecords: true,
                  sleepRecords: true,
                  currentMedicines: true,
                ),
                chatModelConfigured: true,
                interactiveChatReady: true,
                langGraphReady: true,
                streamingSupported: true,
                streamingTransport: 'sse',
                markdownRenderingRecommended: true,
                ragEnabled: true,
                tools: <AssistantToolCapability>[],
                externalServers: <AssistantExternalServer>[
                  AssistantExternalServer(
                    slug: 'notion',
                    displayName: 'Notion',
                    status: AssistantExternalServerStatus.unreachable,
                    tools: <AssistantExternalServerTool>[
                      AssistantExternalServerTool(
                        name: 'search',
                        enabled: false,
                      ),
                    ],
                  ),
                ],
                updatedAt: null,
              ),
            ),
          ),
        ),
      );

      expect(find.text('外部连接器'), findsOneWidget);
      expect(
        find.byKey(const Key('assistant-capability-connector-notion')),
        findsOneWidget,
      );
      // 失败态给出可操作提示,而不是笼统「已停用」。
      expect(find.text('连接失败，请检查网络后重试连接'), findsWidgets);
      expect(find.text('已停用'), findsNothing);
    });
  });

  group('AssistantAboveComposer reduced motion', () {
    Widget composer({required bool reduced}) {
      const child = AssistantAboveComposer(
        isOpeningConversation: true,
        sendError: null,
        sendErrorType: null,
        onRetry: null,
      );
      return TestForuiApp(
        home: reduced
            ? const MediaQuery(
                data: MediaQueryData(disableAnimations: true),
                child: Scaffold(body: child),
              )
            : const Scaffold(body: child),
      );
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    testWidgets('wraps the spinner in a flutter_animate effect normally', (
      tester,
    ) async {
      await tester.pumpWidget(composer(reduced: false));
      await settle(tester);

      expect(find.text('正在切换会话…'), findsOneWidget);
      expect(find.byType(Animate), findsOneWidget);
    });

    testWidgets('drops the flutter_animate wrapper under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(composer(reduced: true));
      await settle(tester);

      // The label and the spinner stay; only the repeating rotation effect is
      // dropped, so the widget no longer holds a perpetual ticker of its own.
      expect(find.text('正在切换会话…'), findsOneWidget);
      expect(find.byType(Animate), findsNothing);
    });
  });
}
