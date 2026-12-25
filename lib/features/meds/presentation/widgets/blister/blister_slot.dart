// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/widgets/blister_slot.dart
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
// Adapted for Luminous: import switched from flutter/widgets.dart to
// material_ui. Models are unchanged.
import 'package:material_ui/material_ui.dart';

/// Visual state of one well in a blister strip.
enum BlisterSlotState { empty, filled, paused }

/// Data-agnostic slot model. The strip never imports medications or providers.
@immutable
class BlisterSlot {
  const BlisterSlot.empty()
    : id = null,
      name = null,
      accent = null,
      state = BlisterSlotState.empty;

  const BlisterSlot.filled({
    required this.id,
    required this.name,
    required this.accent,
    this.state = BlisterSlotState.filled,
  });

  final String? id;
  final String? name;
  final Color? accent;
  final BlisterSlotState state;

  bool get isFilled => state != BlisterSlotState.empty;

  bool get isPaused => state == BlisterSlotState.paused;

  /// Stable key source for animations and semantics.
  String get animationKey => id ?? 'empty';
}

/// The seven visible wells plus a hidden overflow count.
@immutable
class BlisterStripData {
  const BlisterStripData({required this.slots, this.overflow = 0});

  static const BlisterStripData empty = BlisterStripData(
    slots: <BlisterSlot>[
      BlisterSlot.empty(),
      BlisterSlot.empty(),
      BlisterSlot.empty(),
      BlisterSlot.empty(),
      BlisterSlot.empty(),
      BlisterSlot.empty(),
      BlisterSlot.empty(),
    ],
  );

  final List<BlisterSlot> slots;
  final int overflow;

  int get filledCount =>
      slots.where((BlisterSlot slot) => slot.isFilled).length;
}
