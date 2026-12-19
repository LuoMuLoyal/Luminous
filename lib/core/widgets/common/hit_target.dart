import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Minimum interactive target extent recommended by the Apple Human Interface
/// Guidelines (44pt).
const double kMinHitTargetExtent = 44;

/// Expands the interactive hit region of [child] to at least
/// [minWidth] × [minHeight] without changing its layout size or visual
/// footprint.
///
/// The compact Forui baseline draws controls at 24–40dp. Wrapping a control in
/// [HitTarget] leaves layout and painting untouched; pointer events in the
/// margin around the child are redirected to the child's nearest in-bounds
/// point. This keeps dense pages compact while meeting HIG's 44pt tap target.
///
/// Hit margins of adjacent targets can overlap when their visual gap is
/// smaller than the expansion (up to 8dp for a 36dp control): Flutter hit
/// testing resolves overlaps in paint order, so the later sibling wins.
class HitTarget extends SingleChildRenderObjectWidget {
  const HitTarget({
    super.key,
    required Widget super.child,
    this.minWidth = kMinHitTargetExtent,
    this.minHeight = kMinHitTargetExtent,
  });

  final double minWidth;
  final double minHeight;

  @override
  RenderHitTarget createRenderObject(BuildContext context) =>
      RenderHitTarget(minWidth, minHeight);

  @override
  void updateRenderObject(BuildContext context, RenderHitTarget renderObject) {
    renderObject
      ..minWidth = minWidth
      ..minHeight = minHeight;
  }
}

/// Render object behind [HitTarget]. Lays out and paints its child unchanged;
/// only [hitTest] accepts the invisible margin around the child.
class RenderHitTarget extends RenderProxyBox {
  RenderHitTarget(this._minWidth, this._minHeight);

  double _minWidth;
  double _minHeight;

  set minWidth(double value) {
    if (_minWidth == value) return;
    _minWidth = value;
    markNeedsSemanticsUpdate();
  }

  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
    markNeedsSemanticsUpdate();
  }

  double get _expandX => math.max(0.0, (_minWidth - size.width) / 2);
  double get _expandY => math.max(0.0, (_minHeight - size.height) / 2);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    final bounds = Offset.zero & size;
    final target = Rect.fromLTRB(
      bounds.left - _expandX,
      bounds.top - _expandY,
      bounds.right + _expandX,
      bounds.bottom + _expandY,
    );
    if (!target.contains(position)) return false;
    if (bounds.contains(position)) {
      return child.hitTest(result, position: position);
    }

    // Outside the child's own box: redirect the pointer to the nearest point
    // inside it and keep the pointer-event transform consistent with that
    // redirected location so gesture local positions stay valid.
    final shifted = Offset(
      _inward(position.dx, size.width),
      _inward(position.dy, size.height),
    );
    return result.addWithRawTransform(
      transform: Matrix4.translationValues(
        shifted.dx - position.dx,
        shifted.dy - position.dy,
        0,
      ),
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  static double _inward(double value, double extent) {
    if (extent <= 0) return 0;
    if (value < 0) return math.min(0.01, extent / 2);
    if (value >= extent) return math.max(extent - 0.01, extent / 2);
    return value;
  }
}
