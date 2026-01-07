import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.coingecko.com/api/v3',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Accept': 'application/json'},
      ),
    );

    // Add logging or interceptors if needed
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
  }

  /// 1. getTopCoins(): Lấy danh sách 50 đồng coin đứng đầu từ CoinGecko.
  Future<List<dynamic>> getTopCoins({
    String vsCurrency = 'usd',
    int perPage = 50,
  }) async {
    try {
      final response = await _dio.get(
        '/coins/markets',
        queryParameters: {
          'vs_currency': vsCurrency,
          'order': 'market_cap_desc',
          'per_page': perPage,
          'page': 1,
          'sparkline': true,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 2. getCoinPrice(String id): Lấy giá thời gian thực của một đồng coin cụ thể.
  Future<Map<String, dynamic>> getCoinPrice(
    String id, {
    String vsCurrency = 'usd',
  }) async {
    try {
      final response = await _dio.get(
        '/simple/price',
        queryParameters: {
          'ids': id,
          'vs_currencies': vsCurrency,
          'include_24hr_change': true,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 3. getCoinMarketChart(String id): Lấy dữ liệu lịch sử giá để vẽ biểu đồ.
  Future<Map<String, dynamic>> getCoinMarketChart(
    String id, {
    String vsCurrency = 'usd',
    int days = 7,
  }) async {
    try {
      final response = await _dio.get(
        '/coins/$id/market_chart',
        queryParameters: {
          'vs_currency': vsCurrency,
          'days': days,
          'interval': 'daily',
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    String errorDescription = "";
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        errorDescription = "Connection timeout with API server";
        break;
      case DioExceptionType.sendTimeout:
        errorDescription = "Send timeout in connection with API server";
        break;
      case DioExceptionType.receiveTimeout:
        errorDescription = "Receive timeout in connection with API server";
        break;
      case DioExceptionType.badResponse:
        errorDescription =
            "Received invalid status code: ${error.response?.statusCode}";
        if (error.response?.statusCode == 429) {
          errorDescription =
              "Rate limit exceeded. CoinGecko free tier has limits.";
        }
        break;
      case DioExceptionType.cancel:
        errorDescription = "Request to API server was cancelled";
        break;
      case DioExceptionType.connectionError:
        errorDescription =
            "Connection to API server failed due to internet connection";
        break;
      default:
        errorDescription = "Unexpected error occurred";
    }
    return errorDescription;
  }
}
