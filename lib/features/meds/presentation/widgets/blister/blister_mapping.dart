// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/features/medications/utils/blister_mapping.dart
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
// Adapted for Luminous: AccentPalette values now come from the ported
// accent_palette.dart; an optional accent resolver lets hosts supply their own
// SemanticColor-derived colors. Mapping order/overflow behaviour is unchanged.
import 'package:material_ui/material_ui.dart';

import '../taper/accent_palette.dart';
import '../taper/medication.dart';
import 'blister_slot.dart';

/// Maps medications onto the seven-slot strip.
///
/// The repository returns newest first; the strip fills oldest first from the
/// start edge. Finished medications never occupy a slot.
///
/// [accentFor] overrides the capsule accent for a medication's `accentIndex`;
/// when omitted the ported [AccentPalette] fill is used.
BlisterStripData blisterStripFor(
  List<Medication> medications, {
  Color Function(int accentIndex)? accentFor,
}) {
  final List<Medication> visible =
      medications
          .where(
            (Medication medication) =>
                medication.bucket != MedicationBucket.finished,
          )
          .toList()
        ..sort((Medication a, Medication b) {
          final int byDate = a.createdAt.compareTo(b.createdAt);
          if (byDate != 0) return byDate;
          return (a.id ?? 0).compareTo(b.id ?? 0);
        });
  final List<Medication> shown = visible.take(7).toList();
  final List<BlisterSlot> slots = <BlisterSlot>[
    for (int index = 0; index < 7; index++)
      if (index < shown.length)
        BlisterSlot.filled(
          id:
              shown[index].id?.toString() ??
              shown[index].createdAt.millisecondsSinceEpoch.toString(),
          name: shown[index].name,
          accent:
              accentFor?.call(shown[index].accentIndex) ??
              AccentPalette.at(shown[index].accentIndex).fill,
          state: shown[index].isPaused
              ? BlisterSlotState.paused
              : BlisterSlotState.filled,
        )
      else
        const BlisterSlot.empty(),
  ];
  return BlisterStripData(
    slots: slots,
    overflow: visible.length > 7 ? visible.length - 7 : 0,
  );
}
