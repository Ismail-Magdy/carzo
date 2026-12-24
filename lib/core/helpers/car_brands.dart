/// Brands with a bundled logo in `assets/images/brands/`, in the order the
/// filter chips show them (most popular first, as in the design).
///
/// Names match the backend's brand names (the Home brands row already
/// queries `Car/GetAllCars/{brandName}` with them).
class CarBrands {
  CarBrands._();

  static const String all = "ALL";

  static const List<String> names = [
    "BMW",
    "Mercedes-Benz",
    "Audi",
    "Kia",
    "Toyota",
    "Hyundai",
    "Nissan",
    "Chevrolet",
    "Peugeot",
    "Renault",
    "MG",
    "Chery",
    "Jeep",
    "Mitsubishi",
    "Suzuki",
    "Mazda",
    "Ford",
    "Opel",
    "Citroën",
    "Volvo",
    "Tesla",
    "BYD",
    "Geely",
    "Haval",
    "Cupra",
    "Porsche",
    "Land Rover",
    "Range Rover",
    "Jaguar",
    "Lexus",
    "Infiniti",
    "Cadillac",
    "Alfa Romeo",
    "Mini",
    "DS",
    "BAIC",
    "JAC",
    "Proton",
    "Daewoo",
    "Avatr",
    "Hummer",
    "Land-Cruiser",
  ];

  /// Logo asset for [brand]; [all] uses the generic "all cars" logo.
  static String logoAsset(String brand) => brand == all
      ? "assets/images/brands/all-cars.png"
      : "assets/images/brands/$brand.png";

  /// Short chip label, e.g. `Mercedes-Benz` → `Mercedes`.
  static String label(String brand) =>
      brand == "Mercedes-Benz" ? "Mercedes" : brand;
}
