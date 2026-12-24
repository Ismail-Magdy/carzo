import 'package:carzo/core/widgets/error_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ErrorScreen shows the error and a bundled image', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(366, 815),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(body: ErrorScreen(errorText: 'Error 500')),
        ),
      ),
    );

    expect(find.text('An Error Occurred.'), findsOneWidget);
    expect(find.text('Error 500'), findsOneWidget);

    final image = tester.widget<Image>(find.byType(Image));
    final assetName = (image.image as AssetImage).assetName;
    final bytes = await tester.runAsync(() => rootBundle.load(assetName));

    expect(bytes, isNotNull, reason: '$assetName must be a bundled asset');
  });
}
