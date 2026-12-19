// Vendored from Tarun-032/Cura (Apache License 2.0).
// Sources: lib/features/library/document.dart,
//          lib/features/library/widgets/document_row.dart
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
// Drift/Riverpod sample data removed. Domain model and row layout unchanged.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Document kind. `visit` is manual-entry only.
enum CuraDocumentType { lab, prescription, receipt, discharge, imaging, visit }

extension CuraDocumentTypeDisplay on CuraDocumentType {
  /// Display label.
  String get label => switch (this) {
    CuraDocumentType.lab => 'Lab report',
    CuraDocumentType.prescription => 'Prescription',
    CuraDocumentType.receipt => 'Receipt',
    CuraDocumentType.discharge => 'Discharge summary',
    CuraDocumentType.imaging => 'Imaging',
    CuraDocumentType.visit => 'Visit note',
  };

  /// Category icon.
  IconData get icon => switch (this) {
    CuraDocumentType.lab => Icons.science_outlined,
    CuraDocumentType.prescription => Icons.medication_outlined,
    CuraDocumentType.receipt => Icons.receipt_long_outlined,
    CuraDocumentType.discharge => Icons.description_outlined,
    CuraDocumentType.imaging => Icons.monitor_heart_outlined,
    CuraDocumentType.visit => Icons.event_note_outlined,
  };

  /// Semantic accent token for the category tile.
  SemanticColor get tone => switch (this) {
    CuraDocumentType.lab => SemanticColor.info,
    CuraDocumentType.prescription => SemanticColor.success,
    CuraDocumentType.receipt => SemanticColor.warning,
    CuraDocumentType.discharge => SemanticColor.neutral,
    CuraDocumentType.imaging => SemanticColor.primary,
    CuraDocumentType.visit => SemanticColor.warning,
  };

  /// Icon accent resolved against the current theme.
  Color accentColor(BuildContext context) => tone.solid(context);

  /// Soft tile fill resolved against the current theme.
  Color tileColor(BuildContext context) => tone.muted(context);

  /// Narrative types become Summary, not Results rows.
  bool get isSummaryShaped =>
      this == CuraDocumentType.imaging ||
      this == CuraDocumentType.discharge ||
      this == CuraDocumentType.visit;

  /// Card section heading.
  String get structuredSectionLabel => switch (this) {
    CuraDocumentType.imaging || CuraDocumentType.discharge => 'Summary',
    CuraDocumentType.receipt => 'Breakdown',
    _ => 'Results',
  };
}

/// One Results row (label, value, optional range).
class CuraDocumentResult {
  const CuraDocumentResult(
    this.label,
    this.value, {
    this.unit,
    this.range,
    this.labFlag,
  });

  final String label;
  final String value;
  final String? unit;
  final String? range;

  /// Lab mark (*, #, ↑, ↓) for range cross-check.
  final String? labFlag;

  bool get needsReview => value.trim().isEmpty;

  String get valueWithUnit {
    final u = unit?.trim() ?? '';
    return u.isEmpty ? value : '${value.trim()} $u'.trim();
  }
}

/// UI document shape (the host maps its own storage rows into this).
class CuraDocument {
  const CuraDocument({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
    this.extractedText = '',
    this.results = const [],
    this.resultsNote,
    this.summaryRewrite,
    this.summaryState,
    this.tags = const [],
    this.pages = const [],
    this.sourcePdfPath,
  });

  final String id;
  final String title;
  final CuraDocumentType type;
  final DateTime date;

  /// OCR text.
  final String extractedText;

  /// Structured Results rows.
  final List<CuraDocumentResult> results;

  /// Footnote under Results.
  final String? resultsNote;

  /// Display rewrite of [resultsNote].
  final String? summaryRewrite;

  /// Rewrite state: pending | retry | null.
  final String? summaryState;

  /// Free-form tags.
  final List<String> tags;

  /// Page image paths, in order.
  final List<String> pages;

  /// Imported PDF path; null for camera / legacy rows.
  final String? sourcePdfPath;

  /// First page image, or null.
  String? get primaryImage => pages.isEmpty ? null : pages.first;

  /// "Apr 12, 2025".
  String get dateLabel => '${curaShortDate(date)}, ${date.year}';

  /// "Apr 12" (no year).
  String get shortDateLabel => curaShortDate(date);

  /// Copy with replaced fields.
  CuraDocument copyWith({
    String? title,
    CuraDocumentType? type,
    DateTime? date,
    String? extractedText,
    List<String>? pages,
    List<CuraDocumentResult>? results,
    String? resultsNote,
    bool clearResultsNote = false,
    String? summaryRewrite,
    bool clearSummaryRewrite = false,
    String? summaryState,
    bool clearSummaryState = false,
    String? sourcePdfPath,
    bool clearSourcePdf = false,
  }) {
    return CuraDocument(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      date: date ?? this.date,
      extractedText: extractedText ?? this.extractedText,
      results: results ?? this.results,
      resultsNote: clearResultsNote ? null : (resultsNote ?? this.resultsNote),
      summaryRewrite: clearSummaryRewrite
          ? null
          : (summaryRewrite ?? this.summaryRewrite),
      summaryState: clearSummaryState
          ? null
          : (summaryState ?? this.summaryState),
      tags: tags,
      pages: pages ?? this.pages,
      sourcePdfPath: clearSourcePdf
          ? null
          : (sourcePdfPath ?? this.sourcePdfPath),
    );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Apr 12".
String curaShortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

/// A single document in a list: category tile + title + "date · type" metadata +
/// chevron. Shared by the Library, Timeline and export lists.
class CuraDocumentRow extends StatelessWidget {
  const CuraDocumentRow({
    super.key,
    required this.document,
    this.onTap,
    this.metadata,
    this.showChevron = true,
    this.trailing,
  });

  final CuraDocument document;
  final VoidCallback? onTap;

  /// Secondary line under the title. Defaults to "date · type".
  final String? metadata;

  /// Whether to show the trailing chevron (the timeline hides it).
  final bool showChevron;

  /// Replaces the chevron when set (e.g. a selection checkbox).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.foreground.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Category tile.
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: document.type.tileColor(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  document.type.icon,
                  size: 21,
                  color: document.type.accentColor(context),
                ),
              ),
              const SizedBox(width: 14),
              // Title + metadata.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      style: typography.body.sm.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      metadata ??
                          '${document.dateLabel} · ${document.type.label}',
                      style: typography.body.xs.copyWith(
                        color: colors.mutedForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ] else if (showChevron) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: colors.mutedForeground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
