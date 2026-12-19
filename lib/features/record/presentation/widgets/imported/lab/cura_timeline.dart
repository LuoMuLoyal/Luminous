// Vendored from Tarun-032/Cura (Apache License 2.0).
// Source: lib/features/timeline/timeline_view.dart
// Commit: b417455 (https://github.com/Tarun-032/Cura/commit/b417455)
// Copyright 2026 Tarun-032
//
// NOTICE (retained per Apache-2.0 section 4(d)):
//   Cura
//   Copyright 2026 Tarun-032
//
//   This product includes software developed at
//   https://github.com/Tarun-032/Cura
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Adapted for Luminous: static AppColors replaced with Luminous
// SemanticColor/design tokens; Material import switched to material_ui;
// Riverpod provider/list wiring removed in favour of explicit documents and
// callbacks; the first-screen stagger animation was dropped so the widget
// stays dependency-free and deterministic. Timeline geometry is unchanged.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'cura_document_row.dart';

/// Chronological "what happened, when": documents grouped by month on a
/// vertical timeline rail.
class CuraTimeline extends StatelessWidget {
  const CuraTimeline({
    super.key,
    required this.documents,
    required this.onOpenDocument,
    this.title = 'Timeline',
    this.subtitle = 'What happened, when',
    this.emptyLabel =
        'Nothing here yet. Scan a document to start your timeline.',
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.shrinkWrap = false,
    this.physics,
  });

  final List<CuraDocument> documents;
  final ValueChanged<CuraDocument> onOpenDocument;
  final String title;
  final String subtitle;
  final String emptyLabel;
  final EdgeInsetsGeometry padding;

  /// Useful when embedding the timeline inside another scroll view.
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  List<MapEntry<String, List<CuraDocument>>> _groupByMonth() {
    final sorted = [...documents]..sort((a, b) => b.date.compareTo(a.date));
    final map = <String, List<CuraDocument>>{};
    for (final d in sorted) {
      final key = '${_monthNames[d.date.month - 1]} ${d.date.year}';
      map.putIfAbsent(key, () => []).add(d);
    }
    return map.entries.toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final neutral = SemanticColor.neutral.solid(context);

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: typography.display.sm.copyWith(color: colors.foreground),
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: typography.body.xs.copyWith(color: neutral)),
      ],
    );

    if (documents.isEmpty) {
      return Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Text(
                emptyLabel,
                textAlign: TextAlign.center,
                style: typography.body.sm.copyWith(
                  color: neutral.withValues(alpha: 0.72),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final groups = _groupByMonth();
    final children = <Widget>[header, const SizedBox(height: 18)];

    for (final group in groups) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 12),
          child: Text(
            group.key,
            style: typography.body.md.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
      for (var i = 0; i < group.value.length; i++) {
        final doc = group.value[i];
        children.add(
          _CuraTimelineEntry(
            document: doc,
            isLastInMonth: i == group.value.length - 1,
            onTap: () => onOpenDocument(doc),
          ),
        );
      }
    }

    return ListView(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      children: children,
    );
  }
}

class _CuraTimelineEntry extends StatelessWidget {
  const _CuraTimelineEntry({
    required this.document,
    required this.isLastInMonth,
    required this.onTap,
  });

  final CuraDocument document;
  final bool isLastInMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final neutral = SemanticColor.neutral.solid(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Rail + node gutter.
          SizedBox(
            width: 28,
            child: Stack(
              children: [
                // Vertical rail (stops short on the last entry of a month).
                Positioned(
                  left: 13.25,
                  top: 0,
                  bottom: isLastInMonth ? null : 0,
                  height: isLastInMonth ? 14 : null,
                  child: Container(width: 1.5, color: colors.border),
                ),
                // Node circle, aligned to the date label.
                Positioned(
                  left: 7,
                  top: 2,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: colors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: document.type.accentColor(context),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Date label + card.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.shortDateLabel,
                  style: typography.body.xs.copyWith(color: neutral),
                ),
                const SizedBox(height: 6),
                CuraDocumentRow(
                  document: document,
                  metadata: document.type.label,
                  showChevron: false,
                  onTap: onTap,
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
