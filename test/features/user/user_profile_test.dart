import 'package:carzo/carzo_app.dart';
import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/helpers/auth_session.dart';
import 'package:carzo/core/helpers/constants.dart';
import 'package:carzo/core/helpers/support_contacts.dart';
import 'package:carzo/core/networking/dio_factory.dart';
import 'package:carzo/core/routes/app_router.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/service_companies/data/models/company_type.dart';
import 'package:carzo/features/user/presentation/screens/privacy_policy_screen.dart';
import 'package:carzo/features/user/presentation/screens/user_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records the routes the app asks for instead of building them.
class _RecordingRouter extends AppRouter {
  final List<RouteSettings> requested = [];

  @override
  Route? generateRoute(RouteSettings settings) {
    requested.add(settings);
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => Text('route ${settings.name}'),
    );
  }
}

Future<void> _setUpStorage({
  Map<String, Object> prefs = const {},
  Map<String, String> secure = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  FlutterSecureStorage.setMockInitialValues(secure);
  getIt.registerSingleton<SharedPreferences>(
    await SharedPreferences.getInstance(),
  );
}

void _phoneSurface(WidgetTester tester, {double height = 2445}) {
  tester.view.physicalSize = Size(1098, height);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() async {
    await getIt.reset();
    DioFactory.dio = null;
  });

  group('AuthSession', () {
    test('logged in only when a token is saved', () async {
      await _setUpStorage();
      expect(await AuthSession.isLoggedIn(), isFalse);

      await getIt.reset();
      await _setUpStorage(secure: {SharedPrefKeys.userToken: 'token'});
      expect(await AuthSession.isLoggedIn(), isTrue);
    });

    test('logout forgets the user but keeps other app data', () async {
      await _setUpStorage(
        prefs: {
          SharedPrefKeys.userName: 'Ahmed Hany',
          SharedPrefKeys.userEmail: 'ahmed@example.com',
          SharedPrefKeys.appUserId: '42',
          'favorites': 'kept',
        },
        secure: {SharedPrefKeys.userToken: 'token'},
      );
      DioFactory.dio = Dio()
        ..options.headers = {
          'Accept': 'application/json',
          'Authorization': 'Bearer token',
        };

      await AuthSession.logout();

      final prefs = getIt<SharedPreferences>();
      expect(await AuthSession.isLoggedIn(), isFalse);
      expect(prefs.getString(SharedPrefKeys.userName), isNull);
      expect(prefs.getString(SharedPrefKeys.userEmail), isNull);
      expect(prefs.getString(SharedPrefKeys.appUserId), isNull);
      expect(prefs.getString('favorites'), 'kept');
      expect(DioFactory.dio!.options.headers, {'Accept': 'application/json'});
    });

    test('the login header keeps Accept', () {
      DioFactory.dio = Dio();
      DioFactory.setTokenIntoHeaderAfterLogin('abc');
      expect(DioFactory.dio!.options.headers, {
        'Accept': 'application/json',
        'Authorization': 'Bearer abc',
      });
    });
  });

  group('start screen', () {
    Future<_RecordingRouter> boot(WidgetTester tester, bool isLoggedIn) async {
      _phoneSurface(tester);
      getIt.registerLazySingleton<FavoriteCubit>(() => FavoriteCubit());
      final router = _RecordingRouter();
      await tester.pumpWidget(
        CarzoApp(appRouter: router, isLoggedIn: isLoggedIn),
      );
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('logged-in users start on Home', (tester) async {
      final router = await boot(tester, true);
      expect(router.requested.map((s) => s.name), contains(Routes.rootScreen));
      expect(find.text('route ${Routes.rootScreen}'), findsOneWidget);
    });

    testWidgets('everyone else starts on Get Started', (tester) async {
      final router = await boot(tester, false);
      expect(
        router.requested.map((s) => s.name),
        isNot(contains(Routes.rootScreen)),
      );
      expect(find.text('route ${Routes.getStartedScreen}'), findsOneWidget);
    });
  });

  group('UserScreen', () {
    Future<List<RouteSettings>> pumpProfile(
      WidgetTester tester, {
      Map<String, Object> prefs = const {
        SharedPrefKeys.userName: 'Ahmed Hany',
        SharedPrefKeys.userEmail: 'ahmed_hany@example.com',
      },
    }) async {
      // Tall surface: every row is visible without scrolling.
      _phoneSurface(tester, height: 4200);
      await _setUpStorage(
        prefs: prefs,
        secure: {SharedPrefKeys.userToken: 'token'},
      );
      final opened = <RouteSettings>[];
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(366, 815),
          builder: (_, _) => MaterialApp(
            home: const UserScreen(),
            onGenerateRoute: (settings) {
              opened.add(settings);
              return MaterialPageRoute(
                builder: (_) => Text('route ${settings.name}'),
              );
            },
          ),
        ),
      );
      return opened;
    }

    testWidgets('shows the user and every row of the design', (tester) async {
      await pumpProfile(tester);

      expect(find.text('User Profile'), findsOneWidget);
      expect(find.text('AH'), findsOneWidget);
      expect(find.text('Ahmed Hany'), findsOneWidget);
      expect(find.text('ahmed_hany@example.com'), findsOneWidget);
      expect(find.text('Edit profile'), findsOneWidget);
      for (final row in [
        'General',
        'Notifications',
        'Selled Cars History',
        'Sell Car',
        'Car Showrooms',
        'Insurance Companies',
        'Maintenance Companies',
        'Rescue Companies',
        'New Cars',
        'Used Cars',
        'Support',
        'Help Support Chat',
        'Customer Service',
        'Invite Friends',
        'Privacy Policy',
        'Log out',
      ]) {
        expect(find.text(row), findsOneWidget, reason: row);
      }
    });

    testWidgets('without a saved name it greets a guest', (tester) async {
      await pumpProfile(tester, prefs: const {});
      expect(find.text('Guest'), findsOneWidget);
    });

    testWidgets('Edit profile shows the not-available warning', (tester) async {
      await pumpProfile(tester);

      await tester.tap(find.text('Edit profile'));
      await tester.pumpAndSettle();

      expect(find.text('Warning'), findsOneWidget);
      expect(find.text('This feature is not available yet'), findsOneWidget);
    });

    testWidgets('rows open their screens with the right arguments', (
      tester,
    ) async {
      final opened = await pumpProfile(tester);

      await tester.tap(find.text('Maintenance Companies'));
      await tester.pumpAndSettle();
      expect(opened.last.name, Routes.serviceCompaniesScreen);
      expect(opened.last.arguments, CompanyType.maintenance);

      Navigator.of(tester.element(find.byType(Text).last)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(opened.last.name, Routes.privacyPolicyScreen);
    });

    testWidgets('Log out asks first; Cancel keeps the session', (tester) async {
      await pumpProfile(tester);

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomConfirmDialog), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await AuthSession.isLoggedIn(), isTrue);
      expect(find.text('User Profile'), findsOneWidget);
    });

    testWidgets('confirmed Log out clears the session and opens login', (
      tester,
    ) async {
      final opened = await pumpProfile(tester);

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Log out'));
      await tester.pumpAndSettle();

      expect(await AuthSession.isLoggedIn(), isFalse);
      expect(opened.last.name, Routes.loginScreen);
      expect(find.text('User Profile'), findsNothing);
    });
  });

  testWidgets('Privacy Policy shows the design text', (tester) async {
    _phoneSurface(tester);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(366, 815),
        builder: (_, _) => const MaterialApp(home: PrivacyPolicyScreen()),
      ),
    );

    expect(find.text('Privacy Policy'), findsNWidgets(2));
    expect(find.text('Welcome to Carzo!'), findsOneWidget);
    expect(find.text('What Information We Collect'), findsOneWidget);
    expect(find.text('Information You Provide'), findsOneWidget);
  });

  test('the invite text carries the app link', () {
    expect(SupportContacts.inviteText, contains(SupportContacts.appLink));
    expect(SupportContacts.inviteText, startsWith('Carzo App Link: '));
  });
}
