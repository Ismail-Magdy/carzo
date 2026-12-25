import 'package:carzo/features/chat/presentation/screens/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatScreen', () {
    testWidgets('shows only the Customer Service option', (tester) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(366, 815),
          builder: (_, _) => const MaterialApp(home: ChatScreen()),
        ),
      );

      expect(find.text('Customer Service Center'), findsOneWidget);
      expect(find.text('Help Support Chat'), findsNothing);
    });
  });
}
