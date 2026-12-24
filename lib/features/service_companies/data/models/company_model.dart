import 'package:json_annotation/json_annotation.dart';

part 'company_model.g.dart';

/// Item of the Insurance, Maintenance and Rescue company lists.
///
/// NOTE: the backend was unreachable while this was written, so the keys are
/// inferred from the design (Three.pdf: logo, name, description, Hotline or
/// Phone Number, WhatsApp, Location). Each field accepts a few likely key
/// names (see [_aliases]); trim them to the real keys once known.
@JsonSerializable(createToJson: false)
class CompanyModel {
  @JsonKey(readValue: _read, fromJson: _text)
  final String? id;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? name;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? logo;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? description;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? hotline;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? phone;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? whatsApp;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? location;

  const CompanyModel({
    this.id,
    this.name,
    this.logo,
    this.description,
    this.hotline,
    this.phone,
    this.whatsApp,
    this.location,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) =>
      _$CompanyModelFromJson(json);

  /// Number for the call button: the hotline, else the phone.
  String? get callNumber => hotline ?? phone;

  /// WhatsApp number, falling back to the phone number.
  String? get whatsAppNumber => whatsApp ?? phone;

  static const Map<String, List<String>> _aliases = {
    'id': ['id', 'companyId'],
    'name': ['name', 'companyName'],
    'logo': ['logo', 'logoUrl', 'image', 'imageUrl', 'url', 'photo'],
    'description': ['description', 'desc', 'about', 'details'],
    'hotline': ['hotline', 'hotLine', 'hotlineNumber'],
    'phone': ['phone', 'phoneNumber', 'mobile'],
    'whatsApp': ['whatsApp', 'whatsapp', 'whatsAppNumber', 'whatsappNumber'],
    'location': ['location', 'locationUrl', 'address', 'mapUrl', 'map'],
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
