import 'package:json_annotation/json_annotation.dart';

part 'new_car_model.g.dart';

/// Item of `GET Car/AllCars/New/{brandName}`.
///
/// Assumed to have the same shape as the other car lists (`Car/GetAllCars`)
/// plus an optional rating for the design's star row; the backend was
/// unreachable while this was written.
@JsonSerializable(createToJson: false)
class NewCarModel {
  final int? carId;
  final String? status;
  final String? carName;
  final int? price;
  final String? condition;
  final String? dealershipName;
  @JsonKey(fromJson: _images)
  final List<String> url;

  /// Shown next to the star; "N/A" when absent (as in the design).
  @JsonKey(readValue: _readRating, fromJson: _rating)
  final String? rating;

  const NewCarModel({
    this.carId,
    this.status,
    this.carName,
    this.price,
    this.condition,
    this.dealershipName,
    this.url = const [],
    this.rating,
  });

  factory NewCarModel.fromJson(Map<String, dynamic> json) =>
      _$NewCarModelFromJson(json);

  String? get firstImage => url.isEmpty ? null : url.first;

  static List<String> _images(Object? value) {
    if (value is! List) return const [];
    return value
        .map((item) => item is Map ? item['url'] : item)
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toList();
  }

  static Object? _readRating(Map json, String key) =>
      json['rating'] ?? json['rate'] ?? json['averageRating'];

  static String? _rating(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
