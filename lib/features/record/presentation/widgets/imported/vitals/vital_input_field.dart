// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Source: lib/presentation/widgets/vital_input_field.dart
// Commit: 146409e
// (https://github.com/mandarnilange/health_tracker_reports/commit/146409e)
// Copyright (c) 2025 Mandar Nilange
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
// Adapted for Luminous: Forui controls and host tokens replace Material
// widgets, visible labels are caller-supplied for localisation, and the
// energy/adherence variants are mapped onto Forui slider/switch controls.
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import '../lab/reports/vital_models.dart';

/// Input control for one vital sign measurement.
class VitalInputField extends StatefulWidget {
  const VitalInputField({
    super.key,
    required this.type,
    required this.label,
    this.initialValue,
    this.initialSecondaryValue,
    this.secondaryLabel,
    this.onValueChanged,
    this.onSecondaryValueChanged,
  });

  final VitalType type;
  final String label;
  final double? initialValue;
  final double? initialSecondaryValue;
  final String? secondaryLabel;
  final ValueChanged<double>? onValueChanged;
  final ValueChanged<double>? onSecondaryValueChanged;

  @override
  State<VitalInputField> createState() => _VitalInputFieldState();
}

class _VitalInputFieldState extends State<VitalInputField> {
  TextEditingController? _primaryController;
  TextEditingController? _secondaryController;
  double? _sliderValue;
  bool? _toggleValue;

  bool get _usesSlider => widget.type == VitalType.energyLevel;
  bool get _usesToggle => widget.type == VitalType.medicationAdherence;
  bool get _hasSecondary => widget.type == VitalType.bloodPressureSystolic;

  @override
  void initState() {
    super.initState();
    if (_usesSlider) {
      _sliderValue = (widget.initialValue ?? 5).clamp(1, 10).toDouble();
    } else if (_usesToggle) {
      _toggleValue = (widget.initialValue ?? 0) > 0;
    } else {
      _primaryController = TextEditingController(
        text: widget.initialValue?.toStringAsFixed(0) ?? '',
      );
      if (_hasSecondary) {
        _secondaryController = TextEditingController(
          text: widget.initialSecondaryValue?.toStringAsFixed(0) ?? '',
        );
      }
    }
  }

  @override
  void dispose() {
    _primaryController?.dispose();
    _secondaryController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_usesSlider) return _buildEnergySlider(context);
    if (_usesToggle) return _buildToggle(context);
    return _buildTextFields();
  }

  Widget _buildTextFields() {
    final unit = VitalReferenceDefaults.getUnit(widget.type);
    final primaryLabel = unit.isEmpty
        ? widget.label
        : '${widget.label} ($unit)';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FTextField(
          key: const Key('vital-input-primary'),
          control: FTextFieldControl.managed(
            controller: _primaryController!,
            onChange: (value) {
              final parsed = double.tryParse(value.text.trim());
              if (parsed != null) widget.onValueChanged?.call(parsed);
            },
          ),
          label: Text(primaryLabel),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        if (_secondaryController != null) ...[
          const SizedBox(height: Spacing.md),
          FTextField(
            key: const Key('vital-input-secondary'),
            control: FTextFieldControl.managed(
              controller: _secondaryController!,
              onChange: (value) {
                final parsed = double.tryParse(value.text.trim());
                if (parsed != null) {
                  widget.onSecondaryValueChanged?.call(parsed);
                }
              },
            ),
            label: Text(widget.secondaryLabel ?? widget.label),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ],
    );
  }

  Widget _buildEnergySlider(BuildContext context) {
    final value = _sliderValue ?? 5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: context.theme.typography.body.sm),
        FSlider(
          key: const Key('vital-input-slider'),
          control: FSliderControl.liftedContinuous(
            value: FSliderValue(max: ((value - 1) / 9).clamp(0.0, 1.0)),
            onChange: (next) {
              final mapped = (1 + next.max * 9).clamp(1.0, 10.0);
              setState(() => _sliderValue = mapped);
              widget.onValueChanged?.call(mapped);
            },
          ),
        ),
        Text(
          value.round().toString(),
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
      ],
    );
  }

  Widget _buildToggle(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(widget.label, style: context.theme.typography.body.sm),
        ),
        FSwitch(
          key: const Key('vital-input-toggle'),
          value: _toggleValue ?? false,
          onChange: (value) {
            setState(() => _toggleValue = value);
            widget.onValueChanged?.call(value ? 1 : 0);
          },
        ),
      ],
    );
  }
}
