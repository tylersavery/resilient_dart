import 'dart:io';
import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({required this.message, this.statusCode, this.data});

  factory ApiException.fromDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(message: 'Connection timed out');

      case DioExceptionType.receiveTimeout:
        return ApiException(message: 'Receive timeout');

      case DioExceptionType.badResponse:
        return ApiException(
          message: e.response?.statusMessage ?? 'Bad response',
          statusCode: e.response?.statusCode,
          data: e.response?.data,
        );

      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          return ApiException(message: 'Could not connect to server');
        }
        return ApiException(message: e.message ?? 'Connection error');

      default:
        return ApiException(message: e.message ?? 'Unexpected error');
    }
  }

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message, data: $data)';
}
