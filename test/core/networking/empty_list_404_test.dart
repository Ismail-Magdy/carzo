import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/features/new_cars/data/repos/new_cars_repo.dart';
import 'package:carzo/features/selled_cars_history/data/repos/advertisements_repo.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every call fails with [statusCode] and the API's JSON error body.
class _FailingApiServices implements ApiServices {
  _FailingApiServices(this.statusCode);

  final int statusCode;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final options = RequestOptions(path: '/test');
    return Future<Never>.error(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: statusCode,
          data: {'statusCode': statusCode, 'message': 'Not found'},
        ),
      ),
    );
  }
}

void main() {
  group('the API answers 404 instead of an empty list', () {
    test('New Cars of a brand without new cars is empty', () async {
      final result = await NewCarsRepo(
        _FailingApiServices(404),
      ).getNewCars('Kia');

      expect(result.when(success: (cars) => cars, failure: (_) => null), []);
    });

    test('My Advertisements without ads is empty', () async {
      final result = await AdvertisementsRepo(
        _FailingApiServices(404),
      ).getMyAdvertisements();

      expect(result.when(success: (ads) => ads, failure: (_) => null), []);
    });

    test('other errors stay failures', () async {
      final result = await NewCarsRepo(
        _FailingApiServices(500),
      ).getNewCars('Kia');

      expect(
        result.when(success: (_) => null, failure: (e) => e.statusCode),
        500,
      );
    });
  });
}
