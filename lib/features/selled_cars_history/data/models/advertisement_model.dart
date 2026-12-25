import 'package:json_annotation/json_annotation.dart';

part 'advertisement_model.g.dart';

/// Item of `GET Advertisement/my-advertisements`.
///
/// NOTE: the backend was unreachable while this was written, so the keys are
/// inferred from the design (Six.pdf: photo, name, price) and the Sell
/// Personal Car form. Each field accepts a few likely key names (see
/// [_aliases]); trim them to the real keys once known.
@JsonSerializable(createToJson: false)
class AdvertisementModel {
  @JsonKey(readValue: _read, fromJson: _text)
  final String? id;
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
    this.carName,
    this.brand,
    this.model,
    this.price,
    this.image,
  });

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) =>
      _$AdvertisementModelFromJson(json);

  /// "Geely FJ Cruiser": the car name, else brand and model.
  String get title {
    if (carName != null) return carName!;
    final parts = [brand, model].whereType<String>();
    return parts.isEmpty ? "Unknown" : parts.join(" ");
  }

  static const Map<String, List<String>> _aliases = {
    'id': ['advertisementId', 'id', 'adId', 'carId'],
    'carName': ['carName', 'title', 'name'],
    'brand': ['brand', 'brandName'],
    'model': ['model', 'carModel'],
    'price': ['price'],
    'image': ['images', 'url', 'imageUrls', 'image', 'imageUrl', 'photos'],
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
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
