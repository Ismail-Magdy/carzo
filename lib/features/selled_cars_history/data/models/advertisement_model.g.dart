// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advertisement_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdvertisementModel _$AdvertisementModelFromJson(Map<String, dynamic> json) =>
    AdvertisementModel(
      id: AdvertisementModel._text(AdvertisementModel._read(json, 'id')),
      carId: AdvertisementModel._text(AdvertisementModel._read(json, 'carId')),
      carName: AdvertisementModel._text(
        AdvertisementModel._read(json, 'carName'),
      ),
      brand: AdvertisementModel._text(AdvertisementModel._read(json, 'brand')),
      model: AdvertisementModel._text(AdvertisementModel._read(json, 'model')),
      price: AdvertisementModel._text(AdvertisementModel._read(json, 'price')),
      image: AdvertisementModel._text(AdvertisementModel._read(json, 'image')),
    );
