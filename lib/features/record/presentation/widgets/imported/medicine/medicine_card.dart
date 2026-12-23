// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/features/medications/widgets/medication_card.dart
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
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
// Adapted for Luminous: Medication/Bucket/TaperPhaseResolver/schedule summary
// replaced by explicit props (name, strength, localized stock/refill labels);
// cupertino_ui icons and AppColors replaced with SemanticIcons/SemanticColor;
// LightGlass/PressScale reuse the shared ports; tap surface gets a 44dp
// HitTarget and a merged accessibility label while keeping the compact visual
// height unchanged (Apple HIG: 44pt hit region, Dynamic Type, no color-only
// meaning).

import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:material_ui/material_ui.dart';

import 'common/light_glass.dart';
import 'common/press_scale.dart';

/// A light-glass medication row with a thin accent tint.
///
/// Pure presentation: the section adapter supplies localized [stockLabel] /
/// [refillLabel] and handles the tap (opening the stock editor).
class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.name,
    required this.strength,
    required this.accent,
    required this.stockLabel,
    required this.semanticsLabel,
    required this.onTap,
    this.refillLabel,
  });

  final String name;
  final String? strength;
  final Color accent;
  final String stockLabel;
  final String? refillLabel;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final borderRadius = context.theme.style.borderRadius;
    final strengthText = strength?.trim();
    final refillText = refillLabel?.trim();
    final card = PressScale(
      onTap: onTap,
      child: LightGlass(
        width: double.infinity,
        borderRadius: borderRadius.lg,
        tint: accent,
        tintStrength: 0.12,
        padding: const EdgeInsets.all(Spacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: accent.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(borderRadius: borderRadius.md),
              ),
              child: Icon(
                SemanticIcons.recordMedicine,
                size: IconSizeTokens.md,
                color: accent,
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.theme.typography.body.md.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (strengthText != null && strengthText.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      strengthText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.theme.typography.body.xs.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                  const SizedBox(height: Spacing.xs),
                  Text(
                    stockLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.theme.typography.body.xs.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (refillText != null && refillText.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      refillText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.theme.typography.body.xs2.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Icon(
              SemanticIcons.actionNext,
              size: IconSizeTokens.sm,
              color: colors.mutedForeground,
            ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: ExcludeSemantics(child: HitTarget(child: card)),
    );
  }
}
