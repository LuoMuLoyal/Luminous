// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/widgets/light_glass.dart, lib/core/theme/app_shapes.dart,
//         lib/core/theme/app_tokens.dart (glass constants)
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
// Adapted for Luminous: medtracker AppColors/AppShapes/AppTokens replaced with
// Luminous SemanticColor/Forui tokens and local shape constants; Material
// import switched to material_ui. Painters and visual layout unchanged.
import 'dart:ui' as ui;

import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

const _glassBorderWidth = 0.75;
const _glassInnerHighlightHeight = 1.0;

/// A soft translucent card surface with a specular edge that catches light
/// along the top-left and fades toward the bottom-right.
class LightGlass extends StatelessWidget {
  const LightGlass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.margin,
    this.tint,
    this.tintStrength = 0.14,
    this.shadows,
    this.width,
    this.height,
    this.constraints,
    this.selected = false,
    this.fill,
    this.borderStart,
    this.borderEnd,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  /// Per-item accent tint: a thin tinted layer, never a solid card.
  final Color? tint;
  final double tintStrength;
  final List<BoxShadow>? shadows;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final bool selected;
  final Color? fill;
  final Color? borderStart;
  final Color? borderEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final brightness = Theme.of(context).brightness;
    const primary = SemanticColor.primary;
    final base = fill ?? (selected ? primary.muted(context) : colors.card);
    final tintColor = tint;
    final resolved = tintColor == null
        ? base
        : Color.alphaBlend(
            tintColor.withValues(
              alpha: brightness == Brightness.dark
                  ? tintStrength
                  : tintStrength + 0.06,
            ),
            base,
          );
    final edgeStart =
        borderStart ?? (selected ? primary.border(context) : colors.border);
    final edgeEnd = borderEnd ?? colors.border.withValues(alpha: 0.35);
    final innerHighlight = colors.foreground.withValues(alpha: 0.08);

    return Container(
      width: width,
      height: height,
      constraints: constraints,
      margin: margin,
      decoration: ShapeDecoration(
        color: resolved,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        shadows: shadows,
      ),
      child: CustomPaint(
        painter: _LightGlassWashPainter(
          borderRadius: borderRadius,
          wash: Colors.white.withValues(alpha: selected ? 0.07 : 0.045),
        ),
        foregroundPainter: GlassEdgePainter(
          borderRadius: borderRadius,
          start: edgeStart,
          end: edgeEnd,
          innerHighlight: innerHighlight,
        ),
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}

/// A soft top-only wash so flat cards catch the same light as sheets.
class _LightGlassWashPainter extends CustomPainter {
  const _LightGlassWashPainter({
    required this.borderRadius,
    required this.wash,
  });

  final BorderRadius borderRadius;
  final Color wash;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()..addRRect(borderRadius.toRRect(rect));
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        Offset(rect.center.dx, size.height * 0.42),
        <Color>[wash, wash.withValues(alpha: 0)],
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_LightGlassWashPainter oldDelegate) {
    return oldDelegate.wash != wash || oldDelegate.borderRadius != borderRadius;
  }
}

/// The shared specular edge: a gradient stroke that is bright at the
/// top-left and fades to the bottom-right, plus a one-pixel inner highlight.
class GlassEdgePainter extends CustomPainter {
  const GlassEdgePainter({
    required this.borderRadius,
    required this.start,
    required this.end,
    required this.innerHighlight,
  });

  final BorderRadius borderRadius;
  final Color start;
  final Color end;
  final Color innerHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final path = Path()..addRRect(rrect);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _glassBorderWidth
      ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, <Color>[
        start,
        end,
      ]);
    canvas.drawPath(path, stroke);

    if (innerHighlight.a < 0.02 || size.width < 12) return;
    // Follow the same rounded path. A straight line would cut across the
    // rounded corners and read as a square border.
    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _glassInnerHighlightHeight
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        <Color>[innerHighlight, innerHighlight.withValues(alpha: 0)],
        <double>[0, 0.42],
      );
    canvas.drawPath(path, highlight);
  }

  @override
  bool shouldRepaint(GlassEdgePainter oldDelegate) {
    return oldDelegate.start != start ||
        oldDelegate.end != end ||
        oldDelegate.innerHighlight != innerHighlight ||
        oldDelegate.borderRadius != borderRadius;
  }
}

/// Backwards-compatible painter name from the source widget.
typedef SpecularBorderPainter = GlassEdgePainter;
