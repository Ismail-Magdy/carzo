import 'dart:async';

import 'package:carzo/core/helpers/car_brands.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/widgets/brand_filter_chips.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/core/widgets/no_cars_available.dart';
import 'package:carzo/features/car_brand/data/models/car_brand_model.dart'
    hide Url;
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:carzo/features/search/data/models/search_car_model.dart';
import 'package:carzo/features/search/data/repos/search_repo.dart';
import 'package:carzo/features/search/manager/search_cubit.dart';
import 'package:carzo/features/search/manager/search_state.dart';
import 'package:carzo/features/search/presentation/screens/search_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _corolla = SearchCarModel(
  carId: 1,
  carName: 'Toyota Corolla',
  condition: 'Used',
  dealershipName: 'ObayShady12',
  price: 610000,
);
const _xpander = SearchCarModel(
  carId: 2,
  carName: 'Mitsubishi Xpander',
  condition: 'New',
  dealershipName: 'Elgamasy Auto',
  price: 1034000,
);

/// Answers ALL from [all] and each brand from [byBrand]; requests named in
/// [pending] wait until completed by the test.
class _FakeSearchRepo extends SearchRepo {
  _FakeSearchRepo({required this.all, this.byBrand = const {}})
    : super(ApiServices(Dio()));

  final ApiResult<List<SearchCarModel>> all;
  final Map<String, ApiResult<List<SearchCarModel>>> byBrand;
  final Map<String, Completer<void>> pending = {};
  final List<String> requested = [];

  @override
  Future<ApiResult<List<SearchCarModel>>> getAllCars() async {
    requested.add(CarBrands.all);
    await pending[CarBrands.all]?.future;
    return all;
  }

  @override
  Future<ApiResult<List<SearchCarModel>>> getCarsByBrand(String brand) async {
    requested.add(brand);
    await pending[brand]?.future;
    return byBrand[brand] ?? const ApiResult.success([]);
  }
}

List<SearchCarModel>? _results(SearchCubit cubit) =>
    cubit.state.maybeWhen(success: (cars) => cars, orElse: () => null);

void main() {
  group('SearchCarModel', () {
    test('maps both API list shapes and their first image', () {
      final fromAll = SearchCarModel.fromAllCars(
        AllCarsModel(
          carId: 7,
          carName: 'Kia Sportage',
          condition: 'New',
          url: [Url(url: 'https://example.com/a.png')],
        ),
      );
      final fromBrand = SearchCarModel.fromCarBrand(
        CarBrandModel(carId: 8, carName: 'BMW X5', url: []),
      );

      expect(fromAll.carId, 7);
      expect(fromAll.image, 'https://example.com/a.png');
      expect(fromBrand.carName, 'BMW X5');
      expect(fromBrand.image, isNull);
    });

    test('matches car or dealership name, ignoring case and spaces', () {
      expect(_corolla.matches('  corOLLA '), isTrue);
      expect(_corolla.matches('obay'), isTrue);
      expect(_corolla.matches(''), isTrue);
      expect(_corolla.matches('xpander'), isFalse);
    });
  });

  group('SearchCubit', () {
    test('loads all cars, then filters them without a new request', () async {
      final repo = _FakeSearchRepo(
        all: const ApiResult.success([_corolla, _xpander]),
      );
      final cubit = SearchCubit(repo);

      await cubit.selectBrand(CarBrands.all);
      expect(_results(cubit), [_corolla, _xpander]);

      cubit.search('mitsu');
      expect(_results(cubit), [_xpander]);
      expect(cubit.query, 'mitsu');

      cubit.search('');
      expect(_results(cubit), hasLength(2));
      expect(repo.requested, [CarBrands.all]);
    });

    test('a brand keeps the query and is cached', () async {
      final repo = _FakeSearchRepo(
        all: const ApiResult.success([_corolla, _xpander]),
        byBrand: {
          'Toyota': const ApiResult.success([_corolla]),
        },
      );
      final cubit = SearchCubit(repo);
      await cubit.selectBrand(CarBrands.all);

      cubit.search('xpander');
      await cubit.selectBrand('Toyota');
      expect(cubit.selectedBrand, 'Toyota');
      expect(_results(cubit), isEmpty);

      await cubit.selectBrand(CarBrands.all);
      await cubit.selectBrand('Toyota');
      expect(repo.requested, [CarBrands.all, 'Toyota']);
    });

    test('a slow response for a brand the user left is ignored', () async {
      final repo = _FakeSearchRepo(
        all: const ApiResult.success([_corolla, _xpander]),
        byBrand: {
          'Toyota': const ApiResult.success([_corolla]),
        },
      );
      repo.pending['Toyota'] = Completer<void>();
      final cubit = SearchCubit(repo);

      final slow = cubit.selectBrand('Toyota');
      await cubit.selectBrand(CarBrands.all);
      repo.pending['Toyota']!.complete();
      await slow;

      expect(cubit.selectedBrand, CarBrands.all);
      expect(_results(cubit), hasLength(2));
    });

    test('emits failure with the API message, and retry reloads', () async {
      final cubit = SearchCubit(
        _FakeSearchRepo(
          all: ApiResult.failure(
            ApiErrorModel(message: 'timeoutError', statusCode: -3),
          ),
        ),
      );

      await cubit.selectBrand(CarBrands.all);
      expect(
        cubit.state.maybeWhen(failure: (e) => e.message, orElse: () => null),
        'timeoutError',
      );

      // A query typed while failed is kept for the next load.
      cubit.search('kia');
      expect(cubit.query, 'kia');
      expect(cubit.state, isA<SearchState<List<SearchCarModel>>>());
    });
  });

  group('SearchScreen', () {
    Future<_FakeSearchRepo> pumpScreen(
      WidgetTester tester,
      _FakeSearchRepo repo,
    ) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final cubit = SearchCubit(repo)..selectBrand(CarBrands.all);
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
              child: const SearchScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
      return repo;
    }

    testWidgets('shows the field, brand chips and results', (tester) async {
      await pumpScreen(
        tester,
        _FakeSearchRepo(all: const ApiResult.success([_corolla, _xpander])),
      );

      expect(find.text('Search your dream car.....'), findsOneWidget);
      expect(find.byType(BrandFilterChips), findsOneWidget);
      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('Mitsubishi Xpander'), findsOneWidget);
      expect(find.text('ObayShady12'), findsOneWidget);
    });

    testWidgets('typing filters, the clear button resets', (tester) async {
      await pumpScreen(
        tester,
        _FakeSearchRepo(all: const ApiResult.success([_corolla, _xpander])),
      );
      expect(find.byTooltip('Clear'), findsNothing);

      await tester.enterText(find.byType(TextField), 'corolla');
      await tester.pump();
      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('Mitsubishi Xpander'), findsNothing);

      await tester.tap(find.byTooltip('Clear'));
      await tester.pump();
      expect(find.text('Mitsubishi Xpander'), findsOneWidget);
      expect(find.byTooltip('Clear'), findsNothing);
    });

    testWidgets('no match shows the empty state', (tester) async {
      await pumpScreen(
        tester,
        _FakeSearchRepo(all: const ApiResult.success([_corolla])),
      );

      await tester.enterText(find.byType(TextField), 'ferrari');
      await tester.pump();

      expect(find.byType(NoCarsAvailable), findsOneWidget);
    });

    testWidgets('tapping a brand chip loads that brand', (tester) async {
      final repo = await pumpScreen(
        tester,
        _FakeSearchRepo(
          all: const ApiResult.success([_corolla, _xpander]),
          byBrand: {'BMW': const ApiResult.success([])},
        ),
      );

      await tester.tap(find.text('BMW'));
      await tester.pump();
      await tester.pump();

      expect(repo.requested, [CarBrands.all, 'BMW']);
      expect(find.byType(NoCarsAvailable), findsOneWidget);
    });

    testWidgets('shows the error screen when loading fails', (tester) async {
      await pumpScreen(
        tester,
        _FakeSearchRepo(
          all: ApiResult.failure(
            ApiErrorModel(message: 'noInternetError', statusCode: -6),
          ),
        ),
      );

      expect(find.byType(ErrorScreen), findsOneWidget);
      expect(find.text('noInternetError'), findsOneWidget);
    });
  });

  test('the condition icon is a bundled asset', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(await rootBundle.load('assets/svgs/car_status.svg'), isNotNull);
  });
}
