import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://kitsu.io/api/edge',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/vnd.api+json',
          'Content-Type': 'application/vnd.api+json',
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio dio;

  static ApiException handleError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return const ApiException('No internet connection. Please check your network and retry.');
      }

      final response = error.response;
      if (response != null) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['errors'] is List) {
          final errorsList = data['errors'] as List;
          if (errorsList.isNotEmpty && errorsList.first is Map) {
            final detail = errorsList.first['detail']?.toString();
            if (detail != null && detail.isNotEmpty) {
              return ApiException(detail);
            }
          }
        }

        if (response.statusCode == 400) {
          return const ApiException('Bad request (400): Invalid query parameters.');
        }
        if (response.statusCode == 406) {
          return const ApiException('Not Acceptable (406): Invalid Accept header format.');
        }
        return ApiException('Server error (${response.statusCode}). Please try again.');
      }
    }
    return const ApiException('An unexpected error occurred.');
  }
}
