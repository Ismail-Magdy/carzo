import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/core/networking/dio_factory.dart';
import 'package:carzo/features/brands/data/repos/all_brands_repo.dart';
import 'package:carzo/features/car_brand/data/repos/car_brand_repo.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:carzo/features/login/data/repos/login_repo.dart';
import 'package:carzo/features/login/manager/login_cubit.dart';
import 'package:carzo/features/recommend_for_you/data/repos/all_cars_repo.dart';
import 'package:carzo/features/recommend_for_you/manager/all_cars_cubit.dart';
import 'package:carzo/features/sign_up/data/repo/sign_up_repo.dart';
import 'package:carzo/features/sign_up/manager/sign_up_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/brands/manager/all_brands_cubit.dart';
import '../../features/car_brand/manager/car_brand_cubit.dart';
import '../../features/car_details/data/repos/car_details_repo.dart';
import '../../features/car_details/manager/car_details_cubit.dart';
import '../../features/new_cars/data/repos/new_cars_repo.dart';
import '../../features/new_cars/manager/new_cars_cubit.dart';
import '../../features/used_cars/data/repos/used_cars_repo.dart';
import '../../features/used_cars/manager/used_cars_cubit.dart';
import '../../features/search/data/repos/search_repo.dart';
import '../../features/search/manager/search_cubit.dart';
import '../../features/car_showrooms/data/repos/car_showrooms_repo.dart';
import '../../features/car_showrooms/manager/car_showrooms_cubit.dart';
import '../../features/car_showrooms/manager/showroom_cars_cubit.dart';
import '../../features/service_companies/data/repos/service_companies_repo.dart';
import '../../features/service_companies/manager/service_companies_cubit.dart';
import '../../features/sell_car/data/repos/sell_car_repo.dart';
import '../../features/sell_car/manager/sell_car_cubit.dart';
import '../../features/chat/data/repos/chat_repo.dart';
import '../../features/chat/manager/chat_cubit.dart';
import '../../features/selled_cars_history/data/repos/advertisements_repo.dart';
import '../../features/selled_cars_history/manager/my_advertisements_cubit.dart';

final getIt = GetIt.instance;

Future<void> initGetIt() async {
  /// Dio & ApiService
  final dio = DioFactory.getDio();
  getIt.registerLazySingleton<ApiServices>(() => ApiServices(dio));

  /// SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  /// Login
  getIt.registerLazySingleton<LoginRepo>(() => LoginRepo(getIt()));
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt()));

  /// SignUp
  getIt.registerLazySingleton<SignUpRepo>(() => SignUpRepo(getIt()));
  getIt.registerFactory<SignUpCubit>(() => SignUpCubit(getIt()));

  /// Recommend For You & Get All Cars
  getIt.registerLazySingleton<AllCarsRepo>(() => AllCarsRepo(getIt()));
  getIt.registerFactory<AllCarsCubit>(() => AllCarsCubit(getIt()));

  /// All Brands
  getIt.registerLazySingleton<AllBrandsRepo>(() => AllBrandsRepo(getIt()));
  getIt.registerFactory<AllBrandsCubit>(() => AllBrandsCubit(getIt()));

  /// Favorite Cars
  getIt.registerLazySingleton<FavoriteCubit>(
    () => FavoriteCubit()..loadFavorites(),
  );

  /// Car Brand
  getIt.registerLazySingleton<CarBrandRepo>(() => CarBrandRepo(getIt()));
  getIt.registerFactory<CarBrandCubit>(() => CarBrandCubit(getIt()));

  /// Car Details
  getIt.registerLazySingleton<CarDetailsRepo>(() => CarDetailsRepo(getIt()));
  getIt.registerFactory<CarDetailsCubit>(() => CarDetailsCubit(getIt()));

  /// New Cars
  getIt.registerLazySingleton<NewCarsRepo>(() => NewCarsRepo(getIt()));
  getIt.registerFactory<NewCarsCubit>(() => NewCarsCubit(getIt()));

  /// Used Cars
  getIt.registerLazySingleton<UsedCarsRepo>(() => UsedCarsRepo(getIt()));
  getIt.registerFactory<UsedCarsCubit>(() => UsedCarsCubit(getIt()));

  /// Search
  getIt.registerLazySingleton<SearchRepo>(() => SearchRepo(getIt()));
  getIt.registerFactory<SearchCubit>(() => SearchCubit(getIt()));

  /// Car Showrooms
  getIt.registerLazySingleton<CarShowroomsRepo>(
    () => CarShowroomsRepo(getIt()),
  );
  getIt.registerFactory<CarShowroomsCubit>(() => CarShowroomsCubit(getIt()));
  getIt.registerFactory<ShowroomCarsCubit>(() => ShowroomCarsCubit(getIt()));

  /// Insurance / Maintenance / Rescue Companies
  getIt.registerLazySingleton<ServiceCompaniesRepo>(
    () => ServiceCompaniesRepo(getIt()),
  );
  getIt.registerFactory<ServiceCompaniesCubit>(
    () => ServiceCompaniesCubit(getIt()),
  );

  /// Sell Car
  getIt.registerLazySingleton<SellCarRepo>(() => SellCarRepo(getIt()));
  getIt.registerFactory<SellCarCubit>(() => SellCarCubit(getIt()));

  /// Help Support Chat (Gemini key from --dart-define=GEMINI_API_KEY)
  getIt.registerLazySingleton<ChatRepo>(ChatRepo.fromEnvironment);
  getIt.registerFactory<ChatCubit>(() => ChatCubit(getIt()));

  /// Selled Cars History
  getIt.registerLazySingleton<AdvertisementsRepo>(
    () => AdvertisementsRepo(getIt()),
  );
  getIt.registerFactory<MyAdvertisementsCubit>(
    () => MyAdvertisementsCubit(getIt()),
  );
}
