import 'package:carzo/core/routes/app_router.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/features/our_services/data/models/our_service.dart';
import 'package:carzo/features/our_services/presentation/screens/our_services_screen.dart';
import 'package:carzo/features/service_companies/data/models/company_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the seven services open their screens', () {
    expect(OurService.all.map((s) => (s.route, s.arguments)), [
      (Routes.newCarsScreen, null),
      (Routes.usedCarsScreen, null),
      (Routes.sellCarScreen, null),
      (Routes.carShowroomsScreen, null),
      (Routes.serviceCompaniesScreen, CompanyType.insurance),
      (Routes.serviceCompaniesScreen, CompanyType.maintenance),
      (Routes.serviceCompaniesScreen, CompanyType.rescue),
    ]);
  });

  test('every service picture is bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final service in OurService.all) {
      expect(
        await rootBundle.load(service.imageAsset),
        isNotNull,
        reason: service.imageAsset,
      );
    }
  });

  test('the app router opens Our Services', () {
    final route = AppRouter().generateRoute(
      const RouteSettings(name: Routes.ourServicesScreen),
    );
    expect(route, isA<MaterialPageRoute>());
  });

  testWidgets('lists the services and opens the tapped one', (tester) async {
    tester.view.physicalSize = const Size(1098, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final opened = <RouteSettings>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(366, 815),
        builder: (_, _) => MaterialApp(
          home: const OurServicesScreen(),
          onGenerateRoute: (settings) {
            opened.add(settings);
            return MaterialPageRoute(builder: (_) => const SizedBox());
          },
        ),
      ),
    );

    expect(find.text('Our Services'), findsOneWidget);
    for (final service in OurService.all) {
      expect(find.text(service.title), findsOneWidget);
    }

    await tester.tap(find.text('Maintenance\nCompanies'));
    await tester.pumpAndSettle();

    expect(opened.single.name, Routes.serviceCompaniesScreen);
    expect(opened.single.arguments, CompanyType.maintenance);
  });
}
