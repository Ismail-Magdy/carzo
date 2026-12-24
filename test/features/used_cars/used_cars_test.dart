import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/widgets/custom_car_list_card.dart';
import 'package:carzo/core/widgets/custom_favorite_button.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/core/widgets/no_cars_available.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/used_cars/data/models/used_car_model.dart';
import 'package:carzo/features/used_cars/data/repos/used_cars_repo.dart';
import 'package:carzo/features/used_cars/manager/used_cars_cubit.dart';
import 'package:carzo/features/used_cars/manager/used_cars_state.dart';
import 'package:carzo/features/used_cars/presentation/screens/used_cars_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _leonJson = {
  'carId': 21,
  'status': 'Available',
  'carName': 'Cupra Leon',
  'price': 2050000,
  'condition': 'Used',
  'dealershipName': 'Four Brothers',
  'url': [
    {'url': 'https://example.com/leon.png'},
  ],
};

class _FakeUsedCarsRepo extends UsedCarsRepo {
  _FakeUsedCarsRepo(this.result) : super(ApiServices(Dio()));

  final ApiResult<List<UsedCarModel>> result;
  int calls = 0;

  @override
  Future<ApiResult<List<UsedCarModel>>> getUsedCars() async {
    calls++;
    return result;
  }
}

ApiResult<List<UsedCarModel>> _cars(List<Map<String, dynamic>> json) =>
    ApiResult.success(json.map(UsedCarModel.fromJson).toList());

void main() {
  test('UsedCarModel parses the car list shape', () {
    final car = UsedCarModel.fromJson(_leonJson);

    expect(car.carName, 'Cupra Leon');
    expect(car.condition, 'Used');
    expect(car.firstImage, 'https://example.com/leon.png');
    expect(car.rating, isNull);
  });

  group('UsedCarsCubit', () {
    test('loads the used cars', () async {
      final repo = _FakeUsedCarsRepo(_cars([_leonJson]));
      final cubit = UsedCarsCubit(repo);

      await cubit.emitUsedCars();

      expect(repo.calls, 1);
      cubit.state.maybeWhen(
        success: (cars) => expect(cars.single.carName, 'Cupra Leon'),
        orElse: () => fail('expected success, got ${cubit.state}'),
      );
    });

    test('emits failure with the API message', () async {
      final cubit = UsedCarsCubit(
        _FakeUsedCarsRepo(
          ApiResult.failure(ApiErrorModel(message: 'serverError')),
        ),
      );

      await cubit.emitUsedCars();

      cubit.state.maybeWhen(
        failure: (error) => expect(error.message, 'serverError'),
        orElse: () => fail('expected failure, got ${cubit.state}'),
      );
    });
  });

  group('UsedCarsScreen', () {
    Future<FavoriteCubit> pumpScreen(
      WidgetTester tester,
      ApiResult<List<UsedCarModel>> result,
    ) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final cubit = UsedCarsCubit(_FakeUsedCarsRepo(result));
      addTearDown(cubit.close);
      await cubit.emitUsedCars();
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
              child: const UsedCarsScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
      return favorites;
    }

    testWidgets('lists used cars with the star row', (tester) async {
      await pumpScreen(tester, _cars([_leonJson]));

      expect(find.text('Used Cars'), findsOneWidget);
      expect(find.byType(CustomCarListCard), findsOneWidget);
      expect(find.text('Cupra Leon'), findsOneWidget);
      expect(find.text('N/A'), findsOneWidget);
      expect(find.text('Four Brothers'), findsOneWidget);
      expect(find.text('2050000'), findsOneWidget);
    });

    testWidgets('a favorite saved here keeps the real condition', (
      tester,
    ) async {
      // Favorites are persisted through SharedPrefHelper (getIt).
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      getIt.registerSingleton<SharedPreferences>(prefs);
      addTearDown(getIt.reset);

      final favorites = await pumpScreen(tester, _cars([_leonJson]));
      await tester.tap(find.byType(CustomFavoriteButton));
      await tester.pump();

      // The card shows the rating ("N/A"), but saves the condition.
      expect(favorites.state.single.carId, 21);
      expect(favorites.state.single.condition, 'Used');
    });

    testWidgets('shows No Cars Available when the list is empty', (
      tester,
    ) async {
      await pumpScreen(tester, const ApiResult.success([]));

      expect(find.byType(NoCarsAvailable), findsOneWidget);
    });

    testWidgets('shows the error screen when loading fails', (tester) async {
      await pumpScreen(
        tester,
        ApiResult.failure(ApiErrorModel(message: 'noInternetError')),
      );

      expect(find.byType(ErrorScreen), findsOneWidget);
      expect(find.text('noInternetError'), findsOneWidget);
    });
  });
}
