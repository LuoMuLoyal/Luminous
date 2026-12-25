// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/widgets/press_scale.dart, lib/core/utils/haptics.dart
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
// Adapted for Luminous: medtracker Motion renamed to MedMotion; Haptics helper
// inlined; Material import switched to material_ui and services import kept
// for HapticFeedback. Gesture handling unchanged.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Spring press feedback for every tappable surface.
///
/// Feedback begins on pointer down, before the tap gesture arena resolves, and
/// reverses immediately on cancel, drag-out, or release.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.haptic = true,
    this.hapticType = HapticType.tap,
    this.behavior = HitTestBehavior.opaque,
    this.brightnessLift = 0,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final HapticType hapticType;
  final HitTestBehavior behavior;

  /// Subtle brightness added while pressed. Used on compact controls where
  /// the extra layer is cheap; large cards rely on scale alone.
  final double brightnessLift;

  @override
  State<PressScale> createState() => _PressScaleState();
}

/// Haptic feedback style used on press / selection.
enum HapticType { tap, select }

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  int? _pointer;
  Offset? _downPosition;
  bool _pressed = false;
  bool _hapticFired = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _animateTo(double target, SpringDescription spring) {
    if (!mounted) return;
    MedMotion.springTo(
      _controller,
      target,
      spring: spring,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
  }

  void _press(PointerDownEvent event) {
    if (!_enabled) return;
    _pointer = event.pointer;
    _downPosition = event.localPosition;
    _pressed = true;
    _hapticFired = false;
    if (widget.haptic && widget.hapticType == HapticType.tap) {
      _hapticFired = true;
      unawaited(HapticFeedback.lightImpact());
    }
    _animateTo(widget.scale, MedMotion.press);
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer || _downPosition == null) return;
    final double distance = (event.localPosition - _downPosition!).distance;
    if (distance > 12 && _pressed) {
      _pressed = false;
      _pointer = null;
      _animateTo(1, MedMotion.press);
    }
  }

  void _release(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _pressed = false;
    _animateTo(1, MedMotion.press);
  }

  void _cancel(PointerCancelEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _pressed = false;
    _animateTo(1, MedMotion.press);
  }

  void _handleTap() {
    if (widget.haptic &&
        widget.hapticType == HapticType.select &&
        !_hapticFired) {
      _hapticFired = true;
      unawaited(HapticFeedback.selectionClick());
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = _enabled;
    return Listener(
      behavior: widget.behavior,
      onPointerDown: enabled ? _press : null,
      onPointerMove: enabled ? _move : null,
      onPointerUp: enabled ? _release : null,
      onPointerCancel: enabled ? _cancel : null,
      child: GestureDetector(
        behavior: widget.behavior,
        onTap: widget.onTap == null ? null : _handleTap,
        onLongPress: widget.onLongPress,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            return Transform.scale(scale: _controller.value, child: child);
          },
          child: widget.child,
        ),
      ),
    );
  }
}
