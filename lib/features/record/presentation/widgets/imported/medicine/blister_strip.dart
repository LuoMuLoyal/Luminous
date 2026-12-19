// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/widgets/blister_pack.dart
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
// Adapted for Luminous: BlisterPack renamed to BlisterStrip; l10n strings
// replaced with explicit label props; AppPalette glass colors replaced with
// host-token defaults (fill/border overrides remain); GlassPerformanceMonitor
// coupling removed; Material import switched to material_ui. Entrance stagger
// and drop/land animations are unchanged.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'blister/blister_slot.dart';
import 'blister/blister_slot_view.dart';
import 'common/light_glass.dart';
import 'common/motion.dart';

export 'blister/blister_mapping.dart' show blisterStripFor;
export 'blister/blister_slot.dart';

/// A data-agnostic glass blister strip with seven wells.
///
/// The strip never imports medications or providers. Callers map domain data
/// to [BlisterStripData], tap a filled slot, or ask to add a medication.
class BlisterStrip extends StatefulWidget {
  const BlisterStrip({
    super.key,
    required this.data,
    required this.onEmptyTap,
    required this.onFilledTap,
    this.compact = false,
    this.allowFillAnimation = true,
    this.emptySlotSemanticsLabel = 'Empty slot, add medication',
    this.filledSemanticsBuilder,
    this.overflowLabelBuilder,
    this.fill,
    this.borderStart,
    this.borderEnd,
  });

  final BlisterStripData data;
  final VoidCallback onEmptyTap;
  final ValueChanged<BlisterSlot> onFilledTap;

  /// Hides extra vertical breathing room when the hero is short.
  final bool compact;

  /// False while the first real list is still loading. The first data load
  /// then fills silently instead of pretending a medication was just added.
  final bool allowFillAnimation;

  /// Semantics label for an empty well.
  final String emptySlotSemanticsLabel;

  /// Semantics summary, defaulting to `"filled of total slots filled"`.
  final String Function(int filled, int total)? filledSemanticsBuilder;

  /// Label for the overflow pill, defaulting to `"+count"`.
  final String Function(int count)? overflowLabelBuilder;

  /// Optional glass overrides; defaults come from host tokens.
  final Color? fill;
  final Color? borderStart;
  final Color? borderEnd;

  @override
  State<BlisterStrip> createState() => _BlisterStripState();
}

class _BlisterStripState extends State<BlisterStrip>
    with TickerProviderStateMixin {
  static const int _slotCount = 7;

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: MedMotion.blisterEntrance,
  );
  late final AnimationController _drop = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  late final AnimationController _land = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  List<String?> _previousIds = const <String?>[];
  int? _dropIndex;
  String? _dropId;
  bool _landing = false;
  bool _started = false;
  bool _reduceMotion = false;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    _remember(widget.data);
    _drop.addStatusListener(_onDropStatus);
    _land.addStatusListener(_onLandStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (_started) return;
    _started = true;
    if (_reduceMotion || !_tickerEnabled) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void didUpdateWidget(covariant BlisterStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final List<String?> nextIds = _idsFor(widget.data);
    final int previousFilled = _previousIds.whereType<String>().length;
    final int nextFilled = nextIds.whereType<String>().length;
    if (nextFilled > previousFilled &&
        widget.allowFillAnimation &&
        oldWidget.allowFillAnimation &&
        _tickerEnabled &&
        !_reduceMotion) {
      for (int index = 0; index < _slotCount; index++) {
        final String? next = index < nextIds.length ? nextIds[index] : null;
        final String? previous = index < _previousIds.length
            ? _previousIds[index]
            : null;
        if (next != null && next != previous) {
          _startDrop(index);
          break;
        }
      }
    }
    _remember(widget.data);
    if (_dropIndex != null) {
      final List<BlisterSlot> slots = _paddedSlots();
      final BlisterSlot slot = slots[_dropIndex!];
      if (slot.id != _dropId) _clearDrop();
    }
  }

  @override
  void dispose() {
    _drop.removeStatusListener(_onDropStatus);
    _land.removeStatusListener(_onLandStatus);
    _entrance.dispose();
    _drop.dispose();
    _land.dispose();
    super.dispose();
  }

  List<String?> _idsFor(BlisterStripData data) {
    return <String?>[
      for (int index = 0; index < _slotCount; index++)
        index < data.slots.length && data.slots[index].isFilled
            ? data.slots[index].id
            : null,
    ];
  }

  List<BlisterSlot> _paddedSlots() {
    return <BlisterSlot>[
      for (int index = 0; index < _slotCount; index++)
        index < widget.data.slots.length
            ? widget.data.slots[index]
            : const BlisterSlot.empty(),
    ];
  }

  void _remember(BlisterStripData data) {
    _previousIds = _idsFor(data);
  }

  void _startDrop(int index) {
    final List<BlisterSlot> slots = _paddedSlots();
    final BlisterSlot slot = slots[index];
    if (!slot.isFilled) return;
    setState(() {
      _dropIndex = index;
      _dropId = slot.id;
      _landing = false;
    });
    _drop.stop();
    _land.stop();
    _drop.value = 0;
    _land.value = 0;
    MedMotion.springTo(_drop, 1, spring: MedMotion.bouncy);
  }

  void _onDropStatus(AnimationStatus status) {
    if (!mounted || status != AnimationStatus.completed || _dropIndex == null) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    setState(() => _landing = true);
    MedMotion.springTo(_land, 1, spring: MedMotion.snappy);
  }

  void _onLandStatus(AnimationStatus status) {
    if (!mounted || status != AnimationStatus.completed) return;
    _clearDrop();
  }

  void _clearDrop() {
    if (!mounted) return;
    setState(() {
      _dropIndex = null;
      _dropId = null;
      _landing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<BlisterSlot> slots = _paddedSlots();
    final int filled = slots.where((BlisterSlot slot) => slot.isFilled).length;
    final summary =
        widget.filledSemanticsBuilder?.call(filled, _slotCount) ??
        '$filled of $_slotCount slots filled';
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: summary,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 280;
          const double horizontalPadding = 10;
          final bool hasOverflow = widget.data.overflow > 0;
          final double gap = width < 300 ? 4 : 6;
          final double overflowWidth = hasOverflow ? 34 : 0;
          final double usable = width - horizontalPadding * 2;
          final double slotWidth =
              ((usable -
                          gap * (_slotCount - 1) -
                          (hasOverflow ? gap + overflowWidth : 0)) /
                      _slotCount)
                  .clamp(18.0, 30.0);
          final double slotHeight = slotWidth * 46 / 30;
          final int totalMs = MedMotion.blisterEntrance.inMilliseconds;
          final List<Widget> children = <Widget>[];
          for (int index = 0; index < _slotCount; index++) {
            if (index > 0) children.add(SizedBox(width: gap));
            final BlisterSlot slot = slots[index];
            final bool dropping =
                _dropIndex == index && _dropId == slot.id && slot.isFilled;
            final double startMs =
                (index * MedMotion.blisterStagger.inMilliseconds)
                    .clamp(0, totalMs - 1)
                    .toDouble();
            final double endMs =
                (startMs + MedMotion.blisterReveal.inMilliseconds)
                    .clamp(1, totalMs)
                    .toDouble();
            final Animation<double> reveal = CurvedAnimation(
              parent: _entrance,
              curve: Interval(
                startMs / totalMs,
                endMs / totalMs,
                curve: MedMotion.easeOut,
              ),
            );
            children.add(
              BlisterSlotView(
                key: ValueKey<String>('blister-slot-$index'),
                slot: slot,
                width: slotWidth,
                height: slotHeight,
                reveal: reveal,
                drop: dropping ? _drop : null,
                land: dropping ? _land : null,
                dropping: dropping,
                landing: dropping && _landing,
                emptySlotLabel: widget.emptySlotSemanticsLabel,
                onTap: slot.isFilled
                    ? () => widget.onFilledTap(slot)
                    : widget.onEmptyTap,
              ),
            );
          }
          if (hasOverflow) {
            children.add(SizedBox(width: gap));
            children.add(
              BlisterOverflowLabel(
                width: overflowWidth,
                label:
                    widget.overflowLabelBuilder?.call(widget.data.overflow) ??
                    '+${widget.data.overflow}',
              ),
            );
          }
          return LightGlass(
            key: const ValueKey<String>('blister-strip'),
            borderRadius: const BorderRadius.all(Radius.circular(26)),
            fill: widget.fill,
            borderStart: widget.borderStart,
            borderEnd: widget.borderEnd,
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: horizontalPadding,
              vertical: widget.compact ? 8 : 9,
            ),
            child: Row(mainAxisSize: MainAxisSize.max, children: children),
          );
        },
      ),
    );
  }
}
