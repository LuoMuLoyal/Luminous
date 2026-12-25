// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Sources: lib/core/widgets/blister_pack_slot.dart,
//          lib/core/widgets/blister_overflow_label.dart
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
// Adapted for Luminous: l10n lookups replaced with explicit label props;
// medtracker AppColors/Motion replaced with host tokens and MedMotion;
// Material import switched to material_ui. Capsule rendering is unchanged.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../common/light_glass.dart';
import '../common/motion.dart';
import '../common/press_scale.dart';
import 'blister_pack_painter.dart';
import 'blister_slot.dart';

const _capsuleRed = Color(0xFFE2575D);
const _white = Color(0xFFFFFFFF);

/// One well plus its optional capsule. The well paints the inset shading; the
/// capsule is a cached raster so the drop uses Transforms only.
class BlisterSlotView extends StatelessWidget {
  const BlisterSlotView({
    super.key,
    required this.slot,
    required this.width,
    required this.height,
    required this.reveal,
    required this.onTap,
    this.drop,
    this.land,
    this.dropping = false,
    this.landing = false,
    this.emptySlotLabel = 'Empty slot, add medication',
  });

  final BlisterSlot slot;
  final double width;
  final double height;
  final Animation<double> reveal;
  final VoidCallback onTap;
  final Animation<double>? drop;
  final Animation<double>? land;
  final bool dropping;
  final bool landing;

  /// Semantics label announced for an empty well.
  final String emptySlotLabel;

  @override
  Widget build(BuildContext context) {
    final label = slot.isFilled ? (slot.name ?? '') : emptySlotLabel;
    final dropAnimation = drop;
    final landAnimation = land;
    Widget content = _content(context);
    if (dropping && dropAnimation != null && landAnimation != null) {
      content = AnimatedBuilder(
        key: ValueKey<String>('blister-filling-${slot.animationKey}'),
        animation: Listenable.merge(<Listenable>[dropAnimation, landAnimation]),
        builder: (BuildContext context, Widget? child) {
          final double t = dropAnimation.value.clamp(0.0, 1.3);
          final double landT = landAnimation.value.clamp(0.0, 1.0);
          final double squash = landing
              ? 1 - MedMotion.blisterLandSquash * (1 - landT)
              : 1.0;
          return Transform.translate(
            offset: Offset(0, (1 - t) * MedMotion.blisterDropDistance),
            child: Transform.rotate(
              angle: (1 - t) * MedMotion.blisterDropRotation * math.pi / 180,
              child: Transform.scale(
                scale:
                    MedMotion.blisterDropScale +
                    (1 - MedMotion.blisterDropScale) * t,
                child: Transform.scale(
                  scaleY: squash,
                  child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                ),
              ),
            ),
          );
        },
        child: content,
      );
    }
    Widget well = CustomPaint(
      painter: const BlisterSlotPainter(lift: 0),
      child: Center(child: content),
    );
    if (landing && landAnimation != null) {
      well = AnimatedBuilder(
        animation: landAnimation,
        builder: (BuildContext context, Widget? child) {
          return CustomPaint(
            painter: BlisterSlotPainter(
              lift: (1 - landAnimation.value).clamp(0.0, 1.0),
            ),
            child: child,
          );
        },
        child: Center(child: content),
      );
    }
    return PressScale(
      scale: 0.94,
      onTap: onTap,
      child: Semantics(
        button: true,
        label: label,
        child: SizedBox(
          width: width,
          height: height,
          child: FadeTransition(
            opacity: reveal,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(reveal),
              child: well,
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (!slot.isFilled) {
      return const SizedBox.expand(key: ValueKey<String>('empty'));
    }
    final double capsuleWidth = width * 0.74;
    final double capsuleHeight = width * 0.34;
    final double pad = capsuleHeight * 0.55;
    final Widget capsule = _Capsule(
      width: capsuleWidth,
      height: capsuleHeight,
      pad: pad,
      accent: slot.accent ?? _capsuleRed,
    );
    return AnimatedSwitcher(
      duration: MedMotion.respect(context, MedMotion.medium),
      switchInCurve: MedMotion.easeOut,
      switchOutCurve: MedMotion.easeIn,
      transitionBuilder: (Widget child, Animation<double> animation) {
        final Animation<double> curve = CurvedAnimation(
          parent: animation,
          curve: MedMotion.sheetCurve,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.86, end: 1).animate(curve),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>(slot.animationKey),
        child: AnimatedOpacity(
          opacity: slot.isPaused ? 0.4 : 1,
          duration: MedMotion.respect(context, MedMotion.medium),
          curve: MedMotion.easeOut,
          child: Transform.rotate(angle: _tiltFor(slot.id), child: capsule),
        ),
      ),
    );
  }

  /// Deterministic FNV-1a hash keeps each capsule's tilt stable for the id.
  static double _tiltFor(String? id) {
    if (id == null || id.isEmpty) return 0;
    var hash = 2166136261;
    for (final int unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return ((hash % 37) - 18) * math.pi / 180;
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.width,
    required this.height,
    required this.pad,
    required this.accent,
  });

  final double width;
  final double height;
  final double pad;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final ui.Image? image = BlisterCapsuleCache.image(
      width: width,
      height: height,
      pixelRatio: dpr,
      accent: accent,
    );
    final Widget raster = image == null
        ? CustomPaint(
            size: Size(width, height),
            painter: BlisterCapsulePainter(accent: accent),
          )
        : RawImage(
            image: image,
            width: width,
            height: height,
            filterQuality: FilterQuality.low,
          );
    return SizedBox(
      width: width + pad * 2,
      height: height + pad * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[Positioned(left: pad, top: pad, child: raster)],
      ),
    );
  }
}

/// The +N capsule at the end of a full strip.
class BlisterOverflowLabel extends StatelessWidget {
  const BlisterOverflowLabel({
    super.key,
    required this.label,
    required this.width,
  });

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 24,
      child: LightGlass(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        fill: _white.withValues(alpha: 0.16),
        borderStart: _white.withValues(alpha: 0.34),
        borderEnd: _white.withValues(alpha: 0.06),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: _white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
