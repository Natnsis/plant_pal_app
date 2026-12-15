import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:plant_app/main.dart';
import 'package:plant_app/routes.dart';

/// Opens every entry in the screen catalog and fails on any build, layout or
/// overflow error. Loads DynaPuff so text measures like it does on a device.
void main() {
  setUpAll(() async {
    final font = FontLoader('DynaPuff');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(rootBundle.load('assets/fonts/dynapuff/DynaPuff-$w.ttf'));
    }
    await font.load();
  });

  testWidgets('every catalog entry renders cleanly', (tester) async {
    // Tall first, so the lazy list builds every row and we can read the labels.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 12000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlantPalApp(initialRoute: R.catalog));
    await tester.pumpAndSettle();
    final labels = [
      for (final e
          in find
              .descendant(of: find.byType(FTile), matching: find.byType(Text))
              .evaluate())
        (e.widget as Text).data!,
    ];
    expect(labels.length, greaterThan(40));

    // Then a real phone.
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    final failures = <String>[];
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);

    final seen = <String, int>{};
    for (final label in labels) {
      // Some labels repeat across groups; take each occurrence in turn.
      final n = seen[label] = (seen[label] ?? -1) + 1;
      final row = find.widgetWithText(FTile, label).at(n);
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(row);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final error = tester.takeException();
      if (error != null) {
        failures.add('$label: ${error.toString().split('\n').first}');
      }
      // Back to the catalog, whatever was opened (route, sheet or both).
      nav.popUntil((r) => r.settings.name == R.catalog);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final popError = tester.takeException();
      if (popError != null) {
        failures.add(
          '$label (closing): ${popError.toString().split('\n').first}',
        );
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
