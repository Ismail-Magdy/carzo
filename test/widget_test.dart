import 'package:carzo/carzo_app.dart';
import 'package:carzo/core/routes/app_router.dart';
import 'package:carzo/features/get_started/presentation/screens/get_started_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App boots to the Get Started screen', (tester) async {
    // Phone-sized surface matching the ScreenUtil design size (366x815).
    tester.view.physicalSize = const Size(1098, 2445);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(CarzoApp(appRouter: AppRouter()));
    await tester.pumpAndSettle();

    expect(find.byType(GetStartedScreen), findsOneWidget);
    expect(find.text("Welcome to\nCarzo."), findsOneWidget);
  });
}
