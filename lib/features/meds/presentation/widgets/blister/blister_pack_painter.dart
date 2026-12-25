// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/widgets/blister_pack_painter.dart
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
// Adapted for Luminous: medtracker AppPalette constants replaced with local
// palette constants; Material import switched to material_ui. Painters and
// raster cache are unchanged.
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

const _inkBlack = Color(0xFF0B0B0D);
const _white = Color(0xFFFFFFFF);
const _capsuleRed = Color(0xFFE2575D);

/// One inset blister well. Cheap gradients only: no blur, no saveLayer.
class BlisterSlotPainter extends CustomPainter {
  const BlisterSlotPainter({this.lift = 0});

  /// A one-shot brightness lift at the slot edge after a capsule lands.
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final double radius = size.width * 0.5;
    final well = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(well);

    final fill = Paint()
      ..shader = ui.Gradient.linear(
        rect.topLeft,
        rect.bottomRight,
        <Color>[
          _inkBlack.withValues(alpha: 0.50),
          _inkBlack.withValues(alpha: 0.18),
        ],
        <double>[0, 1],
      );
    canvas.drawPath(path, fill);

    // Soft inner shadow at the top-left edge.
    final inner = Path()..addRRect(well.deflate(1.1));
    final shadow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = ui.Gradient.linear(rect.topLeft, rect.center, <Color>[
        _inkBlack.withValues(alpha: 0.55),
        _inkBlack.withValues(alpha: 0),
      ]);
    canvas.drawPath(inner, shadow);

    // Faint reflected light on the bottom-right rim.
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..shader = ui.Gradient.linear(rect.bottomRight, rect.center, <Color>[
        _white.withValues(alpha: 0.18 + lift * 0.20),
        _white.withValues(alpha: 0),
      ]);
    canvas.drawPath(inner, edge);

    if (lift <= 0.001) return;
    final liftStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _white.withValues(alpha: lift * 0.18);
    canvas.drawRRect(well.deflate(0.6), liftStroke);
  }

  @override
  bool shouldRepaint(BlisterSlotPainter oldDelegate) =>
      oldDelegate.lift != lift;
}

/// Draws a two-tone capsule. The widget normally uses a cached raster of this
/// painter; the painter remains the renderer for software test surfaces.
class BlisterCapsulePainter extends CustomPainter {
  const BlisterCapsulePainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final double radius = size.height * 0.5;
    final capsule = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(capsule);
    final Color red = Color.alphaBlend(
      accent.withValues(alpha: 0.28),
      _capsuleRed,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * 0.5, size.height),
      Paint()..color = _white,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.5, 0, size.width * 0.5, size.height),
      Paint()..color = red,
    );
    final seam = Paint()
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.46, 0),
        Offset(size.width * 0.54, size.height),
        <Color>[
          _inkBlack.withValues(alpha: 0),
          _inkBlack.withValues(alpha: 0.12),
          _inkBlack.withValues(alpha: 0),
        ],
        <double>[0, 0.5, 1],
      );
    canvas.drawRect(rect, seam);
    final gloss = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, size.height * 0.10),
        Offset(0, size.height * 0.42),
        <Color>[_white.withValues(alpha: 0.48), _white.withValues(alpha: 0)],
      );
    canvas.drawRect(rect, gloss);
    canvas.restore();
    canvas.drawRRect(
      capsule.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = _white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(BlisterCapsulePainter oldDelegate) =>
      oldDelegate.accent != accent;
}

/// Session cache for capsule rasters. Keyed by logical size, pixel ratio, and
/// resolved accent. At most one raster per medication accent/size combination.
abstract final class BlisterCapsuleCache {
  static const int _maxEntries = 24;
  static final Map<_CapsuleKey, ui.Image> _images = <_CapsuleKey, ui.Image>{};

  static ui.Image? image({
    required double width,
    required double height,
    required double pixelRatio,
    required Color accent,
  }) {
    final double ratio = pixelRatio.clamp(1.0, 4.0);
    final key = _CapsuleKey(
      width: width,
      height: height,
      pixelRatio: ratio,
      accent: accent.toARGB32(),
    );
    final cached = _images[key];
    if (cached != null) return cached;
    final raster = _raster(
      width: width,
      height: height,
      pixelRatio: ratio,
      accent: accent,
    );
    if (raster != null) {
      if (_images.length >= _maxEntries) {
        _images.remove(_images.keys.first);
      }
      _images[key] = raster;
    }
    return raster;
  }

  static ui.Image? _raster({
    required double width,
    required double height,
    required double pixelRatio,
    required Color accent,
  }) {
    ui.Picture? picture;
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.scale(pixelRatio);
      BlisterCapsulePainter(accent: accent).paint(canvas, Size(width, height));
      picture = recorder.endRecording();
      return picture.toImageSync(
        (width * pixelRatio).ceil(),
        (height * pixelRatio).ceil(),
      );
    } on Object {
      return null;
    } finally {
      picture?.dispose();
    }
  }
}

@immutable
class _CapsuleKey {
  const _CapsuleKey({
    required this.width,
    required this.height,
    required this.pixelRatio,
    required this.accent,
  });

  final double width;
  final double height;
  final double pixelRatio;
  final int accent;

  @override
  bool operator ==(Object other) {
    return other is _CapsuleKey &&
        other.width == width &&
        other.height == height &&
        other.pixelRatio == pixelRatio &&
        other.accent == accent;
  }

  @override
  int get hashCode => Object.hash(width, height, pixelRatio, accent);
}
