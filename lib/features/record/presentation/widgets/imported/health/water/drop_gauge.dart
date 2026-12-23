// Vendored from Yigtwxx/WaterPulse (MIT License).
// Source: frontend/lib/features/home/widgets/water_progress_bar.dart
// Commit: d0388ee
// (https://github.com/Yigtwxx/WaterPulse/commit/d0388ee)
// Copyright (c) 2025 Yiğit ERDOĞAN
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
// Adapted for Luminous: Riverpod color provider and rain splash removed; caller
// supplies token colors, the amount text uses host typography and accepts large
// text scaling, and the fill animation honors reduce-motion. The drop shape,
// level fill, border and highlight painter are preserved.
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';

/// A large water-drop gauge filled to [currentMl] / [goalMl].
class WaterDropGauge extends StatelessWidget {
  const WaterDropGauge({
    super.key,
    required this.currentMl,
    required this.goalMl,
    required this.color,
    required this.trackColor,
    required this.amountLabel,
    this.semanticsLabel,
    this.dropSize = const Size(112, 128),
  });

  final double currentMl;
  final double goalMl;
  final Color color;
  final Color trackColor;
  final String amountLabel;
  final String? semanticsLabel;
  final Size dropSize;

  double get _targetProgress =>
      goalMl <= 0 ? 0 : (currentMl / goalMl).clamp(0.0, 1.0).toDouble();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final typography = context.theme.typography;

    Widget content(double progress) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.fromSize(
            size: dropSize,
            child: CustomPaint(
              painter: _WaterDropPainter(
                progress: progress.clamp(0.0, 1.0).toDouble(),
                waterColor: color,
                trackColor: trackColor,
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Text(
            amountLabel,
            textAlign: TextAlign.center,
            softWrap: true,
            style: typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        ],
      );
    }

    final body = reduceMotion
        ? content(_targetProgress)
        : TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _targetProgress),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) => content(progress),
          );

    return Semantics(
      container: true,
      label: semanticsLabel ?? amountLabel,
      excludeSemantics: true,
      child: body,
    );
  }
}

class _WaterDropPainter extends CustomPainter {
  _WaterDropPainter({
    required this.progress,
    required this.waterColor,
    required this.trackColor,
  });

  final double progress;
  final Color waterColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dropPath = Path()
      ..moveTo(w * 0.5, 0)
      ..cubicTo(w * 0.05, h * 0.40, w * 0.02, h * 0.95, w * 0.5, h)
      ..cubicTo(w * 0.98, h * 0.95, w * 0.95, h * 0.40, w * 0.5, 0)
      ..close();

    final trackPaint = Paint()..color = trackColor;
    final borderPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(dropPath, trackPaint);
    canvas.drawPath(dropPath, borderPaint);

    canvas.save();
    canvas.clipPath(dropPath);
    final levelY = h * (1 - progress.clamp(0.0, 1.0));
    final waterPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(waterColor, const Color(0xFFFFFFFF), 0.35)!,
          waterColor,
        ],
      ).createShader(Rect.fromLTRB(0, 0, w, h));
    canvas.drawRect(Rect.fromLTRB(0, levelY, w, h), waterPaint);
    canvas.restore();

    final highlightPaint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final highlightPath = Path()
      ..moveTo(w * 0.25, h * 0.65)
      ..quadraticBezierTo(w * 0.22, h * 0.75, w * 0.35, h * 0.82);
    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant _WaterDropPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.waterColor != waterColor ||
      oldDelegate.trackColor != trackColor;
}
