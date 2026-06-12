import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitnova/providers/theme_provider.dart';
import 'package:fitnova/providers/bmi_provider.dart';
import 'package:fitnova/main.dart';

class FakeBmiProvider extends BmiProvider {
  @override
  Future<void> loadHistory() async {}

  @override
  Future<void> loadGoal() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('BMICalculator title check smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<BmiProvider>(create: (_) => FakeBmiProvider()),
        ],
        child: const BmiCalculatorApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify that the title 'BMICalculator' is displayed.
    expect(find.text('BMICalculator'), findsOneWidget);
  });
}
