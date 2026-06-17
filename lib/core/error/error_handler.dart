import 'package:dio/dio.dart';

import 'failures.dart';

class ErrorHandler {
  static Failure handle(dynamic error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return const NetworkFailure(
          'Connection timeout. Please try again.',
        );
      }

      if (error.type == DioExceptionType.connectionError) {
        return const NetworkFailure(
          'No Internet Connection. Please check your network and try again.',
        );
      }

      final statusCode = error.response?.statusCode;

      if (statusCode == 401) {
        return const UnauthorizedFailure(
          'Unauthorized access. Please login again.',
        );
      }

      if (statusCode == 500) {
        return const ServerFailure(
          'Server error. Please try again later.',
        );
      }

      return const ServerFailure(
        'Something went wrong. Please try again.',
      );
    }

    return const ServerFailure(
      'Unexpected error happened.',
    );
  }
}