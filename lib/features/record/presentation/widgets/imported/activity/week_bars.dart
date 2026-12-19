// Vendored from Parthmagdum/FITNS (MIT License).
// Source: lib/core/widgets/week_bars.dart
// Commit: fed7119 (https://github.com/Parthmagdum/FITNS/commit/fed7119)
// Copyright (c) 2026 Parth Magdum
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: Material import switched to material_ui; FITNS
// theme.accent/muted replaced with Luminous SemanticColor/Forui tokens; the
// private isSameDay import from core/dates.dart is inlined. Pure presentation.
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Seven days as bars, against a goal: full accent on days that hit it, a
/// faded one on days that didn't. Steps and water both use it.
class WeekBars extends StatelessWidget {
  const WeekBars({
    super.key,
    required this.days,
    required this.goal,
    required this.describe,
    this.highlight,
  });

  final List<({DateTime day, int value})> days;
  final int goal;

  /// The tooltip for a day's value: `8,214 steps`.
  final String Function(int value) describe;

  /// The day shown in bold — today, unless another day is being looked at.
  final DateTime? highlight;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final accent = SemanticColor.primary.solid(context);
    final muted = SemanticColor.neutral.solid(context);
    final top = days.fold(goal, (m, d) => d.value > m ? d.value : m);
    final bold = highlight ?? DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final d in days)
          Expanded(
            child: Tooltip(
              message: describe(d.value),
              child: Column(
                children: [
                  Container(
                    height: top <= 0
                        ? 4
                        : (_height * d.value / top).clamp(4.0, _height),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: goal > 0 && d.value >= goal
                          ? accent
                          : accent.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Builder(
                    builder: (context) {
                      final isBold = _isSameDay(d.day, bold);
                      return Text(
                        DateFormat('E').format(d.day).substring(0, 1),
                        style: typography.body.xs2.copyWith(
                          color: isBold ? colors.foreground : muted,
                          fontWeight: isBold ? FontWeight.w700 : null,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
