class ApiConstants {
  static const String baseUrl = "http://arabytak.runasp.net/api/";

  static const String apiNewCars = "Car/AllCars/New/";
  static const String apiUsedCars = "Car/AllCars/Used";
  static const String apiAllCars = "Car/GetAllCars";
  static const String apiBrandCars = "Car/GetAllCars";
  static const String apiAllBrand = "Brand/Brands";
  static const String apiSearchCars = "Car/GetAllCars";
  static const String apiInsuranceCompanies = "Companies/GetAllInsurance";
  static const String apiMaintenanceCompanies = "Companies/maintenance";
  static const String apiRescueCompanies = "Companies/RescueCompany";
  static const String apiCarShowrooms = "Dealership/GetAllDealership";
  static const String apiAllShowroomCars = "Car/GetAllCars?dealershipId";
  static const String apiCarsDetails = "Car";
  static const String apiUserAdvertisements = "Advertisement/my-advertisements";
  static const String apiDeleteUserAdvertisement = "Advertisement";

  static const String apiSellNewCar = "Car/CreateNewCar";
  static const String apiSellUsedCar = "Car/CreateUsedCar";
  static const String apiSellPersonalCar = "Advertisement/create";

  static const String apiLogin = "Account/login";
  static const String apiSignup = "Account/register";

  /// Some responses link images relative to the server
  /// (`/images/...`); this makes them absolute.
  static String absoluteUrl(String url) {
    if (!url.startsWith('/')) return url;
    return '${Uri.parse(baseUrl).origin}$url';
  }
}

class ApiErrors {
  static const String badRequestError =
      "The request was invalid. Please check your input and try again.";
  static const String noContent = "No data was found.";
  static const String forbiddenError = "You don't have permission to do this.";
  static const String unauthorizedError =
      "You're not authorized. Please log in and try again.";
  static const String notFoundError =
      "We couldn't find what you were looking for.";
  static const String conflictError = "This item already exists.";
  static const String internalServerError =
      "The server ran into a problem. Please try again later.";
  static const String unknownError = "Something went wrong. Please try again.";
  static const String timeoutError =
      "The server took too long to respond. Please try again.";
  static const String defaultError = "Something went wrong. Please try again.";
  static const String serverUnreachableError =
      "Couldn't reach the server. Check your connection and try again.";
  static const String cacheError = "Couldn't load saved data.";
  static const String noInternetError =
      "No internet connection. Check your connection and try again.";
  static const String loadingMessage = "loading_message";
  static const String retryAgainMessage = "retry_again_message";
  static const String ok = "Ok";
}
