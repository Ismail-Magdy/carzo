import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/core/widgets/custom_confirm_dialog.dart';
import 'package:carzo/core/widgets/error_screen.dart';
import 'package:carzo/features/service_companies/data/models/company_model.dart';
import 'package:carzo/features/service_companies/data/models/company_type.dart';
import 'package:carzo/features/service_companies/data/repos/service_companies_repo.dart';
import 'package:carzo/features/service_companies/manager/service_companies_cubit.dart';
import 'package:carzo/features/service_companies/manager/service_companies_state.dart'; // maybeWhen
import 'package:carzo/features/service_companies/presentation/screens/company_details_screen.dart';
import 'package:carzo/features/service_companies/presentation/screens/service_companies_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _bupa = CompanyModel(
  id: '4',
  name: 'Bupa Egypt',
  description: 'Bupa Egypt specializes in health insurance.',
  hotline: '16816',
  whatsApp: '01000000000',
  location: 'https://maps.app.goo.gl/8VC456vnAKLsSzs18',
);

const _powerfix = CompanyModel(
  id: '9',
  name: 'Auto Powerfix',
  description: 'Offers comprehensive car maintenance services.',
  phone: '01111111111',
);

class _FakeRepo extends ServiceCompaniesRepo {
  _FakeRepo(this.byType) : super(ApiServices(Dio()));

  final Map<CompanyType, ApiResult<List<CompanyModel>>> byType;
  final List<CompanyType> requested = [];

  @override
  Future<ApiResult<List<CompanyModel>>> getCompanies(CompanyType type) async {
    requested.add(type);
    return byType[type] ?? const ApiResult.success([]);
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
  group('CompanyModel.fromJson', () {
    test('reads the company keys', () {
      final company = CompanyModel.fromJson({
        // As `GET Companies/GetAllInsurance` returns it.
        'id': 4,
        'pictureUrl': 'https://example.com/bupa.png',
        'name': 'Bupa Egypt',
        'description': 'Health and car insurance.',
        'phone': '16816',
        'location': 'https://maps.app.goo.gl/x',
        'whatsApp': '1001644451',
      });

      expect(company.id, '4');
      expect(company.name, 'Bupa Egypt');
      expect(company.logo, 'https://example.com/bupa.png');
      expect(company.description, 'Health and car insurance.');
      expect(company.callNumber, '16816');
      expect(company.location, 'https://maps.app.goo.gl/x');
    });

    test('call and WhatsApp numbers fall back to the phone', () {
      final company = CompanyModel.fromJson({
        // Rescue companies send phone1..3.
        'name': 'Top Care',
        'phone1': '0100',
        'whatsApp': '',
      });

      expect(company.callNumber, '0100');
      expect(company.whatsAppNumber, '0100');
    });
  });

  test('each list has its title and call label', () {
    expect(CompanyType.insurance.title, 'Insurance Companies');
    expect(CompanyType.insurance.phoneLabel, 'Hotline');
    expect(CompanyType.maintenance.title, 'Maintenance Companies');
    expect(CompanyType.maintenance.phoneLabel, 'Phone Number');
    expect(CompanyType.rescue.title, 'Rescue Companies');
  });

  group('ServiceCompaniesCubit', () {
    test('loads the requested list', () async {
      final repo = _FakeRepo({
        CompanyType.maintenance: const ApiResult.success([_powerfix]),
      });
      final cubit = ServiceCompaniesCubit(repo);

      await cubit.emitCompanies(CompanyType.maintenance);

      expect(repo.requested, [CompanyType.maintenance]);
      cubit.state.maybeWhen(
        success: (companies) => expect(companies.single.name, 'Auto Powerfix'),
        orElse: () => fail('expected success, got ${cubit.state}'),
      );
    });

    test('emits failure with the API message', () async {
      final cubit = ServiceCompaniesCubit(
        _FakeRepo({
          CompanyType.rescue: ApiResult.failure(
            ApiErrorModel(message: 'timeoutError', statusCode: -3),
          ),
        }),
      );

      await cubit.emitCompanies(CompanyType.rescue);

      expect(
        cubit.state.maybeWhen(failure: (e) => e.message, orElse: () => null),
        'timeoutError',
      );
    });
  });

  group('ServiceCompaniesScreen', () {
    Future<void> pumpList(
      WidgetTester tester,
      CompanyType type,
      ApiResult<List<CompanyModel>> result, {
      Route<dynamic>? Function(RouteSettings)? routes,
    }) async {
      _phoneSurface(tester);
      final cubit = ServiceCompaniesCubit(_FakeRepo({type: result}))
        ..emitCompanies(type);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: ServiceCompaniesScreen(type: type),
          ),
          routes: routes,
        ),
      );
      await tester.pump();
    }

    testWidgets('lists companies and opens details with the type', (
      tester,
    ) async {
      Object? opened;
      await pumpList(
        tester,
        CompanyType.insurance,
        const ApiResult.success([_bupa]),
        routes: (settings) {
          if (settings.name == Routes.companyDetailsScreen) {
            opened = settings.arguments;
            return MaterialPageRoute(builder: (_) => const SizedBox());
          }
          return null;
        },
      );

      expect(find.text('Insurance Companies'), findsOneWidget);
      expect(find.text('Bupa Egypt'), findsOneWidget);

      await tester.tap(find.text('Bupa Egypt'));
      await tester.pumpAndSettle();

      final args = opened as CompanyDetailsArgs;
      expect(args.company, _bupa);
      expect(args.type, CompanyType.insurance);
    });

    testWidgets('empty and failed states', (tester) async {
      await pumpList(tester, CompanyType.rescue, const ApiResult.success([]));
      expect(find.text('Rescue Companies'), findsOneWidget);
      expect(find.text('No Companies Available'), findsOneWidget);

      await pumpList(
        tester,
        CompanyType.maintenance,
        ApiResult.failure(
          ApiErrorModel(message: 'noInternetError', statusCode: -6),
        ),
      );
      expect(find.byType(ErrorScreen), findsOneWidget);
    });
  });

  group('CompanyDetailsScreen', () {
    Future<void> pumpDetails(
      WidgetTester tester,
      CompanyModel company,
      CompanyType type,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _app(
          CompanyDetailsScreen(
            args: CompanyDetailsArgs(company: company, type: type),
          ),
        ),
      );
    }

    testWidgets('insurance shows Hotline, WhatsApp and Location', (
      tester,
    ) async {
      await pumpDetails(tester, _bupa, CompanyType.insurance);

      expect(find.text('Company Details'), findsOneWidget);
      expect(find.text('Bupa Egypt'), findsOneWidget);
      expect(find.text(_bupa.description!), findsOneWidget);
      expect(find.text('Hotline'), findsOneWidget);
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
    });

    testWidgets('maintenance shows Phone Number; missing ones hidden', (
      tester,
    ) async {
      await pumpDetails(tester, _powerfix, CompanyType.maintenance);

      expect(find.text('Phone Number'), findsOneWidget);
      // WhatsApp falls back to the phone number.
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.text('Location'), findsNothing);
      expect(find.text('Hotline'), findsNothing);
    });

    testWidgets('a listed hotline is labelled Hotline in any list', (
      tester,
    ) async {
      await pumpDetails(tester, _bupa, CompanyType.rescue);

      expect(find.text('Hotline'), findsOneWidget);
      expect(find.text('Phone Number'), findsNothing);
    });

    testWidgets('the call button confirms with the number first', (
      tester,
    ) async {
      await pumpDetails(tester, _bupa, CompanyType.insurance);

      await tester.tap(find.text('Hotline'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomConfirmDialog), findsOneWidget);
      expect(find.text('16816'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomConfirmDialog), findsNothing);
    });

    testWidgets('Location confirms with the map link', (tester) async {
      await pumpDetails(tester, _bupa, CompanyType.insurance);

      await tester.tap(find.text('Location'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomConfirmDialog), findsOneWidget);
      expect(find.text(_bupa.location!), findsOneWidget);
    });
  });
}
