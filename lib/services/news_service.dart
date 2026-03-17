import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/news_article.dart';
import 'api_client_factory.dart';
import 'api_error_handler.dart';
import 'cache_service.dart';
import 'service_result.dart';

class NewsService {
  NewsService();

  final Dio _dio = ApiClientFactory.createNewsClient();

  static const String _cacheKey = 'cached_news';

  Future<ServiceResult<List<NewsArticle>>> fetchTopHeadlines() async {
    final apiKey = dotenv.env['NEWS_API_KEY'] ?? '';

    if (apiKey.isEmpty) {
      return  ServiceResult.failure(
        'Не знайдено NEWS_API_KEY у файлі .env.',
      );
    }

    try {
      final response = await _dio.get(
        '/top-headlines',
        queryParameters: {
          'country': 'us',
          'pageSize': 5,
          'apiKey': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final json = Map<String, dynamic>.from(response.data as Map);
        final articlesRaw = List<Map<String, dynamic>>.from(json['articles'] ?? []);
        final articles = articlesRaw.map(NewsArticle.fromJson).toList();

        await CacheService.saveRawJson(_cacheKey, jsonEncode(json));

        return ServiceResult.success(articles);
      }

      return _loadFromCacheOrFail(
        'Не вдалося завантажити новини. Код: ${response.statusCode}',
      );
    } catch (error) {
      return _loadFromCacheOrFail(ApiErrorHandler.handle(error));
    }
  }

  Future<ServiceResult<List<NewsArticle>>> _loadFromCacheOrFail(
    String errorMessage,
  ) async {
    final cachedJson = await CacheService.getRawJson(_cacheKey);

    if (cachedJson != null) {
      final json = Map<String, dynamic>.from(jsonDecode(cachedJson) as Map);
      final articlesRaw = List<Map<String, dynamic>>.from(json['articles'] ?? []);
      final articles = articlesRaw.map(NewsArticle.fromJson).toList();

      return ServiceResult.success(
        articles,
        fromCache: true,
      );
    }

    return ServiceResult.failure(errorMessage);
  }
}