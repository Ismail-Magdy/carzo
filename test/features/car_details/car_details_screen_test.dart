import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/manager/car_details_cubit.dart';
import 'package:carzo/features/car_details/presentation/screens/car_details_screen.dart';
import 'package:carzo/features/car_details/presentation/widgets/car_features_grid.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'car_details_test_data.dart';

Future<void> _pumpScreen(
  WidgetTester tester,
  ApiResult<CarDetailsModel> result,
) async {
  tester.view.physicalSize = const Size(1098, 2445);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final cubit = CarDetailsCubit(FakeCarDetailsRepo(result));
  addTearDown(cubit.close);
  await cubit.emitCarDetails('12');

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(366, 815),
      builder: (_, _) => MaterialApp(
        home: BlocProvider.value(value: cubit, child: const CarDetailsScreen()),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the new-car details from the design', (tester) async {
    await _pumpScreen(tester, successResult(newCarJson));

    expect(find.text('Car Details'), findsOneWidget);
    expect(find.text('Tesla Model S'), findsOneWidget);
    expect(find.text('No description'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Four Brothers'), findsOneWidget);
    expect(find.text('Car Features'), findsOneWidget);
    expect(find.text('3211000'), findsOneWidget);
    expect(find.text('Electric'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Buy Now'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Total Width'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);
  });

  testWidgets('shows initials and Driven Kilometers for a used car', (
    tester,
  ) async {
    await _pumpScreen(tester, successResult(usedCarJson));

    expect(find.text('AH'), findsOneWidget);
    expect(find.text('ahmed_hany'), findsOneWidget);
    expect(find.text('Used'), findsOneWidget);
    expect(find.text('Driven Kilometers'), findsOneWidget);
    expect(find.text('Liters/100 KM'), findsNothing);
  });

  testWidgets('Buy Now opens Seller Information, then a confirm dialog', (
    tester,
  ) async {
    await _pumpScreen(tester, successResult(newCarJson));

    await tester.scrollUntilVisible(
      find.text('Buy Now'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Buy Now'));
    await tester.pumpAndSettle();

    expect(find.text('Seller Information'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);

    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();

    expect(find.byType(CustomConfirmDialog), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
    expect(
      find.text('https://maps.app.goo.gl/6SJQndPZsFakWKtE9'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomConfirmDialog), findsNothing);
  });

  testWidgets('hides contact options the seller did not provide', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      successResult({...newCarJson, 'dealershipLocation': null}),
    );

    await tester.scrollUntilVisible(
      find.text('Buy Now'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Buy Now'));
    await tester.pumpAndSettle();

    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Location'), findsNothing);
  });

  testWidgets('shows the error screen when loading fails', (tester) async {
    await _pumpScreen(tester, failureResult('notFoundError'));

    expect(find.byType(ErrorScreen), findsOneWidget);
    expect(find.text('notFoundError'), findsOneWidget);
  });

  test('every feature and contact icon is a bundled asset', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final assets = {
      ...carFeaturesFor(
        CarDetailsModel.fromJson(newCarJson),
      ).map((f) => f.iconAsset),
      ...carFeaturesFor(
        CarDetailsModel.fromJson(usedCarJson),
      ).map((f) => f.iconAsset),
      'assets/svgs/call.svg',
      'assets/svgs/Whatsapp.svg',
      'assets/svgs/location.svg',
      'assets/svgs/face_book.svg',
      'assets/svgs/message-text.svg',
    };

    for (final asset in assets) {
      expect(
        await rootBundle.load(asset),
        isNotNull,
        reason: '$asset must be bundled',
      );
    }
  });
}
