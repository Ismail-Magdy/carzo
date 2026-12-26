import 'package:carzo/core/networking/api_constants.dart';
import 'package:json_annotation/json_annotation.dart';

part 'advertisement_model.g.dart';

/// Item of `GET Advertisement/my-advertisements`
/// (`{id, carId, image: {url}, brand, model, price, contactInfo}`).
/// [_aliases] lists the API's key first, then older fallbacks.
@JsonSerializable(createToJson: false)
class AdvertisementModel {
  @JsonKey(readValue: _read, fromJson: _text)
  final String? id;

  /// The car behind the ad (`Car/Used/{carId}`); `0` on old ads.
  @JsonKey(readValue: _read, fromJson: _text)
  final String? carId;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? carName;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? brand;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? model;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? price;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? image;

  const AdvertisementModel({
    this.id,
    this.carId,
    this.carName,
    this.brand,
    this.model,
    this.price,
    this.image,
  });

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) =>
      _$AdvertisementModelFromJson(json);

  /// Whether the ad points at a car (old ads have `carId` 0).
  bool get hasCar => carId != null && carId != "0";

  /// "Geely FJ Cruiser": the car name, else brand and model.
  String get title {
    if (carName != null) return carName!;
    final parts = [brand, model].whereType<String>();
    return parts.isEmpty ? "Unknown" : parts.join(" ");
  }

  static const Map<String, List<String>> _aliases = {
    'id': ['id', 'advertisementId'],
    'carId': ['carId'],
    'carName': ['carName', 'title', 'name'],
    'brand': ['brand', 'brandName'],
    'model': ['model', 'carModel'],
    'price': ['price'],
    'image': ['image', 'images', 'url', 'imageUrl'],
  };

  static Object? _read(Map json, String key) {
    for (final candidate in _aliases[key] ?? [key]) {
      final value = json[candidate];
      if (value != null) return value;
    }
    return null;
  }

  /// Numbers or strings as text; blank values and image lists' first entry.
  static String? _text(Object? value) {
    if (value is List) value = value.isEmpty ? null : value.first;
    if (value is Map) value = value['url'] ?? value['imageUrl'];
    // The API sends whole numbers as doubles (3100000.0): show 3100000.
    if (value is double && value == value.truncateToDouble()) {
      value = value.toInt();
    }
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : ApiConstants.absoluteUrl(text);
  }
}
