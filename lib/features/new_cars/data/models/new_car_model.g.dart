// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'new_car_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NewCarModel _$NewCarModelFromJson(Map<String, dynamic> json) => NewCarModel(
  carId: (json['carId'] as num?)?.toInt(),
  status: json['status'] as String?,
  carName: json['carName'] as String?,
  price: (json['price'] as num?)?.toInt(),
  condition: json['condition'] as String?,
  dealershipName: json['dealershipName'] as String?,
  url: json['url'] == null ? const [] : NewCarModel._images(json['url']),
  rating: NewCarModel._rating(NewCarModel._readRating(json, 'rating')),
);
