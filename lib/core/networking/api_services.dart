import 'package:carzo/core/networking/api_constants.dart';
import 'package:carzo/features/brands/data/models/all_brands_model.dart';
import 'package:carzo/features/login/data/models/login_request_model.dart';
import 'package:carzo/features/login/data/models/login_response_model.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:carzo/features/sign_up/data/models/sign_up_request_model.dart';
import 'package:carzo/features/sign_up/data/models/sign_up_response_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/car_brand/data/models/car_brand_model.dart';
import '../../features/car_details/data/models/car_details_model.dart';
import '../../features/car_showrooms/data/models/showroom_model.dart';
import '../../features/new_cars/data/models/new_car_model.dart';
import '../../features/service_companies/data/models/company_model.dart';
import '../../features/selled_cars_history/data/models/advertisement_model.dart';
import '../../features/used_cars/data/models/used_car_model.dart';

part 'api_services.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ApiServices {
  factory ApiServices(Dio dio, {String? baseUrl}) = _ApiServices;

  /// Login User
  @POST(ApiConstants.apiLogin)
  Future<LoginResponseModel> login(@Body() LoginRequestModel loginRequestModel);

  /// SignUp User
  @POST(ApiConstants.apiSignup)
  Future<SignUpResponseModel> signUp(
    @Body() SignUpRequestModel signUpRequestModel,
  );

  /// Get All Cars
  @GET(ApiConstants.apiAllCars)
  Future<List<AllCarsModel>> getAllCars();

  /// Get All Brands
  @GET(ApiConstants.apiAllBrand)
  Future<List<AllBrandsModel>> getAllBrands();

  // Get All Cars By Brand
  @GET("${ApiConstants.apiBrandCars}/{brandName}")
  Future<List<CarBrandModel>> getCarsByBrand(
    @Path("brandName") String brandName,
  );

  /// Get Car Details
  @GET("${ApiConstants.apiCarsDetails}/{status}/{id}")
  Future<CarDetailsModel> getCarDetails(
    @Path("status") String status,
    @Path("id") String carId,
  );

  /// Get New Cars (an empty brand name returns every brand)
  @GET("${ApiConstants.apiNewCars}{brandName}")
  Future<List<NewCarModel>> getNewCars(@Path("brandName") String brandName);

  /// Get Used Cars
  @GET(ApiConstants.apiUsedCars)
  Future<List<UsedCarModel>> getUsedCars();

  /// Get Car Showrooms
  @GET(ApiConstants.apiCarShowrooms)
  Future<List<ShowroomModel>> getShowrooms();

  /// Get the cars of one showroom
  @GET(ApiConstants.apiAllCars)
  Future<List<AllCarsModel>> getShowroomCars(
    @Query("dealershipId") String dealershipId,
  );

  /// Get Insurance Companies
  @GET(ApiConstants.apiInsuranceCompanies)
  Future<List<CompanyModel>> getInsuranceCompanies();

  /// Get Maintenance Companies
  @GET(ApiConstants.apiMaintenanceCompanies)
  Future<List<CompanyModel>> getMaintenanceCompanies();

  /// Get Rescue Companies
  @GET(ApiConstants.apiRescueCompanies)
  Future<List<CompanyModel>> getRescueCompanies();

  /// Sell a personal car (multipart: text fields and the photos)
  @POST(ApiConstants.apiSellPersonalCar)
  @MultiPart()
  Future<void> sellPersonalCar(@Body() FormData formData);

  /// The logged-in user's advertisements
  @GET(ApiConstants.apiUserAdvertisements)
  Future<List<AdvertisementModel>> getMyAdvertisements();

  /// One advertisement, for its Car Details page
  @GET("${ApiConstants.apiDeleteUserAdvertisement}/{id}")
  Future<CarDetailsModel> getAdvertisementDetails(@Path("id") String id);

  /// Delete an advertisement
  @DELETE("${ApiConstants.apiDeleteUserAdvertisement}/{id}")
  Future<void> deleteAdvertisement(@Path("id") String id);
}
