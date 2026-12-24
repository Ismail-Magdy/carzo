import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:carzo/core/widgets/no_cars_available.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => ScreenUtilInit(
  designSize: const Size(366, 815),
  builder: (_, _) => MaterialApp(home: Scaffold(body: home)),
);

void main() {
  group('NoCarsAvailable', () {
    testWidgets('shows the default title and message', (tester) async {
      await tester.pumpWidget(_app(const NoCarsAvailable()));

      expect(find.text('No Cars Available'), findsOneWidget);
      expect(
        find.text(
          'Sorry, there are no cars currently available. '
          'Please check back later.',
        ),
        findsOneWidget,
      );
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('accepts a custom title and message', (tester) async {
      await tester.pumpWidget(
        _app(const NoCarsAvailable(title: 'No results', message: 'Try again')),
      );

      expect(find.text('No results'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('CustomConfirmDialog.show', () {
    Future<bool?> openAndTap(WidgetTester tester, String button) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await CustomConfirmDialog.show(
                  context,
                  icon: const Icon(Icons.phone),
                  dialogHeader: 'Phone Number',
                  dialogBody: '01119884000',
                );
              },
              child: const Text('open dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('01119884000'), findsOneWidget);

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.text('Phone Number'), findsNothing);
      return result;
    }

    testWidgets('returns true when confirmed', (tester) async {
      expect(await openAndTap(tester, 'Open'), isTrue);
    });

    testWidgets('returns false when cancelled', (tester) async {
      expect(await openAndTap(tester, 'Cancel'), isFalse);
    });

    testWidgets('returns false when dismissed', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await CustomConfirmDialog.show(
                  context,
                  icon: const Icon(Icons.delete),
                  dialogHeader: 'Delete Advertisement',
                  dialogBody: 'Are you sure?',
                  confirmText: 'Delete',
                );
              },
              child: const Text('open dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);

      await tester.tapAt(const Offset(5, 5)); // outside the dialog
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });
}
