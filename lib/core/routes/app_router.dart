import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/core/helpers/constants.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/features/brands/manager/all_brands_cubit.dart';
import 'package:carzo/features/brands/presentation/screens/brands_screen.dart';
import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/manager/car_details_cubit.dart';
import 'package:carzo/features/car_details/presentation/screens/car_details_screen.dart';
import 'package:carzo/features/favorite/presentation/screens/favorite_screen.dart';
import 'package:carzo/features/get_started/presentation/screens/get_started_screen.dart';
import 'package:carzo/features/home/presentation/screens/home_screen.dart';
import 'package:carzo/features/login/manager/login_cubit.dart';
import 'package:carzo/features/login/presentation/screens/login_screen.dart';
import 'package:carzo/core/helpers/car_brands.dart';
import 'package:carzo/features/new_cars/manager/new_cars_cubit.dart';
import 'package:carzo/features/new_cars/presentation/screens/new_cars_screen.dart';
import 'package:carzo/features/used_cars/manager/used_cars_cubit.dart';
import 'package:carzo/features/used_cars/presentation/screens/used_cars_screen.dart';
import 'package:carzo/features/car_showrooms/data/models/showroom_model.dart';
import 'package:carzo/features/car_showrooms/manager/car_showrooms_cubit.dart';
import 'package:carzo/features/car_showrooms/manager/showroom_cars_cubit.dart';
import 'package:carzo/features/car_showrooms/presentation/screens/car_showrooms_screen.dart';
import 'package:carzo/features/car_showrooms/presentation/screens/showroom_details_screen.dart';
import 'package:carzo/features/service_companies/data/models/company_type.dart';
import 'package:carzo/features/service_companies/manager/service_companies_cubit.dart';
import 'package:carzo/features/service_companies/presentation/screens/company_details_screen.dart';
import 'package:carzo/features/service_companies/presentation/screens/service_companies_screen.dart';
import 'package:carzo/features/sell_car/manager/sell_car_cubit.dart';
import 'package:carzo/features/our_services/presentation/screens/our_services_screen.dart';
import 'package:carzo/features/chat/manager/chat_cubit.dart';
import 'package:carzo/features/chat/presentation/screens/help_support_chat_screen.dart';
import 'package:carzo/features/sell_car/presentation/screens/sell_car_screen.dart';
import 'package:carzo/features/sell_car/presentation/screens/sell_personal_car_screen.dart';
import 'package:carzo/features/notification/presentation/screens/notification_screen.dart';
import 'package:carzo/features/recommend_for_you/manager/all_cars_cubit.dart';
import 'package:carzo/features/recommend_for_you/presentation/screens/recommend_for_you_screen.dart';
import 'package:carzo/features/root/presentation/screens/root_screen.dart';
import 'package:carzo/features/sign_up/manager/sign_up_cubit.dart';
import 'package:carzo/features/sign_up/presentation/screens/sign_up_screen.dart';
import 'package:carzo/features/user/presentation/screens/user_screen.dart';
import 'package:carzo/features/user/presentation/screens/privacy_policy_screen.dart';
import 'package:carzo/features/selled_cars_history/manager/my_advertisements_cubit.dart';
import 'package:carzo/features/selled_cars_history/presentation/screens/selled_cars_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/car_brand/manager/car_brand_cubit.dart';
import '../../features/car_brand/presentation/screens/car_brand_screen.dart';
import '../../features/recommend_for_you/data/repos/all_cars_repo.dart';
import '../../features/search/manager/search_cubit.dart';

class AppRouter {
  Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      /// GetStarted Screen
      case Routes.getStartedScreen:
        return MaterialPageRoute(builder: (_) => const GetStartedScreen());

      /// Login Screen
      case Routes.loginScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<LoginCubit>(
            create: (context) => getIt<LoginCubit>(),
            child: const LoginScreen(),
          ),
        );

      /// SignUp Screen
      case Routes.signUpScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<SignUpCubit>(
            create: (context) => getIt<SignUpCubit>(),
            child: const SignUpScreen(),
          ),
        );

      /// Home Screen
      case Routes.homeScreen:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<AllCarsCubit>(
                create: (context) =>
                    AllCarsCubit(getIt<AllCarsRepo>())..emitAllCars(),
              ),

              // BlocProvider(
              //   create:
              //       (context) =>
              //           SearchCarsCubit(getIt<SearchCarsRepo>())
              //             ..emitGetFilteredCars(filterSearchByBrand),
              // ),
            ],
            child: const HomeScreen(),
          ),
        );

      /// Root Screen
      case Routes.rootScreen:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<AllCarsCubit>(
                create: (context) => getIt<AllCarsCubit>()..emitAllCars(),
              ),
              // At the root so the query and brand survive tab switches.
              BlocProvider<SearchCubit>(
                create: (context) =>
                    getIt<SearchCubit>()..selectBrand(CarBrands.all),
              ),
            ],
            child: const RootScreen(),
          ),
        );

      /// NotificationScreen
      case Routes.notificationScreen:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());

      /// UserScreen
      case Routes.userScreen:
        return MaterialPageRoute(builder: (_) => const UserScreen());

      /// RecommendForYouScreen
      case Routes.recommendForYouScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<AllCarsCubit>(
            create: (context) => getIt<AllCarsCubit>()..emitAllCars(),
            child: const RecommendForYouScreen(),
          ),
        );

      /// Favorite Screen
      case Routes.favoriteScreen:
        return MaterialPageRoute(builder: (_) => const FavoriteScreen());

      /// Car Details Screen
      /// (arguments: CarDetailsSource.advertisement for a personal ad)
      case Routes.carDetailsScreen:
        final isAdvertisement =
            settings.arguments == CarDetailsSource.advertisement;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<CarDetailsCubit>(
            create: (context) => getIt<CarDetailsCubit>()
              ..emitCarDetails(carDetailsId, isAdvertisement: isAdvertisement),
            child: const CarDetailsScreen(),
          ),
        );

      /// Brands Screen
      case Routes.brandsScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<AllBrandsCubit>(
            create: (context) => getIt<AllBrandsCubit>()..emitAllBrands(),
            child: const BrandsScreen(),
          ),
        );

      /// Car Brand Screen
      case Routes.carBrandScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<CarBrandCubit>(
            create: (context) =>
                getIt<CarBrandCubit>()..emitGetAllBrandCars(masterBrandName),
            child: CarBrandScreen(brandName: masterBrandName),
          ),
        );

      /// New Cars Screen
      case Routes.newCarsScreen:
        // Optional argument: the brand to pre-select (defaults to ALL).
        final brand = settings.arguments as String? ?? CarBrands.all;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<NewCarsCubit>(
            create: (context) => getIt<NewCarsCubit>()..emitNewCars(brand),
            child: const NewCarsScreen(),
          ),
        );

      /// Used Cars Screen
      case Routes.usedCarsScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<UsedCarsCubit>(
            create: (context) => getIt<UsedCarsCubit>()..emitUsedCars(),
            child: const UsedCarsScreen(),
          ),
        );

      /// CarShowroomsScreen
      case Routes.carShowroomsScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<CarShowroomsCubit>(
            create: (context) => getIt<CarShowroomsCubit>()..emitShowrooms(),
            child: const CarShowroomsScreen(),
          ),
        );

      /// ShowroomDetailsScreen (arguments: the tapped ShowroomModel)
      case Routes.showroomDetailsScreen:
        final showroom = settings.arguments as ShowroomModel;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ShowroomCarsCubit>(
            create: (context) =>
                getIt<ShowroomCarsCubit>()..emitShowroomCars(showroom.id),
            child: ShowroomDetailsScreen(showroom: showroom),
          ),
        );

      /// ServiceCompaniesScreen (arguments: which CompanyType list)
      case Routes.serviceCompaniesScreen:
        final type = settings.arguments as CompanyType;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ServiceCompaniesCubit>(
            create: (context) =>
                getIt<ServiceCompaniesCubit>()..emitCompanies(type),
            child: ServiceCompaniesScreen(type: type),
          ),
        );

      /// CompanyDetailsScreen (arguments: CompanyDetailsArgs)
      case Routes.companyDetailsScreen:
        return MaterialPageRoute(
          builder: (_) => CompanyDetailsScreen(
            args: settings.arguments as CompanyDetailsArgs,
          ),
        );

      /// SellCarScreen (hub with the Recommended For You row)
      case Routes.sellCarScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<AllCarsCubit>(
            create: (context) => getIt<AllCarsCubit>()..emitAllCars(),
            child: const SellCarScreen(),
          ),
        );

      /// SellPersonalCarScreen
      case Routes.sellPersonalCarScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<SellCarCubit>(
            create: (context) => getIt<SellCarCubit>(),
            child: const SellPersonalCarScreen(),
          ),
        );

      /// OurServicesScreen
      case Routes.ourServicesScreen:
        return MaterialPageRoute(builder: (_) => const OurServicesScreen());

      /// HelpSupportChatScreen (a new conversation per visit)
      case Routes.helpSupportChatScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ChatCubit>(
            create: (context) => getIt<ChatCubit>(),
            child: const HelpSupportChatScreen(),
          ),
        );

      /// PrivacyPolicyScreen
      case Routes.privacyPolicyScreen:
        return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());

      /// SelledCarsHistoryScreen
      case Routes.selledCarsHistoryScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<MyAdvertisementsCubit>(
            create: (context) =>
                getIt<MyAdvertisementsCubit>()..emitMyAdvertisements(),
            child: const SelledCarsHistoryScreen(),
          ),
        );

      /// Default Case
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text("No Page Found For This ${settings.name}"),
            ),
          ),
        );
    }
  }
}
