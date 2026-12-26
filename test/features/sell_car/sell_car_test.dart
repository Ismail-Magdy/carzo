import 'dart:async';
import 'dart:io';

import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/helpers/constants.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/widgets/custom_alert_dialog.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:carzo/features/recommend_for_you/data/repos/all_cars_repo.dart';
import 'package:carzo/features/recommend_for_you/manager/all_cars_cubit.dart';
import 'package:carzo/features/sell_car/data/models/sell_personal_car_request.dart';
import 'package:carzo/features/sell_car/data/repos/sell_car_repo.dart';
import 'package:carzo/features/sell_car/helpers/sell_car_validators.dart';
import 'package:carzo/features/sell_car/manager/sell_car_cubit.dart';
import 'package:carzo/features/sell_car/manager/sell_car_state.dart';
import 'package:carzo/features/sell_car/presentation/screens/sell_car_screen.dart';
import 'package:carzo/features/sell_car/presentation/screens/sell_personal_car_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

SellPersonalCarRequest _request({List<String> imagePaths = const []}) =>
    SellPersonalCarRequest(
      brand: 'Geely',
      model: 'FJ Cruiser',
      year: 2024,
      kilometers: 26000,
      transmissionType: 'Automatic',
      fuel: 'Petrol',
      color: 'Red',
      description: 'Excellent condition.',
      price: 750000,
      city: 'Cairo',
      location: 'https://maps.app.goo.gl/BhbYgz3fLxxT1Bbf7',
      phoneNumber: '01286200613',
      sellerEmail: 'seller@example.com',
      imagePaths: imagePaths,
    );

class _FakeSellRepo extends SellCarRepo {
  _FakeSellRepo({this.result = const ApiResult.success(true)})
    : super(ApiServices(Dio()));

  final ApiResult<bool> result;
  final List<SellPersonalCarRequest> requests = [];
  Completer<void>? gate;

  @override
  Future<ApiResult<bool>> sellPersonalCar(
    SellPersonalCarRequest request,
  ) async {
    requests.add(request);
    await gate?.future;
    return result;
  }
}

class _FakeAllCarsRepo extends AllCarsRepo {
  _FakeAllCarsRepo(this.cars) : super(ApiServices(Dio()));
  final List<AllCarsModel> cars;

  @override
  Future<ApiResult<List<AllCarsModel>>> getAllCars() async =>
      ApiResult.success(cars);
}

/// The recommended row's image placeholders animate forever, so the hub
/// never settles: pump long enough for a dialog to open or close.
Future<void> _settleDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Widget _app(Widget home) => ScreenUtilInit(
  designSize: const Size(366, 815),
  builder: (_, _) => MaterialApp(home: home),
);

void main() {
  group('SellPersonalCarRequest', () {
    test('sends every form field by its API name', () {
      expect(_request().fieldNames, {
        'brand': 'Geely',
        'model': 'FJ Cruiser',
        'ManufacturingYear': '2024',
        'Mileage': '26000',
        'Transmission': 'Automatic',
        'FuelType': 'Petrol',
        'Color': 'Red',
        'Description': 'Excellent condition.',
        'Price': '750000',
        'Location': 'Cairo - https://maps.app.goo.gl/BhbYgz3fLxxT1Bbf7',
        'ContactInfo': '01286200613',
        'SellerEmail': 'seller@example.com',
        'TypeOfPlan': 'Weekly',
        'PriceOfPlan': 'Weekly',
      });
    });

    test('attaches each photo to the multipart body', () async {
      final dir = await Directory.systemTemp.createTemp('sell_car_test');
      addTearDown(() => dir.delete(recursive: true));
      final paths = <String>[];
      for (final name in ['front.jpg', 'back.jpg']) {
        final file = File('${dir.path}/$name')..writeAsBytesSync([1, 2, 3]);
        paths.add(file.path);
      }

      final form = await _request(imagePaths: paths).toFormData();

      expect(
        form.files.map((f) => f.key),
        everyElement(SellPersonalCarRequest.imagesField),
      );
      expect(form.files.map((f) => f.value.filename), [
        'front.jpg',
        'back.jpg',
      ]);
      expect(
        form.fields.any((f) => f.key == 'brand' && f.value == 'Geely'),
        isTrue,
      );
    });
  });

  group('SellCarValidators', () {
    test('year must be between 1950 and next year', () {
      final now = DateTime(2026, 6, 1);
      expect(SellCarValidators.year('2024', now: now), isNull);
      expect(SellCarValidators.year('2027', now: now), isNull);
      expect(SellCarValidators.year('2028', now: now), isNotNull);
      expect(SellCarValidators.year('1949', now: now), isNotNull);
      expect(SellCarValidators.year('', now: now), isNotNull);
    });

    test('kilometers, price, phone and required fields', () {
      expect(SellCarValidators.kilometers('0'), isNull);
      expect(SellCarValidators.kilometers(''), isNotNull);
      expect(SellCarValidators.price('750000'), isNull);
      expect(SellCarValidators.price('0'), isNotNull);
      expect(SellCarValidators.phone('01286200613'), isNull);
      expect(SellCarValidators.phone('012862006131'), isNotNull);
      expect(SellCarValidators.required('Needed')('  '), 'Needed');
      expect(SellCarValidators.required('Needed')('Red'), isNull);
    });
  });

  group('SellCarCubit', () {
    test('emits success after the upload', () async {
      final repo = _FakeSellRepo();
      final cubit = SellCarCubit(repo);

      await cubit.sellPersonalCar(_request());

      expect(cubit.state, const SellCarState<bool>.success(true));
      expect(repo.requests, hasLength(1));
    });

    test('emits failure with the API message', () async {
      final cubit = SellCarCubit(
        _FakeSellRepo(
          result: ApiResult.failure(
            ApiErrorModel(message: 'badRequestError', statusCode: 400),
          ),
        ),
      );

      await cubit.sellPersonalCar(_request());

      expect(
        cubit.state.maybeWhen(failure: (e) => e.message, orElse: () => null),
        'badRequestError',
      );
    });

    test('a second tap during the upload is ignored', () async {
      final repo = _FakeSellRepo()..gate = Completer<void>();
      final cubit = SellCarCubit(repo);

      final first = cubit.sellPersonalCar(_request());
      await cubit.sellPersonalCar(_request());
      repo.gate!.complete();
      await first;

      expect(repo.requests, hasLength(1));
    });
  });

  group('SellCarScreen', () {
    Future<void> pumpHub(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final cars = AllCarsCubit(
        _FakeAllCarsRepo([
          AllCarsModel(
            carId: 1,
            carName: 'Cupra Terramar',
            condition: 'New',
            dealershipName: 'Four Brothers',
            price: 2449000,
          ),
        ]),
      )..emitAllCars();
      addTearDown(cars.close);
      final favorites = FavoriteCubit();
      addTearDown(favorites.close);

      await tester.pumpWidget(
        _app(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cars),
              BlocProvider.value(value: favorites),
            ],
            child: const SellCarScreen(),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows the three options and the recommended cars', (
      tester,
    ) async {
      await pumpHub(tester);

      expect(find.text('Sell Car'), findsOneWidget);
      expect(find.text('Personal Car'), findsOneWidget);
      expect(find.text('New Car'), findsOneWidget);
      expect(find.text('Used Car'), findsOneWidget);
      expect(find.text('Recommended For You'), findsOneWidget);
      expect(find.text('Cupra Terramar'), findsOneWidget);
    });

    testWidgets('New Car and Used Car show the dealers-only note', (
      tester,
    ) async {
      await pumpHub(tester);

      await tester.tap(find.text('New Car'));
      await _settleDialog(tester);
      expect(find.text('Important Note.'), findsOneWidget);
      expect(find.textContaining('Selling a new car'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await _settleDialog(tester);
      expect(find.text('Important Note.'), findsNothing);

      await tester.tap(find.text('Used Car'));
      await _settleDialog(tester);
      expect(find.textContaining('Selling a used car'), findsOneWidget);
    });
  });

  group('SellPersonalCarScreen', () {
    late _FakeSellRepo repo;
    late int picked;

    // The form sends the logged-in user's e-mail.
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        SharedPrefKeys.userEmail: 'seller@example.com',
      });
      getIt.registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance(),
      );
    });
    tearDown(() => getIt.unregister<SharedPreferences>());

    /// Pushes the form from a hub page, so popping back can be checked.
    Future<void> pumpForm(
      WidgetTester tester, {
      ApiResult<bool> result = const ApiResult.success(true),
    }) async {
      // Tall surface: every field is built without scrolling.
      tester.view.physicalSize = const Size(1098, 9000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      repo = _FakeSellRepo(result: result);
      picked = 0;

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  child: const Text('hub'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider(
                        create: (_) => SellCarCubit(repo),
                        child: SellPersonalCarScreen(
                          pickImage: (source) async =>
                              XFile('/fake/car_${picked++}.jpg'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('hub'));
      await tester.pumpAndSettle();
    }

    Future<void> addImage(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('add_car_image')));
      await tester.pumpAndSettle();
      expect(find.text('Choose an image source'), findsOneWidget);
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();
    }

    Future<void> fill(WidgetTester tester, String hint, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, hint), text);

    Future<void> fillValidForm(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(TextFormField, 'Select brand'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Geely'));
      await tester.pumpAndSettle();
      await fill(tester, 'Car model', 'FJ Cruiser');
      await fill(tester, 'Year of car manufacture', '2024');
      await fill(tester, 'Number of kilometers car driven', '26000');
      await fill(tester, 'Car transmission type', 'Automatic');
      await fill(tester, 'Car fuel', 'Petrol');
      await fill(tester, 'Car color', 'Red');
      await fill(tester, 'Description', 'Excellent condition.');
      await fill(tester, 'Car price', '750000');
      await fill(tester, 'Car city', 'Cairo');
      await fill(tester, 'Car location', 'https://maps.app.goo.gl/x');
      await fill(tester, "Owner's mobile phone number", '01286200613');
    }

    testWidgets('Sell Now without photos shows the failure dialog', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(find.text('Enter Car Details'), findsOneWidget);
      await tester.tap(find.text('Sell Now'));
      await tester.pumpAndSettle();

      expect(find.text('Sell Car Failed'), findsOneWidget);
      expect(find.text('Please add at least one image'), findsOneWidget);
      expect(repo.requests, isEmpty);
    });

    testWidgets('photos can be added up to five and removed', (tester) async {
      await pumpForm(tester);

      for (var i = 0; i < 5; i++) {
        await addImage(tester);
      }
      expect(find.byTooltip('Remove image'), findsNWidgets(5));
      expect(find.byKey(const Key('add_car_image')), findsNothing);

      await tester.tap(find.byTooltip('Remove image').first);
      await tester.pump();
      expect(find.byTooltip('Remove image'), findsNWidgets(4));
      expect(find.byKey(const Key('add_car_image')), findsOneWidget);
    });

    testWidgets('invalid fields show their errors and nothing is sent', (
      tester,
    ) async {
      await pumpForm(tester);
      await addImage(tester);
      await fill(tester, "Owner's mobile phone number", '0128620061');

      await tester.tap(find.text('Sell Now'));
      await tester.pump();

      expect(find.text('Please enter a valid phone number.'), findsOneWidget);
      expect(find.text('Please select the brand.'), findsOneWidget);
      expect(repo.requests, isEmpty);
    });

    testWidgets('a valid form is sent, then success returns to the hub', (
      tester,
    ) async {
      await pumpForm(tester);
      await addImage(tester);
      await addImage(tester);
      await fillValidForm(tester);

      await tester.tap(find.text('Sell Now'));
      await tester.pumpAndSettle();

      final sent = repo.requests.single;
      expect(sent.brand, 'Geely');
      expect(sent.year, 2024);
      expect(sent.price, 750000);
      expect(sent.phoneNumber, '01286200613');
      expect(sent.sellerEmail, 'seller@example.com');
      expect(sent.imagePaths, ['/fake/car_0.jpg', '/fake/car_1.jpg']);

      expect(find.text('Sell Car Success'), findsOneWidget);
      expect(find.text('Enter Car Details'), findsNothing);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('hub'), findsOneWidget);
    });

    testWidgets('a failed upload keeps the form and shows the error', (
      tester,
    ) async {
      await pumpForm(
        tester,
        result: ApiResult.failure(
          ApiErrorModel(message: 'noInternetError', statusCode: -6),
        ),
      );
      await addImage(tester);
      await fillValidForm(tester);

      await tester.tap(find.text('Sell Now'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomAlertDialog), findsOneWidget);
      expect(find.text('noInternetError'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Enter Car Details'), findsOneWidget);
    });
  });
}
