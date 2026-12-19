import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/widgets/common/control/date_picker.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/editor_sheet.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the stock editor for one current medicine.
Future<bool> showStockEditorSheet(
  BuildContext context, {
  required MedStockItem item,
}) async {
  final saved = await showImportedEditorSheet<bool>(
    context,
    (_) => _StockEditor(item: item),
  );
  return saved ?? false;
}

class _StockEditor extends ConsumerStatefulWidget {
  const _StockEditor({required this.item});

  final MedStockItem item;

  @override
  ConsumerState<_StockEditor> createState() => _StockEditorState();
}

class _StockEditorState extends ConsumerState<_StockEditor> {
  late final TextEditingController _stock;
  late final TextEditingController _total;
  DateTime? _refillAt;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _stock = TextEditingController(text: widget.item.stock?.toString() ?? '');
    _total = TextEditingController(text: widget.item.total?.toString() ?? '');
    _refillAt = widget.item.refillAt;
  }

  @override
  void dispose() {
    _stock.dispose();
    _total.dispose();
    super.dispose();
  }

  Future<void> _pickRefillDate() async {
    final now = DateTime.now();
    final picked = await showForuiDatePicker(
      context,
      initial: _refillAt ?? DateTime(now.year, now.month, now.day),
      first: DateTime(now.year - 1),
      last: DateTime(now.year + 10, 12, 31),
    );
    if (picked == null) return;
    setState(() => _refillAt = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final stock = int.tryParse(_stock.text.trim());
    if (stock == null || stock < 0 || stock > 100000) {
      return _showError(l10n.recordStockInvalidStock);
    }
    final totalText = _total.text.trim();
    final total = totalText.isEmpty ? null : int.tryParse(totalText);
    if (totalText.isNotEmpty &&
        (total == null || total < 0 || total > 100000 || total < stock)) {
      return _showError(l10n.recordStockInvalidTotal);
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final either = await ref
        .read(medsRepositoryProvider)
        .saveStock(
          widget.item.medId,
          SaveStockInput(stock: stock, total: total, refillAt: _refillAt),
        )
        .run();
    if (!mounted) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = userMessageFromError(failure, l10n: l10n);
      });
      return;
    }
    ref.invalidate(importedMedStockProvider);
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showImportedDeleteDialog(
      context,
      title: l10n.recordEditorDeleteConfirmTitle,
      body: l10n.recordEditorDeleteConfirmBody,
      cancelLabel: l10n.recordEditorCancel,
      confirmLabel: l10n.recordEditorDelete,
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final either = await ref
        .read(medsRepositoryProvider)
        .deleteStock(widget.item.medId)
        .run();
    if (!mounted) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = userMessageFromError(failure, l10n: l10n);
      });
      return;
    }
    ref.invalidate(importedMedStockProvider);
    Navigator.of(context).pop(true);
  }

  Future<void> _showError(String message) async {
    setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasRecord = widget.item.stock != null;
    return ImportedEditorScaffold(
      title: l10n.recordStockEditorTitle,
      saveLabel: l10n.recordEditorSave,
      saveKey: const Key('stock-editor-save'),
      onSave: _save,
      saving: _saving,
      deleteLabel: hasRecord ? l10n.recordEditorDelete : null,
      deleteKey: const Key('stock-editor-delete'),
      onDelete: hasRecord ? _delete : null,
      errorText: _error,
      errorKey: const Key('stock-editor-error'),
      children: [
        Text(
          [
            widget.item.name,
            if (widget.item.strength?.trim().isNotEmpty == true)
              widget.item.strength!.trim(),
          ].join(' · '),
          style: context.theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('stock-field-stock'),
                  control: FTextFieldControl.managed(controller: _stock),
                  label: Text(l10n.recordStockFieldStock),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: ImportedTouchTarget(
                child: FTextField(
                  key: const Key('stock-field-total'),
                  control: FTextFieldControl.managed(controller: _total),
                  label: Text(l10n.recordStockFieldTotal),
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(
          l10n.recordStockFieldRefillAt,
          style: context.theme.typography.body.xs.copyWith(
            color: SemanticColor.neutral.solid(context),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ImportedTouchTarget(
              child: FButton(
                key: const Key('stock-field-refill-date'),
                variant: FButtonVariant.outline,
                onPress: _pickRefillDate,
                child: Text(
                  _refillAt == null
                      ? l10n.recordStockPickRefillDate
                      : DateFormat('yyyy-MM-dd').format(_refillAt!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (_refillAt != null)
              ImportedTouchTarget(
                child: FButton(
                  key: const Key('stock-clear-refill-date'),
                  variant: FButtonVariant.ghost,
                  onPress: () => setState(() => _refillAt = null),
                  child: Text(
                    l10n.recordStockClearRefill,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
