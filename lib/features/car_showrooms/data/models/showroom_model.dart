import 'package:json_annotation/json_annotation.dart';

part 'showroom_model.g.dart';

/// Item of `GET Dealership/GetAllDealership`.
///
/// The API sends `pictureUrl`, `phone1..3`, `whatsApp1`, `branch1..3`
/// (map links) and `facebook`; [_aliases] lists those first.
@JsonSerializable(createToJson: false)
class ShowroomModel {
  @JsonKey(readValue: _read, fromJson: _text)
  final String? id;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? name;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? logo;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? phone;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? whatsApp;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? location;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? facebook;

  const ShowroomModel({
    this.id,
    this.name,
    this.logo,
    this.phone,
    this.whatsApp,
    this.location,
    this.facebook,
  });

  factory ShowroomModel.fromJson(Map<String, dynamic> json) =>
      _$ShowroomModelFromJson(json);

  /// WhatsApp number, falling back to the phone number.
  String? get whatsAppNumber => whatsApp ?? phone;

  static const Map<String, List<String>> _aliases = {
    'id': ['id', 'dealershipId'],
    'name': ['name', 'dealershipName'],
    'logo': ['pictureUrl', 'logo'],
    'phone': ['phone1', 'phone2', 'phone3', 'phone'],
    'whatsApp': ['whatsApp1', 'whatsApp', 'phone1'],
    'location': ['branch1', 'branch2', 'branch3', 'location'],
    'facebook': ['facebook'],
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
    if (value is Map) value = value['url'];
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
