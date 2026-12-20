// Adapted from photosunthesis/awesome-period-tracker (BSD 3-Clause License).
// Source: lib/ui/features/home/widgets/info_cards.dart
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
// Adapted for Luminous: Bloc/Cubit/l10n/AppCard/AppShimmer removed; the phase
// metric cards become a controlled widget over explicit localized data. Host
// SemanticColor tokens replace AppColors/ColorScheme; Material import switched
// to material_ui; layout adapts to available width and Dynamic Type instead of
// fixed 140dp card heights.

import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// One localized metric card rendered by [CyclePhaseCards].
class CyclePhaseCardData {
  const CyclePhaseCardData({
    required this.icon,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String title;
  final String subtitle;
  final SemanticColor color;
}

/// A responsive grid of cycle phase metric cards.
///
/// Two columns when the available width allows it, a single column on narrow
/// layouts. Cards grow with text scaling without fixed-height clipping and
/// never encode meaning in color alone (icon + label + text always present).
class CyclePhaseCards extends StatelessWidget {
  const CyclePhaseCards({super.key, required this.cards});

  final List<CyclePhaseCardData> cards;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 300 && cards.length > 1;
        if (!twoColumns) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: Spacing.sm),
                _CyclePhaseMetricCard(data: cards[i]),
              ],
            ],
          );
        }
        final cardWidth = (constraints.maxWidth - Spacing.sm) / 2;
        return Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: <Widget>[
            for (final card in cards)
              SizedBox(
                width: cardWidth,
                child: _CyclePhaseMetricCard(data: card),
              ),
          ],
        );
      },
    );
  }
}

class _CyclePhaseMetricCard extends StatelessWidget {
  const _CyclePhaseMetricCard({required this.data});

  final CyclePhaseCardData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final borderRadius = context.theme.style.borderRadius;
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: data.color.subtle(context),
        borderRadius: borderRadius.lg,
        border: Border.all(color: data.color.border(context), width: 0.75),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                data.icon,
                size: IconSizeTokens.sm,
                color: data.color.solid(context),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: typography.body.xs.copyWith(
                    color: colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Text(
            data.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: typography.body.md.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            data.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: typography.body.xs2.copyWith(color: colors.mutedForeground),
          ),
        ],
      ),
    );
  }
}
