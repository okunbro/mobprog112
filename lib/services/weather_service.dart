import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';
import 'api_client_factory.dart';
import 'api_error_handler.dart';
import 'cache_service.dart';
import 'service_result.dart';

class WeatherService {
  WeatherService();

  final Dio _dio = ApiClientFactory.createWeatherClient();

  static const String _cacheKey = 'cached_weather';

  Future<ServiceResult<WeatherForecast>> fetchForecast({
    String city = 'Bratislava',
  }) async {
    final apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';

    if (apiKey.isEmpty) {
      return  ServiceResult.failure(
        'Не знайдено WEATHER_API_KEY у файлі .env.',
      );
    }

    try {
      
      final response = await _dio.get(
        '/forecast',
        queryParameters: {
          'q': city,
          'units': 'metric',
          'appid': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final json = Map<String, dynamic>.from(response.data as Map);
        final forecast = WeatherForecast.fromJson(json);

        await CacheService.saveRawJson(_cacheKey, jsonEncode(json));

        return ServiceResult.success(forecast);
      }

      return _loadFromCacheOrFail(
        'Не вдалося завантажити погоду. Код: ${response.statusCode}',
      );
    } catch (error) {
      return _loadFromCacheOrFail(ApiErrorHandler.handle(error));
    }
  }

  Future<ServiceResult<WeatherForecast>> _loadFromCacheOrFail(
    String errorMessage,
  ) async {
    final cachedJson = await CacheService.getRawJson(_cacheKey);

    if (cachedJson != null) {
      final json = Map<String, dynamic>.from(jsonDecode(cachedJson) as Map);
      final forecast = WeatherForecast.fromJson(json);

      return ServiceResult.success(
        forecast,
        fromCache: true,
      );
    }

    return ServiceResult.failure(errorMessage);
  }
}