import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/theme/family.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({required Widget child}) {
  final theme = appThemeData(AppThemeFamily.blue, Brightness.light);
  return MaterialApp(
    theme: foruiMaterialTheme(theme),
    home: FTheme(
      data: theme,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets('keeps FButton compact while accepting taps in 44pt margin', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        child: HitTarget(
          child: FButton(
            key: const Key('button'),
            onPress: () => taps++,
            child: const Text('Save'),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byKey(const Key('button')));
    expect(rect.height, lessThan(44));
    expect(rect.height, greaterThanOrEqualTo(36));

    await tester.tapAt(rect.bottomCenter + const Offset(0, 3));
    await tester.pumpAndSettle();
    expect(taps, 1);

    await tester.tapAt(rect.topCenter - const Offset(0, 3));
    await tester.pumpAndSettle();
    expect(taps, 2);

    await tester.tapAt(rect.bottomCenter + const Offset(0, 5));
    await tester.pumpAndSettle();
    expect(taps, 2);
  });

  testWidgets('expands small icon targets on both axes', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        child: HitTarget(
          child: FButton.icon(
            key: const Key('icon'),
            size: FButtonSizeVariant.xs,
            onPress: () => taps++,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byKey(const Key('icon')));
    expect(rect.width, lessThan(44));
    expect(rect.height, lessThan(44));

    await tester.tapAt(rect.centerRight + const Offset(4, 0));
    await tester.pumpAndSettle();
    expect(taps, 1);

    await tester.tapAt(rect.bottomCenter + const Offset(0, 4));
    await tester.pumpAndSettle();
    expect(taps, 2);

    await tester.tapAt(rect.centerRight + const Offset(12, 0));
    await tester.pumpAndSettle();
    expect(taps, 2);
  });

  testWidgets('forwards margin taps to FTextField focus', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(() {
      controller.dispose();
      focusNode.dispose();
    });

    await tester.pumpWidget(
      _app(
        child: HitTarget(
          child: SizedBox(
            width: 240,
            child: FTextField(
              key: const Key('field'),
              control: FTextFieldControl.managed(controller: controller),
              focusNode: focusNode,
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byKey(const Key('field')));
    expect(rect.height, lessThan(44));

    await tester.tapAt(rect.bottomCenter + const Offset(0, 3));
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, isTrue);
  });
}
