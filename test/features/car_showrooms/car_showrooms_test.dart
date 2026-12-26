import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/core/widgets/no_cars_available.dart';
import 'package:carzo/features/car_showrooms/data/models/showroom_model.dart';
import 'package:carzo/features/car_showrooms/data/repos/car_showrooms_repo.dart';
import 'package:carzo/features/car_showrooms/manager/car_showrooms_cubit.dart';
import 'package:carzo/features/car_showrooms/manager/car_showrooms_state.dart';
import 'package:carzo/features/car_showrooms/manager/showroom_cars_cubit.dart';
import 'package:carzo/features/car_showrooms/presentation/screens/car_showrooms_screen.dart';
import 'package:carzo/features/car_showrooms/presentation/screens/showroom_details_screen.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _autoStad = ShowroomModel(
  id: '3',
  name: 'Auto Stad',
  phone: '+201033665821',
  location: 'https://maps.app.goo.gl/LiAZELkRdiMKoKyp7',
  facebook: 'https://www.facebook.com/share/12LXuSkCaN3/',
);

final _cupra = AllCarsModel(
  carId: 10,
  carName: 'Cupra Leon',
  condition: 'New',
  dealershipName: 'Auto Stad',
  price: 1799000,
);

class _FakeRepo extends CarShowroomsRepo {
  _FakeRepo({
    this.showrooms = const ApiResult.success([]),
    ApiResult<List<AllCarsModel>>? cars,
  }) : cars = cars ?? const ApiResult.success([]),
       super(ApiServices(Dio()));

  final ApiResult<List<ShowroomModel>> showrooms;
  final ApiResult<List<AllCarsModel>> cars;
  final List<String> carRequests = [];

  @override
  Future<ApiResult<List<ShowroomModel>>> getShowrooms() async => showrooms;

  @override
  Future<ApiResult<List<AllCarsModel>>> getShowroomCars(String id) async {
    carRequests.add(id);
    return cars;
  }
}

Widget _app(Widget home, {Route<dynamic>? Function(RouteSettings)? routes}) {
  return ScreenUtilInit(
    designSize: const Size(366, 815),
    builder: (_, _) => MaterialApp(home: home, onGenerateRoute: routes),
  );
}

void _phoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1098, 2445);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  group('ShowroomModel.fromJson', () {
    test('reads the dealership keys', () {
      // As `GET Dealership/GetAllDealership` returns it.
      final showroom = ShowroomModel.fromJson({
        'id': 106278694,
        'pictureUrl': 'https://example.com/autostad.png',
        'branch1': 'https://maps.app.goo.gl/x',
        'branch2': null,
        'name': 'Auto Stad',
        'phone1': '1033665821',
        'phone2': 1033665821,
        'whatsApp1': 1033665822,
        'facebook': 'https://facebook.com/autostad',
      });

      expect(showroom.id, '106278694');
      expect(showroom.name, 'Auto Stad');
      expect(showroom.logo, 'https://example.com/autostad.png');
      expect(showroom.phone, '1033665821');
      expect(showroom.whatsAppNumber, '1033665822');
      expect(showroom.location, 'https://maps.app.goo.gl/x');
      expect(showroom.facebook, 'https://facebook.com/autostad');
    });

    test('WhatsApp falls back to the phone; blanks are null', () {
      final showroom = ShowroomModel.fromJson({
        'id': '7',
        'name': 'Soltan Auto',
        'phone1': '0100',
        'facebook': '  ',
        'pictureUrl': 'https://example.com/soltan.png',
      });

      expect(showroom.whatsAppNumber, '0100');
      expect(showroom.facebook, isNull);
      expect(showroom.logo, 'https://example.com/soltan.png');
      expect(
        ShowroomModel.fromJson({'whatsApp': '0111'}).whatsAppNumber,
        '0111',
      );
    });
  });

  group('cubits', () {
    test('CarShowroomsCubit emits the showrooms', () async {
      final cubit = CarShowroomsCubit(
        _FakeRepo(showrooms: const ApiResult.success([_autoStad])),
      );

      await cubit.emitShowrooms();

      cubit.state.maybeWhen(
        success: (showrooms) => expect(showrooms.single.name, 'Auto Stad'),
        orElse: () => fail('expected success, got ${cubit.state}'),
      );
    });

    test('CarShowroomsCubit emits failure with the API message', () async {
      final cubit = CarShowroomsCubit(
        _FakeRepo(
          showrooms: ApiResult.failure(
            ApiErrorModel(message: 'timeoutError', statusCode: -3),
          ),
        ),
      );

      await cubit.emitShowrooms();

      expect(
        cubit.state.maybeWhen(failure: (e) => e.message, orElse: () => null),
        'timeoutError',
      );
    });

    test('ShowroomCarsCubit asks for the showroom id', () async {
      final repo = _FakeRepo(cars: ApiResult.success([_cupra]));
      final cubit = ShowroomCarsCubit(repo);

      await cubit.emitShowroomCars('3');

      expect(repo.carRequests, ['3']);
      cubit.state.maybeWhen(
        success: (cars) => expect(cars.single.carName, 'Cupra Leon'),
        orElse: () => fail('expected success, got ${cubit.state}'),
      );
    });

    test('ShowroomCarsCubit without an id shows no cars', () async {
      final repo = _FakeRepo();
      final cubit = ShowroomCarsCubit(repo);

      await cubit.emitShowroomCars(null);

      expect(repo.carRequests, isEmpty);
      expect(
        cubit.state,
        const CarShowroomsState<List<AllCarsModel>>.success([]),
      );
    });
  });

  group('CarShowroomsScreen', () {
    testWidgets('lists the showrooms and opens one with its model', (
      tester,
    ) async {
      _phoneSurface(tester);
      final cubit = CarShowroomsCubit(
        _FakeRepo(
          showrooms: const ApiResult.success([
            _autoStad,
            ShowroomModel(id: '1', name: 'Four Brothers'),
          ]),
        ),
      )..emitShowrooms();
      addTearDown(cubit.close);
      Object? opened;

      await tester.pumpWidget(
        _app(
          BlocProvider.value(value: cubit, child: const CarShowroomsScreen()),
          routes: (settings) {
            if (settings.name == Routes.showroomDetailsScreen) {
              opened = settings.arguments;
              return MaterialPageRoute(builder: (_) => const SizedBox());
            }
            return null;
          },
        ),
      );
      await tester.pump();

      expect(find.text('Car Showrooms'), findsOneWidget);
      expect(find.text('Four Brothers'), findsOneWidget);
      // No logo URL: the initials stand in.
      expect(find.text('AS'), findsOneWidget);

      await tester.tap(find.text('Auto Stad'));
      await tester.pumpAndSettle();
      expect(opened, _autoStad);
    });

    testWidgets('empty and failed states', (tester) async {
      _phoneSurface(tester);
      final empty = CarShowroomsCubit(_FakeRepo())..emitShowrooms();
      addTearDown(empty.close);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(value: empty, child: const CarShowroomsScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('No Showrooms Available'), findsOneWidget);

      final failed = CarShowroomsCubit(
        _FakeRepo(
          showrooms: ApiResult.failure(
            ApiErrorModel(message: 'noInternetError', statusCode: -6),
          ),
        ),
      )..emitShowrooms();
      addTearDown(failed.close);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(value: failed, child: const CarShowroomsScreen()),
        ),
      );
      await tester.pump();
      expect(find.byType(ErrorScreen), findsOneWidget);
    });
  });

  group('ShowroomDetailsScreen', () {
    Future<void> pumpDetails(
      WidgetTester tester,
      ShowroomModel showroom,
      ApiResult<List<AllCarsModel>> cars,
    ) async {
      _phoneSurface(tester);
      final cubit = ShowroomCarsCubit(_FakeRepo(cars: cars))
        ..emitShowroomCars(showroom.id);
      addTearDown(cubit.close);
      final favorites = FavoriteCubit();
      addTearDown(favorites.close);

      await tester.pumpWidget(
        _app(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cubit),
              BlocProvider.value(value: favorites),
            ],
            child: ShowroomDetailsScreen(showroom: showroom),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows the header, contact buttons and cars', (tester) async {
      await pumpDetails(tester, _autoStad, ApiResult.success([_cupra]));

      expect(find.text('Showroom Details'), findsOneWidget);
      expect(find.text('Auto Stad'), findsWidgets);
      expect(find.byTooltip('Location'), findsOneWidget);
      expect(find.byTooltip('Phone Number'), findsOneWidget);
      // WhatsApp falls back to the phone number.
      expect(find.byTooltip('WhatsApp'), findsOneWidget);
      expect(find.byTooltip('Facebook'), findsOneWidget);
      expect(find.text('Cupra Leon'), findsOneWidget);
      expect(find.text('1799000'), findsOneWidget);
    });

    testWidgets('hides buttons for missing contacts', (tester) async {
      await pumpDetails(
        tester,
        const ShowroomModel(id: '1', name: 'Four Brothers'),
        const ApiResult.success([]),
      );

      expect(find.byTooltip('Location'), findsNothing);
      expect(find.byTooltip('Phone Number'), findsNothing);
      expect(find.byTooltip('WhatsApp'), findsNothing);
      expect(find.byTooltip('Facebook'), findsNothing);
      expect(find.byType(NoCarsAvailable), findsOneWidget);
    });

    testWidgets('Location asks for confirmation with the link', (tester) async {
      await pumpDetails(tester, _autoStad, const ApiResult.success([]));

      await tester.tap(find.byTooltip('Location'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomConfirmDialog), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text(_autoStad.location!), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomConfirmDialog), findsNothing);
    });

    testWidgets('shows the error screen when the cars fail', (tester) async {
      await pumpDetails(
        tester,
        _autoStad,
        ApiResult.failure(
          ApiErrorModel(message: 'serverError', statusCode: 500),
        ),
      );

      expect(find.byType(ErrorScreen), findsOneWidget);
      expect(find.text('Auto Stad'), findsWidgets);
    });
  });
}
