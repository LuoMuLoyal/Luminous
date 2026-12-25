// Vendored from photosunthesis/awesome-period-tracker (BSD 3-Clause License).
// Sources: lib/domain/models/cycle_event.dart,
//          lib/domain/models/cycle_event_type.dart,
//          lib/domain/models/period_flow.dart
// Commit: 25a8692
// (https://github.com/photosunthesis/awesome-period-tracker/commit/25a8692)
// Copyright (c) 2025 Sun Adriann Envidiado
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice, this
//    list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
//
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Adapted for Luminous: dart_mappable/Firebase serialization removed in favour
// of explicit plain Dart models; CycleEventType colors map to Luminous
// SemanticColor tokens; flutter_emoji/Strings dependencies dropped. All
// business fields retained.
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Separator used when several symptoms are stored in [CycleEvent.additionalData].
const String kCycleSymptomSeparator = '|##|';

/// Kind of cycle event logged for a day.
enum CycleEventType { period, symptoms, intimacy, fertile }

extension CycleEventTypeDisplay on CycleEventType {
  /// Display label (source `name.capitalize()`).
  String get label => switch (this) {
    CycleEventType.period => 'Period',
    CycleEventType.symptoms => 'Symptoms',
    CycleEventType.intimacy => 'Intimacy',
    CycleEventType.fertile => 'Fertile',
  };

  /// Semantic colour token replacing the source static AppColors.
  SemanticColor get tone => switch (this) {
    CycleEventType.period => SemanticColor.primary,
    CycleEventType.intimacy => SemanticColor.destructive,
    CycleEventType.fertile => SemanticColor.info,
    CycleEventType.symptoms => SemanticColor.warning,
  };

  /// Icon glyph used in legends and pickers.
  IconData get icon => switch (this) {
    CycleEventType.period => Icons.radio_button_checked,
    CycleEventType.intimacy => Icons.favorite,
    CycleEventType.fertile => Icons.adjust,
    CycleEventType.symptoms => Icons.emergency_rounded,
  };
}

/// One logged (or predicted) cycle event on a day.
class CycleEvent {
  const CycleEvent({
    required this.date,
    required this.type,
    this.additionalData,
    this.isPrediction = false,
    this.isUncertainPrediction = false,
    this.id,
  });

  final String? id;
  final DateTime date;
  final CycleEventType type;

  /// Payload: flow name for periods, separator-joined symptoms for symptoms.
  final String? additionalData;
  final bool isPrediction;
  final bool isUncertainPrediction;

  DateTime get localDate => date.toLocal();

  /// Symptoms stored in [additionalData] when this is a symptoms event.
  List<String> get symptoms {
    if (type != CycleEventType.symptoms) return const <String>[];
    final data = additionalData;
    if (data == null || data.isEmpty) return const <String>[];
    return data
        .split(kCycleSymptomSeparator)
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  bool get isPeriod => type == CycleEventType.period;
}

/// Menstrual flow intensity logged with a period event.
enum PeriodFlow {
  noFlow,
  light,
  medium,
  heavy;

  /// Parses a flow by its [title], defaulting to [noFlow] when unknown.
  factory PeriodFlow.fromString(String string) => PeriodFlow.values.firstWhere(
    (flow) => flow.title.toLowerCase() == string.toLowerCase(),
    orElse: () => PeriodFlow.noFlow,
  );

  /// Human-readable title (source `camelToTitle()`).
  String get title => switch (this) {
    PeriodFlow.noFlow => 'No Flow',
    PeriodFlow.light => 'Light',
    PeriodFlow.medium => 'Medium',
    PeriodFlow.heavy => 'Heavy',
  };
}
