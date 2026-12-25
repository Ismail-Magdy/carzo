import 'package:carzo/core/networking/api_constants.dart';
import 'package:carzo/core/networking/api_error_handler.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dioError(DioExceptionType type, {int? statusCode, Object? data}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response(requestOptions: options, statusCode: statusCode, data: data),
  );
}

void main() {
  group('ErrorHandler.handle', () {
    test('maps every DioExceptionType without throwing', () {
      for (final type in DioExceptionType.values) {
        expect(
          () => ErrorHandler.handle(_dioError(type)),
          returnsNormally,
          reason: '$type should be handled',
        );
      }
    });

    test('maps transformTimeout to a timeout error', () {
      final model = ErrorHandler.handle(
        _dioError(DioExceptionType.transformTimeout),
      ).apiErrorModel;

      expect(model.message, ApiErrors.timeoutError);
      expect(model.statusCode, ResponseCode.receiveTimeout);
    });

    test('maps connectionError to no internet', () {
      final model = ErrorHandler.handle(
        _dioError(DioExceptionType.connectionError),
      ).apiErrorModel;

      expect(model.message, ApiErrors.noInternetError);
    });

    test('maps a bad response without a JSON body by status code', () {
      final model = ErrorHandler.handle(
        _dioError(DioExceptionType.badResponse, statusCode: 404, data: 'x'),
      ).apiErrorModel;

      expect(model.message, ApiErrors.notFoundError);
    });

    test('maps a non-Dio error to the default error', () {
      final model = ErrorHandler.handle(Exception('boom')).apiErrorModel;

      expect(model.message, ApiErrors.defaultError);
    });

    test('maps a redirect (e.g. an ISP page) to server unreachable', () {
      final model = ErrorHandler.handle(
        _dioError(DioExceptionType.badResponse, statusCode: 307, data: ''),
      ).apiErrorModel;

      expect(model.message, ApiErrors.serverUnreachableError);
      expect(model.statusCode, ResponseCode.serverUnreachable);
    });

    test('messages are readable sentences, not keys', () {
      final model = ErrorHandler.handle(Exception('boom')).apiErrorModel;

      expect(model.message, 'Something went wrong. Please try again.');
    });
  });
}
