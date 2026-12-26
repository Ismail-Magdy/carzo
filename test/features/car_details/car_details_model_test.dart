import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/presentation/widgets/car_features_grid.dart';
import 'package:carzo/core/widgets/seller_avatar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'car_details_test_data.dart';

void main() {
  group('CarDetailsModel.fromJson', () {
    test('parses a new car and keeps numbers as display text', () {
      final car = CarDetailsModel.fromJson(newCarJson);

      expect(car.carId, 12);
      expect(car.carName, 'Tesla Model S');
      expect(car.description, isNull);
      expect(car.price, '3211000');
      expect(car.brand, 'Tesla');
      expect(car.litersPer100Km, '12'); // 12.0 shown as a whole number
      expect(car.horsePower, '670');
      expect(car.acceleration, '3.1');
      expect(car.sellerName, 'Four Brothers');
      expect(car.sellerPhone, '+201119884000');
      expect(car.sellerLocation, startsWith('https://maps.app.goo.gl/'));
      expect(car.images, isEmpty);
      expect(car.isUsed, isFalse);
    });

    test('reads a used car from its nested specifications', () {
      final car = CarDetailsModel.fromJson(usedCarJson);

      expect(car.brand, 'Geely');
      expect(car.model, 'FJ Cruiser');
      expect(car.manufactureYear, '2024');
      expect(car.drivenKilometers, '26000');
      expect(car.transmissionType, 'Automatic');
      expect(car.fuelType, 'Petrol');
      expect(car.sellerName, 'ahmed_hany');
      expect(car.sellerPhone, '01119884000');
      expect(car.sellerWhatsApp, '01119884000');
      expect(car.description, startsWith('Geely 2024'));
      expect(car.isUsed, isTrue);
    });

    test('reads a personal ad (`Advertisement/{id}`) as a used car', () {
      final car = CarDetailsModel.fromJson({
        'url': [
          {'url': '/images/advertisementImg/1.webp'},
        ],
        'brand': 'Kia',
        'model': 'Pegas',
        'address': 'https://maps.app.goo.gl/x',
        'contactInfo': '01248522013',
        'priceOfCar': 450000,
        'yearOfManufacture': 2022,
        'kilometers': 60000,
      });

      expect(car.images, [
        'http://arabytak.runasp.net/images/advertisementImg/1.webp',
      ]);
      expect(car.price, '450000');
      expect(car.manufactureYear, '2022');
      expect(car.drivenKilometers, '60000');
      expect(car.sellerPhone, '01248522013');
      expect(car.sellerLocation, 'https://maps.app.goo.gl/x');
      expect(car.isUsed, isTrue);
    });

    test('reads seller fields from a nested dealership object', () {
      final car = CarDetailsModel.fromJson({
        'carName': 'Kia Sportage',
        'dealership': {
          'name': 'Auto Stad',
          'pictureUrl': 'https://example.com/logo.png',
          'phone': '0100',
        },
      });

      expect(car.carName, 'Kia Sportage');
      expect(car.sellerName, 'Auto Stad');
      expect(car.sellerLogo, 'https://example.com/logo.png');
      expect(car.sellerPhone, '0100');
    });

    test('does not mistake the car name for the seller name', () {
      final car = CarDetailsModel.fromJson({'name': 'Kia Sportage'});

      expect(car.carName, 'Kia Sportage');
      expect(car.sellerName, isNull);
    });

    test('accepts image lists of objects or plain strings', () {
      final objects = CarDetailsModel.fromJson({
        'url': [
          {'url': 'https://example.com/1.png'},
          {'url': null},
          {'url': 'https://example.com/2.png'},
        ],
      });
      final strings = CarDetailsModel.fromJson({
        'images': ['https://example.com/1.png', ''],
      });

      expect(objects.images, [
        'https://example.com/1.png',
        'https://example.com/2.png',
      ]);
      expect(strings.images, ['https://example.com/1.png']);
    });

    test('an empty response gives an all-null model instead of throwing', () {
      final car = CarDetailsModel.fromJson({});

      expect(car.carName, isNull);
      expect(car.images, isEmpty);
      expect(car.isUsed, isFalse);
    });
  });

  group('carFeaturesFor', () {
    test('lists the 21 new-car features in the design order', () {
      final features = carFeaturesFor(CarDetailsModel.fromJson(newCarJson));

      expect(features.map((f) => f.label), [
        'Car Brand',
        'Car Model',
        'Price',
        'Manufacture Year',
        'Liters/100 KM',
        'Transmission Type',
        'Engine Capacity',
        'Max Speed',
        'Car Fuel',
        'Origin Country',
        'Assembly Country',
        'Horses Number',
        'Seat Numbers',
        'Car Acceleration',
        'Drivetrain',
        'Trunk Capacity',
        'Ground Clearance',
        'Overall Height',
        'Overall Length',
        'Total Width',
        'Color',
      ]);
      expect(features.first.value, 'Tesla');
      expect(features.last.value, 'Red');
    });

    test('lists the short feature set for used cars', () {
      final features = carFeaturesFor(CarDetailsModel.fromJson(usedCarJson));

      expect(features.map((f) => f.label), [
        'Car Brand',
        'Car Model',
        'Price',
        'Manufacture Year',
        'Driven Kilometers',
        'Transmission Type',
        'Car Fuel',
        'Color',
      ]);
      expect(features[4].value, '26000');
    });
  });

  group('SellerAvatar.initialsOf', () {
    test('builds initials from names and usernames', () {
      expect(SellerAvatar.initialsOf('ahmed_hany'), 'AH');
      expect(SellerAvatar.initialsOf('Four Brothers'), 'FB');
      expect(SellerAvatar.initialsOf('Kia'), 'K');
      expect(SellerAvatar.initialsOf('  '), '?');
      expect(SellerAvatar.initialsOf(null), '?');
    });
  });
}
