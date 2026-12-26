import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/helpers/constants.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/data/repos/car_details_repo.dart';
import 'package:carzo/features/car_details/manager/car_details_cubit.dart';
import 'package:carzo/features/selled_cars_history/data/models/advertisement_model.dart';
import 'package:carzo/features/selled_cars_history/data/repos/advertisements_repo.dart';
import 'package:carzo/features/selled_cars_history/manager/my_advertisements_cubit.dart';
import 'package:carzo/features/selled_cars_history/manager/my_advertisements_state.dart'; // maybeWhen
import 'package:carzo/features/selled_cars_history/presentation/screens/selled_cars_history_screen.dart';
import 'package:carzo/features/user/presentation/screens/user_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _geely = AdvertisementModel(
  id: '7',
  carName: 'Geely FJ Cruiser',
  price: '750000',
);
const _kia = AdvertisementModel(
  id: '8',
  carName: 'Kia Sportage',
  price: '900000',
);

class _FakeAdsRepo extends AdvertisementsRepo {
  _FakeAdsRepo({
    this.ads = const ApiResult.success([_geely, _kia]),
    this.deleteResult = const ApiResult.success(true),
  }) : super(ApiServices(Dio()));

  final ApiResult<List<AdvertisementModel>> ads;
  final ApiResult<bool> deleteResult;
  final List<String> deleted = [];

  @override
  Future<ApiResult<List<AdvertisementModel>>> getMyAdvertisements() async =>
      ads;

  @override
  Future<ApiResult<bool>> deleteAdvertisement(String id) async {
    deleted.add(id);
    return deleteResult;
  }
}

class _RecordingCarDetailsRepo extends CarDetailsRepo {
  _RecordingCarDetailsRepo() : super(ApiServices(Dio()));
  final List<(String, String, bool)> calls = [];

  @override
  Future<ApiResult<CarDetailsModel>> getCarDetails(
    String carId, {
    String status = "New",
    bool isAdvertisement = false,
  }) async {
    calls.add((carId, status, isAdvertisement));
    return const ApiResult.success(CarDetailsModel());
  }
}

List<AdvertisementModel>? _ads(MyAdvertisementsCubit cubit) =>
    cubit.state.maybeWhen(success: (ads) => ads, orElse: () => null);

void main() {
  group('AdvertisementModel.fromJson', () {
    test('reads the advertisement keys and the first photo', () {
      // As `GET Advertisement/my-advertisements` returns an item.
      final ad = AdvertisementModel.fromJson({
        'id': 7,
        'carId': 1956727334,
        'image': {'url': 'https://example.com/a.jpg'},
        'brand': 'Geely',
        'model': 'FJ Cruiser',
        'price': 750000.0,
        'contactInfo': '01236512541',
      });

      expect(ad.id, '7');
      expect(ad.carId, '1956727334');
      expect(ad.hasCar, isTrue);
      expect(ad.title, 'Geely FJ Cruiser');
      expect(ad.price, '750000');
      expect(ad.image, 'https://example.com/a.jpg');
    });

    test('old ads have no car (carId 0)', () {
      expect(
        AdvertisementModel.fromJson({'id': 2, 'carId': 0}).hasCar,
        isFalse,
      );
    });

    test('prefers the car name; falls back to Unknown', () {
      expect(
        AdvertisementModel.fromJson({
          'carName': 'Geely FJ Cruiser',
          'brand': 'X',
        }).title,
        'Geely FJ Cruiser',
      );
      expect(AdvertisementModel.fromJson({}).title, 'Unknown');
      expect(
        AdvertisementModel.fromJson({
          'url': [
            {'url': 'https://example.com/c.jpg'},
          ],
        }).image,
        'https://example.com/c.jpg',
      );
    });
  });

  group('MyAdvertisementsCubit', () {
    test('loads the advertisements', () async {
      final cubit = MyAdvertisementsCubit(_FakeAdsRepo());
      await cubit.emitMyAdvertisements();
      expect(_ads(cubit), [_geely, _kia]);
    });

    test('a deleted advertisement leaves the list', () async {
      final repo = _FakeAdsRepo();
      final cubit = MyAdvertisementsCubit(repo);
      await cubit.emitMyAdvertisements();

      final error = await cubit.deleteAdvertisement(_geely);

      expect(error, isNull);
      expect(repo.deleted, ['7']);
      expect(_ads(cubit), [_kia]);
    });

    test('a failed delete keeps the list and returns the message', () async {
      final cubit = MyAdvertisementsCubit(
        _FakeAdsRepo(
          deleteResult: ApiResult.failure(
            ApiErrorModel(message: 'forbiddenError', statusCode: 403),
          ),
        ),
      );
      await cubit.emitMyAdvertisements();

      final error = await cubit.deleteAdvertisement(_geely);

      expect(error, 'forbiddenError');
      expect(_ads(cubit), [_geely, _kia]);
    });

    test('an advertisement without an id is not sent', () async {
      final repo = _FakeAdsRepo();
      final cubit = MyAdvertisementsCubit(repo);

      final error = await cubit.deleteAdvertisement(
        const AdvertisementModel(carName: 'No id'),
      );

      expect(error, isNotNull);
      expect(repo.deleted, isEmpty);
    });
  });

  test('Car Details loads an advertisement from its own endpoint', () async {
    final repo = _RecordingCarDetailsRepo();
    final cubit = CarDetailsCubit(repo);

    await cubit.emitCarDetails('7', isAdvertisement: true);
    await cubit.emitCarDetails('12', status: 'Used');

    expect(repo.calls, [('7', 'New', true), ('12', 'Used', false)]);
  });

  group('SelledCarsHistoryScreen', () {
    Future<(_FakeAdsRepo, List<RouteSettings>)> pumpHistory(
      WidgetTester tester, {
      _FakeAdsRepo? repo,
    }) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final fake = repo ?? _FakeAdsRepo();
      final cubit = MyAdvertisementsCubit(fake)..emitMyAdvertisements();
      addTearDown(cubit.close);
      final opened = <RouteSettings>[];

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(366, 815),
          builder: (_, _) => MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: const SelledCarsHistoryScreen(),
            ),
            onGenerateRoute: (settings) {
              opened.add(settings);
              return MaterialPageRoute(builder: (_) => const SizedBox());
            },
          ),
        ),
      );
      await tester.pump();
      return (fake, opened);
    }

    testWidgets('lists the advertisements with their prices', (tester) async {
      await pumpHistory(tester);

      expect(find.text('Selled Cars History'), findsOneWidget);
      expect(find.text('Geely FJ Cruiser'), findsOneWidget);
      expect(find.text('750000'), findsOneWidget);
      expect(find.byTooltip('Delete advertisement'), findsNWidgets(2));
    });

    testWidgets('delete asks first; Cancel keeps the advertisement', (
      tester,
    ) async {
      final (repo, _) = await pumpHistory(tester);

      await tester.tap(find.byTooltip('Delete advertisement').first);
      await tester.pumpAndSettle();
      expect(find.byType(CustomConfirmDialog), findsOneWidget);
      expect(find.text('Delete Advertisement'), findsOneWidget);
      expect(
        find.text('Are you sure you want to delete this advertisement?'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.deleted, isEmpty);
      expect(find.text('Geely FJ Cruiser'), findsOneWidget);
    });

    testWidgets('confirmed delete removes it from the list', (tester) async {
      final (repo, _) = await pumpHistory(tester);

      await tester.tap(find.byTooltip('Delete advertisement').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(repo.deleted, ['7']);
      expect(find.text('Geely FJ Cruiser'), findsNothing);
      expect(find.text('Kia Sportage'), findsOneWidget);
    });

    testWidgets('a failed delete shows why', (tester) async {
      await pumpHistory(
        tester,
        repo: _FakeAdsRepo(
          deleteResult: ApiResult.failure(
            ApiErrorModel(message: 'noInternetError', statusCode: -6),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Delete advertisement').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('noInternetError'), findsOneWidget);
      expect(find.text('Geely FJ Cruiser'), findsOneWidget);
    });

    testWidgets('tapping one opens its personal-ad Car Details', (
      tester,
    ) async {
      final (_, opened) = await pumpHistory(tester);

      await tester.tap(find.text('Geely FJ Cruiser'));
      await tester.pumpAndSettle();

      expect(opened.single.name, Routes.carDetailsScreen);
      expect(opened.single.arguments, CarDetailsSource.advertisement);
      expect(carDetailsId, '7');
      expect(carDetailsStatus, 'Used');
    });

    testWidgets('empty and failed states', (tester) async {
      await pumpHistory(
        tester,
        repo: _FakeAdsRepo(ads: const ApiResult.success([])),
      );
      expect(find.text('No Advertisements Yet'), findsOneWidget);

      await pumpHistory(
        tester,
        repo: _FakeAdsRepo(
          ads: ApiResult.failure(
            ApiErrorModel(message: 'unauthorizedError', statusCode: 401),
          ),
        ),
      );
      expect(find.byType(ErrorScreen), findsOneWidget);
    });
  });

  testWidgets('the profile row opens Selled Cars History', (tester) async {
    tester.view.physicalSize = const Size(1098, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance(),
    );
    addTearDown(getIt.reset);
    final opened = <String?>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(366, 815),
        builder: (_, _) => MaterialApp(
          home: const UserScreen(),
          onGenerateRoute: (settings) {
            opened.add(settings.name);
            return MaterialPageRoute(builder: (_) => const SizedBox());
          },
        ),
      ),
    );

    await tester.tap(find.text('Selled Cars History'));
    await tester.pumpAndSettle();

    expect(opened, [Routes.selledCarsHistoryScreen]);
  });
}
