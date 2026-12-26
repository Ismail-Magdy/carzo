import 'package:carzo/core/networking/api_constants.dart';
import 'package:json_annotation/json_annotation.dart';

part 'car_details_model.g.dart';

/// Response of `GET Car/{status}/{id}` (status is `New` or `Used`).
///
/// The car's features come nested under `specifications`; new cars carry the
/// full list, used cars a short one (fuel, transmission, color, year,
/// description, mileage). Every field is nullable and the UI shows "N/A" for
/// missing values; numbers and strings are both kept as display text.
/// [_aliases] lists the API's key first, then older fallbacks.
@JsonSerializable(createToJson: false)
class CarDetailsModel {
  @JsonKey(readValue: _read, fromJson: _int)
  final int? carId;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? carName;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? description;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? status;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? condition;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? price;

  // Car Features
  @JsonKey(readValue: _read, fromJson: _text)
  final String? brand;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? model;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? manufactureYear;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? litersPer100Km;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? drivenKilometers;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? transmissionType;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? engineCapacity;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? maxSpeed;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? fuelType;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? originCountry;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? assemblyCountry;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? horsePower;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? seatsNumber;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? acceleration;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? drivetrain;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? trunkCapacity;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? groundClearance;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? overallHeight;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? overallLength;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? totalWidth;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? color;

  // Seller (dealership, or the user for personal ads)
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerName;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerLogo;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerPhone;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerWhatsApp;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerLocation;

  @JsonKey(readValue: _read, fromJson: _images)
  final List<String> images;

  const CarDetailsModel({
    this.carId,
    this.carName,
    this.description,
    this.status,
    this.condition,
    this.price,
    this.brand,
    this.model,
    this.manufactureYear,
    this.litersPer100Km,
    this.drivenKilometers,
    this.transmissionType,
    this.engineCapacity,
    this.maxSpeed,
    this.fuelType,
    this.originCountry,
    this.assemblyCountry,
    this.horsePower,
    this.seatsNumber,
    this.acceleration,
    this.drivetrain,
    this.trunkCapacity,
    this.groundClearance,
    this.overallHeight,
    this.overallLength,
    this.totalWidth,
    this.color,
    this.sellerName,
    this.sellerLogo,
    this.sellerPhone,
    this.sellerWhatsApp,
    this.sellerLocation,
    this.images = const [],
  });

  factory CarDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$CarDetailsModelFromJson(json);

  /// Used cars show the short feature list (Six.pdf); `status` is
  /// `New` or `Used` (`condition` is availability, e.g. `Available`).
  /// Personal advertisements (`Advertisement/{id}`) have no status but
  /// carry the used-car fields.
  bool get isUsed =>
      status?.trim().toLowerCase() == 'used' ||
      (status == null && drivenKilometers != null);

  /// Candidate JSON keys per field, most likely first.
  static const Map<String, List<String>> _aliases = {
    'carId': ['id', 'carId'],
    'carName': ['carName', 'name'],
    'description': ['description'],
    'status': ['status'],
    'condition': ['condition'],
    'price': ['price', 'priceOfCar'],
    'brand': ['brandName', 'carBrand', 'brand'],
    'model': ['modelName', 'carModel', 'model'],
    'manufactureYear': ['year', 'manufactureYear', 'yearOfManufacture'],
    'litersPer100Km': ['fuelEfficiency', 'litersPer100Km'],
    'drivenKilometers': ['mileage', 'kilometers', 'drivenKilometers'],
    'transmissionType': ['transmission', 'transmissionType'],
    'engineCapacity': ['engineCapacity'],
    'maxSpeed': ['topSpeed', 'maxSpeed'],
    'fuelType': ['fuel', 'fuelType'],
    'originCountry': ['originCountry', 'countryOfOrigin'],
    'assemblyCountry': ['assemblyCountry', 'countryOfAssembly'],
    'horsePower': ['horsePower'],
    'seatsNumber': ['seats', 'seatsNumber'],
    'acceleration': ['acceleration'],
    'drivetrain': ['drivetrain'],
    'trunkCapacity': ['trunkSize', 'trunkCapacity'],
    'groundClearance': ['groundClearance'],
    'overallHeight': ['height', 'overallHeight'],
    'overallLength': ['length', 'overallLength'],
    'totalWidth': ['width', 'totalWidth'],
    'color': ['color'],
    'sellerName': ['dealershipName', 'sellerName', 'userName', 'name'],
    'sellerLogo': ['dealershipImg', 'dealershipLogo', 'pictureUrl'],
    'sellerPhone': ['phone', 'contactInfo', 'phoneNumber'],
    // The API has no separate WhatsApp number; the phone is used for both.
    'sellerWhatsApp': ['whatsApp', 'phone', 'contactInfo'],
    'sellerLocation': ['location', 'address'],
    'images': ['url', 'images', 'pictures', 'pictureUrls'],
  };

  static const Set<String> _sellerFields = {
    'sellerName',
    'sellerLogo',
    'sellerPhone',
    'sellerWhatsApp',
    'sellerLocation',
  };

  static Object? _read(Map json, String key) {
    final candidates = _aliases[key] ?? [key];
    // Seller fields: prefer a nested dealership/seller object, then the root.
    // ('name' only counts inside the nested object, never the car's name.)
    if (_sellerFields.contains(key)) {
      for (final nestedKey in const ['dealership', 'seller']) {
        final nested = json[nestedKey];
        if (nested is Map) {
          final value = _firstNonNull(nested, candidates);
          if (value != null) return value;
        }
      }
      return _firstNonNull(json, candidates.where((c) => c != 'name'));
    }
    // Features: the root first, then the nested `specifications`.
    final value = _firstNonNull(json, candidates);
    if (value != null) return value;
    final specifications = json['specifications'];
    return specifications is Map
        ? _firstNonNull(specifications, candidates)
        : null;
  }

  static Object? _firstNonNull(Map json, Iterable<String> keys) {
    for (final k in keys) {
      final value = json[k];
      if (value != null) return value;
    }
    return null;
  }

  static String? _text(Object? value) {
    if (value == null) return null;
    // The API sends whole numbers as doubles (720000.0): show 720000.
    if (value is double && value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  /// Accepts `[{"url": "..."}]` (as in the car lists) or `["..."]`.
  static List<String> _images(Object? value) {
    if (value is! List) return const [];
    return value
        .map((item) => item is Map ? item['url'] : item)
        .map(_text)
        .whereType<String>()
        .map(ApiConstants.absoluteUrl)
        .toList();
  }
}

/// Where Car Details loads from: a car, or one of the user's personal
/// advertisements (Selled Cars History). Passed as the route argument.
enum CarDetailsSource { car, advertisement }
