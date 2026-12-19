// Vendored from photosunthesis/awesome-period-tracker (BSD 3-Clause License).
// Sources: lib/ui/features/log_cycle_event/widgets/symptoms_step.dart,
//          lib/ui/features/log_cycle_event/widgets/period_flow_step.dart,
//          lib/ui/features/log_cycle_event/widgets/add_new_symptom_step.dart
// Commit: 25a8692
// (https://github.com/photosunthesis/awesome-period-tracker/commit/25a8692)
// Copyright (c) 2025 Sun Adriann Envidiado
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice, this
//    list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
//
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Adapted for Luminous: Bloc/Cubit/GetIt/l10n coupling removed. Symptom chips
// and the flow picker are now controlled widgets driven by explicit props and
// callbacks (selection lists are owned by the caller); flutter_emoji string
// helpers inlined; AppColors/AppShadow replaced with Luminous SemanticColor
// tokens and theme surfaces. Visual chip/tile design preserved.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:material_ui/material_ui.dart';

import 'models/cycle_event.dart';

/// Controlled symptom chip group.
///
/// [selected] is owned by the caller; tapping a chip reports the next list
/// through [onChanged]. When [onRemoveSymptom] is supplied, unselected chips
/// show a remove affordance (ported from the source custom-symptom flow);
/// otherwise they show an add icon. Passing [onAddSymptom] appends a trailing
/// "Add symptom" chip.
class CycleSymptomChips extends StatelessWidget {
  const CycleSymptomChips({
    super.key,
    required this.symptoms,
    required this.selected,
    this.onChanged,
    this.onRemoveSymptom,
    this.onAddSymptom,
    this.addLabel = 'Add symptom',
    this.emptyLabel = 'No symptoms logged',
    this.spacing = 8,
    this.runSpacing = 10,
  });

  /// Available symptom labels.
  final List<String> symptoms;

  /// Currently selected symptom labels.
  final List<String> selected;

  /// Called with the next selection when a chip is tapped; null disables toggles.
  final ValueChanged<List<String>>? onChanged;

  /// Optional callback for the trailing remove affordance on unselected chips.
  final ValueChanged<String>? onRemoveSymptom;

  /// Optional callback for the trailing "Add symptom" chip.
  final VoidCallback? onAddSymptom;

  final String addLabel;
  final String emptyLabel;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    if (symptoms.isEmpty && onAddSymptom == null) {
      return Text(
        emptyLabel,
        style: typography.body.xs.copyWith(color: colors.mutedForeground),
      );
    }

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (final symptom in symptoms)
          _SymptomChip(
            label: _titleCase(symptom),
            selected: selected.contains(symptom),
            onToggle: onChanged == null
                ? null
                : () {
                    final next = <String>[...selected];
                    if (!next.remove(symptom)) next.add(symptom);
                    onChanged!(next);
                  },
            onRemove: onRemoveSymptom == null
                ? null
                : () => onRemoveSymptom!(symptom),
          ),
        if (onAddSymptom != null)
          HitTarget(
            child: Material(
              color: colors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAddSymptom,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.add, size: 18, color: colors.foreground),
                      const SizedBox(width: 2),
                      Text(
                        addLabel,
                        style: typography.body.xs.copyWith(
                          color: colors.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SymptomChip extends StatelessWidget {
  const _SymptomChip({
    required this.label,
    required this.selected,
    required this.onToggle,
    required this.onRemove,
  });

  final String label;
  final bool selected;
  final VoidCallback? onToggle;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    const primary = SemanticColor.primary;
    final background = selected ? primary.solid(context) : colors.secondary;
    final foreground = selected
        ? primary.foreground(context)
        : colors.foreground;

    return HitTarget(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: background,
              border: Border.all(
                color: selected ? primary.solid(context) : colors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.foreground.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected)
                  Icon(Icons.check, size: 18, color: foreground)
                else if (onRemove != null)
                  GestureDetector(
                    onTap: onRemove,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: foreground,
                    ),
                  )
                else
                  Icon(Icons.add, size: 18, color: foreground),
                SizedBox(width: selected ? 2 : 4),
                Text(
                  label,
                  style: typography.body.xs.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Controlled period-flow picker (light / medium / heavy by default).
///
/// [selected] is owned by the caller; tapping a row reports the chosen flow
/// through [onChanged]. The submit/remove buttons from the source sheet are
/// intentionally omitted so hosts can compose their own actions.
class CycleFlowPicker extends StatelessWidget {
  const CycleFlowPicker({
    super.key,
    required this.selected,
    this.onChanged,
    this.options = const <PeriodFlow>[
      PeriodFlow.light,
      PeriodFlow.medium,
      PeriodFlow.heavy,
    ],
    this.title = 'Select period flow level',
    this.showTitle = true,
    this.labelBuilder,
  });

  final PeriodFlow selected;
  final ValueChanged<PeriodFlow>? onChanged;
  final List<PeriodFlow> options;
  final String title;
  final bool showTitle;

  /// Optional localised flow labels; defaults to the ported English titles.
  final String Function(PeriodFlow flow)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    const primary = SemanticColor.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showTitle) ...<Widget>[
          Text(
            title,
            style: typography.body.lg.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
        ],
        for (final flow in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HitTarget(
              child: Material(
                color: colors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  title: Text(
                    labelBuilder?.call(flow) ?? flow.title,
                    style: typography.body.sm.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: selected == flow
                        ? Icon(
                            Icons.check_rounded,
                            key: ValueKey<PeriodFlow>(flow),
                            color: primary.solid(context),
                            size: 24,
                          )
                        : const SizedBox.shrink(),
                  ),
                  onTap: onChanged == null ? null : () => onChanged!(flow),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String _titleCase(String input) {
  if (input.isEmpty) return input;
  return input
      .split(' ')
      .map((word) {
        if (word.isEmpty) return word;
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}
