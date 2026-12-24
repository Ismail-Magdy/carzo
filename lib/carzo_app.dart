import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/routes/app_router.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CarzoApp extends StatelessWidget {
  const CarzoApp({super.key, required this.appRouter, this.isLoggedIn = false});
  final AppRouter appRouter;

  /// Logged-in users start on Home; everyone else on Get Started.
  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    // FavoriteCubit is an app-wide singleton, so it is provided once here
    // (as a value, so it is never closed) and is available on every route.
    return BlocProvider<FavoriteCubit>.value(
      value: getIt<FavoriteCubit>(),
      child: ScreenUtilInit(
        designSize: const Size(366, 815),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, child) => GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: "Poppins"),
            onGenerateRoute: appRouter.generateRoute,
            initialRoute: isLoggedIn
                ? Routes.rootScreen
                : Routes.getStartedScreen,
          ),
        ),
      ),
    );
  }
}
