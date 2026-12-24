// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'used_car_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UsedCarModel _$UsedCarModelFromJson(Map<String, dynamic> json) => UsedCarModel(
  carId: (json['carId'] as num?)?.toInt(),
  status: json['status'] as String?,
  carName: json['carName'] as String?,
  price: (json['price'] as num?)?.toInt(),
  condition: json['condition'] as String?,
  dealershipName: json['dealershipName'] as String?,
  url: json['url'] == null ? const [] : UsedCarModel._images(json['url']),
  rating: UsedCarModel._rating(UsedCarModel._readRating(json, 'rating')),
);
