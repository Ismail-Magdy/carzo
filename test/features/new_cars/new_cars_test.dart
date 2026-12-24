import 'dart:async';

import 'package:carzo/core/helpers/car_brands.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/widgets/brand_filter_chips.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/core/widgets/no_cars_available.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/new_cars/data/models/new_car_model.dart';
import 'package:carzo/features/new_cars/data/repos/new_cars_repo.dart';
import 'package:carzo/features/new_cars/manager/new_cars_cubit.dart';
import 'package:carzo/features/new_cars/manager/new_cars_state.dart';
import 'package:carzo/features/new_cars/presentation/screens/new_cars_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _cupraJson = {
  'carId': 1,
  'status': 'Available',
  'carName': 'Cupra Terramar',
  'price': 2449000,
  'condition': 'New',
  'dealershipName': 'Four Brothers',
  'url': [
    {'url': 'https://example.com/terramar.png'},
  ],
};

/// Answers each brand from [byBrand]; brands in [pending] wait until
/// completed by the test.
class _FakeNewCarsRepo extends NewCarsRepo {
  _FakeNewCarsRepo(this.byBrand) : super(ApiServices(Dio()));

  final Map<String, ApiResult<List<NewCarModel>>> byBrand;
  final Map<String, Completer<void>> pending = {};
  final List<String> requested = [];

  @override
  Future<ApiResult<List<NewCarModel>>> getNewCars(String brandName) async {
    requested.add(brandName);
    await pending[brandName]?.future;
    return byBrand[brandName] ?? const ApiResult.success([]);
  }
}

ApiResult<List<NewCarModel>> _cars(List<Map<String, dynamic>> json) =>
    ApiResult.success(json.map(NewCarModel.fromJson).toList());

void main() {
  group('NewCarModel.fromJson', () {
    test('parses the car list shape and the first image', () {
      final car = NewCarModel.fromJson(_cupraJson);

      expect(car.carName, 'Cupra Terramar');
      expect(car.price, 2449000);
      expect(car.firstImage, 'https://example.com/terramar.png');
      expect(car.rating, isNull);
    });

    test('reads a rating from likely keys', () {
      expect(NewCarModel.fromJson({'rating': 4.5}).rating, '4.5');
      expect(NewCarModel.fromJson({'averageRating': 3}).rating, '3');
    });

    test('handles missing images', () {
      expect(NewCarModel.fromJson({'url': null}).firstImage, isNull);
      expect(NewCarModel.fromJson({'url': []}).firstImage, isNull);
    });
  });

  group('NewCarsCubit', () {
    test('ALL requests every brand with an empty name', () async {
      final repo = _FakeNewCarsRepo({
        '': _cars([_cupraJson]),
      });
      final cubit = NewCarsCubit(repo);

      await cubit.emitNewCars();

      expect(repo.requested, ['']);
      expect(cubit.selectedBrand, CarBrands.all);
      cubit.state.maybeWhen(
        success: (cars) => expect(cars.single.carName, 'Cupra Terramar'),
        orElse: () => fail('expected success, got ${cubit.state}'),
      );
    });

    test('a brand chip requests that brand', () async {
      final repo = _FakeNewCarsRepo({});
      final cubit = NewCarsCubit(repo);

      await cubit.emitNewCars('BMW');

      expect(repo.requested, ['BMW']);
      expect(cubit.selectedBrand, 'BMW');
    });

    test('a slow response for a chip the user left is ignored', () async {
      final repo = _FakeNewCarsRepo({
        'BMW': _cars([_cupraJson]),
        'Kia': const ApiResult.success([]),
      });
      repo.pending['BMW'] = Completer<void>();
      final cubit = NewCarsCubit(repo);

      final slow = cubit.emitNewCars('BMW');
      await cubit.emitNewCars('Kia');
      repo.pending['BMW']!.complete();
      await slow;

      expect(cubit.selectedBrand, 'Kia');
      cubit.state.maybeWhen(
        success: (cars) => expect(cars, isEmpty),
        orElse: () => fail('expected Kia results, got ${cubit.state}'),
      );
    });

    test('emits failure with the API message', () async {
      final cubit = NewCarsCubit(
        _FakeNewCarsRepo({
          '': ApiResult.failure(
            ApiErrorModel(message: 'timeoutError', statusCode: -3),
          ),
        }),
      );

      await cubit.emitNewCars();

      expect(
        cubit.state,
        isA<NewCarsState<List<NewCarModel>>>().having(
          (s) => s.maybeWhen(failure: (e) => e.message, orElse: () => null),
          'message',
          'timeoutError',
        ),
      );
    });
  });

  group('NewCarsScreen', () {
    Future<_FakeNewCarsRepo> pumpScreen(
      WidgetTester tester,
      Map<String, ApiResult<List<NewCarModel>>> byBrand,
    ) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final repo = _FakeNewCarsRepo(byBrand);
      final cubit = NewCarsCubit(repo)..emitNewCars();
      addTearDown(cubit.close);
      final favorites = FavoriteCubit();
      addTearDown(favorites.close);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(366, 815),
          builder: (_, _) => MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: cubit),
                BlocProvider.value(value: favorites),
              ],
              child: const NewCarsScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
      return repo;
    }

    testWidgets('shows the brand chips and the cars with N/A ratings', (
      tester,
    ) async {
      await pumpScreen(tester, {
        '': _cars([_cupraJson]),
      });

      expect(find.text('New Cars'), findsOneWidget);
      expect(find.byType(BrandFilterChips), findsOneWidget);
      expect(find.text('ALL'), findsOneWidget);
      expect(find.text('BMW'), findsOneWidget);
      expect(find.text('Mercedes'), findsOneWidget);
      expect(find.text('Cupra Terramar'), findsOneWidget);
      expect(find.text('N/A'), findsOneWidget);
      expect(find.text('Four Brothers'), findsOneWidget);
    });

    testWidgets('tapping a brand chip loads that brand', (tester) async {
      final repo = await pumpScreen(tester, {
        '': _cars([_cupraJson]),
        'BMW': const ApiResult.success([]),
      });

      await tester.tap(find.text('BMW'));
      await tester.pump();
      await tester.pump();

      expect(repo.requested, ['', 'BMW']);
      expect(find.byType(NoCarsAvailable), findsOneWidget);
    });

    testWidgets('shows the error screen when loading fails', (tester) async {
      await pumpScreen(tester, {
        '': ApiResult.failure(
          ApiErrorModel(message: 'noInternetError', statusCode: -6),
        ),
      });

      expect(find.byType(ErrorScreen), findsOneWidget);
      expect(find.text('noInternetError'), findsOneWidget);
    });
  });

  test('every brand chip logo is a bundled asset', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final brand in [CarBrands.all, ...CarBrands.names]) {
      final asset = CarBrands.logoAsset(brand);
      expect(await rootBundle.load(asset), isNotNull, reason: asset);
    }
    expect(await rootBundle.load('assets/svgs/star.svg'), isNotNull);
  });
}
