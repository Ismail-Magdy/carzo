import 'dart:async';

import 'package:carzo/carzo_app.dart';
import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/routes/app_router.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/get_started/presentation/screens/get_started_screen.dart';
import 'package:carzo/features/no_internet/presentation/screens/no_internet_screen.dart';
import 'package:carzo/features/no_internet/presentation/widgets/no_internet_gate.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _none = [ConnectivityResult.none];
const _wifi = [ConnectivityResult.wifi];

/// Reports [initial] first, then whatever the test adds to [changes].
class _FakeConnectivity implements Connectivity {
  _FakeConnectivity(this.initial, {this.failing = false});

  final List<ConnectivityResult> initial;
  final bool failing;
  final changes = StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async =>
      failing ? throw PlatformException(code: 'unavailable') : initial;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      failing ? Stream.error(PlatformException(code: 'x')) : changes.stream;
}

/// Counts taps, to check the app keeps its state and is not tappable
/// while the page covers it.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => setState(() => taps++),
        child: Text('taps $taps'),
      ),
    ),
  );
}

Future<void> _pumpGate(WidgetTester tester, Connectivity connectivity) async {
  tester.view.physicalSize = const Size(1098, 2445);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(366, 815),
      builder: (_, _) => MaterialApp(
        builder: (context, child) =>
            NoInternetGate(connectivity: connectivity, child: child!),
        home: const _Counter(),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test('offline only when every connection is none', () {
    expect(NoInternetGate.isOffline(_none), isTrue);
    expect(NoInternetGate.isOffline(_wifi), isFalse);
    expect(
      NoInternetGate.isOffline([
        ConnectivityResult.none,
        ConnectivityResult.mobile,
      ]),
      isFalse,
    );
    expect(NoInternetGate.isOffline(const []), isFalse);
  });

  testWidgets('covers the app offline and uncovers it when back', (
    tester,
  ) async {
    final connectivity = _FakeConnectivity(_wifi);
    await _pumpGate(tester, connectivity);

    expect(find.byType(NoInternetScreen), findsNothing);
    await tester.tap(find.text('taps 0'));
    await tester.pump();

    connectivity.changes.add(_none);
    await tester.pump();
    expect(find.text('No Internet Connection'), findsOneWidget);
    expect(
      find.text('Please check your network settings and try again.'),
      findsOneWidget,
    );

    connectivity.changes.add(_wifi);
    await tester.pump();
    expect(find.byType(NoInternetScreen), findsNothing);
    // The screen underneath kept its state.
    expect(find.text('taps 1'), findsOneWidget);
  });

  testWidgets('starting offline shows the page right away', (tester) async {
    await _pumpGate(tester, _FakeConnectivity(_none));
    expect(find.byType(NoInternetScreen), findsOneWidget);
  });

  testWidgets('the covered app ignores taps', (tester) async {
    await _pumpGate(tester, _FakeConnectivity(_none));

    await tester.tap(find.text('taps 0'), warnIfMissed: false);
    await tester.pump();

    expect(find.text('taps 0'), findsOneWidget);
  });

  testWidgets('if connectivity cannot be read the app stays usable', (
    tester,
  ) async {
    await _pumpGate(tester, _FakeConnectivity(_none, failing: true));
    await tester.pump();

    expect(find.byType(NoInternetScreen), findsNothing);
    expect(find.text('taps 0'), findsOneWidget);
  });

  testWidgets('the whole app is covered, whatever the screen', (tester) async {
    tester.view.physicalSize = const Size(1098, 2445);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    getIt.registerLazySingleton<FavoriteCubit>(() => FavoriteCubit());
    addTearDown(getIt.reset);

    await tester.pumpWidget(
      CarzoApp(appRouter: AppRouter(), connectivity: _FakeConnectivity(_none)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GetStartedScreen), findsOneWidget);
    expect(find.byType(NoInternetScreen), findsOneWidget);
  });

  test('the illustration is bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(
      await rootBundle.load('assets/images/photos/no_internet.svg'),
      isNotNull,
    );
  });
}
