import 'package:flutter_test/flutter_test.dart';
import 'package:plant_app/main.dart';
import 'package:plant_app/routes.dart';

void main() {
  testWidgets('splash moves on to welcome', (tester) async {
    await tester.pumpWidget(const PlantPalApp());
    expect(find.text('PLANTPAL'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('home shows today’s tasks', (tester) async {
    await tester.pumpWidget(const PlantPalApp(initialRoute: R.home));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
  });
}
