import 'dart:convert';

import 'package:carzo/core/di/dependency_injection.dart';
import 'package:carzo/features/favorite/data/models/favorite_car_model.dart';
import 'package:carzo/features/favorite/manager/favorite_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final savedCar = FavoriteCarModel(
    carId: 7,
    status: 'Available',
    carName: 'Kia Sportage',
    price: 1500000,
    condition: 'New',
    dealershipName: 'Carzo Motors',
    url: [Url(url: 'https://example.com/car.png')],
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() async {
    await getIt.reset();
  });

  test('favorites saved in a previous session are restored on start', () async {
    SharedPreferences.setMockInitialValues({
      FavoriteCubit.favoriteKey: json.encode([savedCar.toJson()]),
    });

    await initGetIt();
    final favorites = getIt<FavoriteCubit>().state;

    expect(favorites, hasLength(1));
    expect(favorites.single.carId, 7);
    expect(favorites.single.condition, 'New');
  });

  test('starts empty when nothing is saved', () async {
    SharedPreferences.setMockInitialValues({});

    await initGetIt();

    expect(getIt<FavoriteCubit>().state, isEmpty);
  });

  test('a toggled favorite survives into a new cubit', () async {
    SharedPreferences.setMockInitialValues({});
    await initGetIt();

    getIt<FavoriteCubit>().toggleFavorite(savedCar);
    await pumpEventQueue();

    final reloaded = FavoriteCubit()..loadFavorites();
    expect(reloaded.isFavorite(7), isTrue);
  });
}
