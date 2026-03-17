import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/stock_quote.dart';
import 'api_client_factory.dart';
import 'api_error_handler.dart';
import 'cache_service.dart';
import 'service_result.dart';

class StocksService {
  StocksService();

  final Dio _dio = ApiClientFactory.createStocksClient();

  static const String _cacheKey = 'cached_stocks';
  static const String _watchlistKey = 'stocks_watchlist';

  static const List<String> _defaultWatchlist = [
    'AAPL',
    'MSFT',
  ];

  Future<List<String>> getWatchlist() async {
    final saved = await CacheService.getStringList(_watchlistKey);
    if (saved.isEmpty) {
      await CacheService.saveStringList(_watchlistKey, _defaultWatchlist);
      return _defaultWatchlist;
    }
    return saved;
  }

  Future<void> saveWatchlist(List<String> symbols) async {
    await CacheService.saveStringList(_watchlistKey, symbols);
  }

  Future<ServiceResult<List<StockQuote>>> fetchWatchlistQuotes() async {
    final apiKey = dotenv.env['STOCKS_API_KEY'] ?? '';

    if (apiKey.isEmpty) {
      return  ServiceResult.failure(
        'Не знайдено STOCKS_API_KEY у файлі .env.',
      );
    }

    try {
      final symbols = await getWatchlist();
      final quotes = <StockQuote>[];

      for (final symbol in symbols) {
        final response = await _dio.get(
          '/query',
          queryParameters: {
            'function': 'GLOBAL_QUOTE',
            'symbol': symbol,
            'apikey': apiKey,
          },
        );

        if (response.statusCode == 200) {
          final json = Map<String, dynamic>.from(response.data as Map);

          if (json.containsKey('Note') || json.containsKey('Information')) {
            continue;
          }

          final quote = StockQuote.fromAlphaVantageJson(json);
          if (quote.symbol != 'N/A') {
            quotes.add(quote);
          }
        }
      }

      if (quotes.isNotEmpty) {
        final cachedQuotes = quotes.map((quote) => quote.toJson()).toList();
        await CacheService.saveRawJson(_cacheKey, jsonEncode(cachedQuotes));
        return ServiceResult.success(quotes);
      }

      return _loadFromCacheOrFail(
        'Не вдалося завантажити котирування акцій.',
      );
    } catch (error) {
      return _loadFromCacheOrFail(ApiErrorHandler.handle(error));
    }
  }

  Future<ServiceResult<List<StockQuote>>> _loadFromCacheOrFail(
    String errorMessage,
  ) async {
    final cachedJson = await CacheService.getRawJson(_cacheKey);

    if (cachedJson != null) {
      final decoded = List<Map<String, dynamic>>.from(
        jsonDecode(cachedJson) as List,
      );

      final quotes = decoded.map(StockQuote.fromJson).toList();

      return ServiceResult.success(
        quotes,
        fromCache: true,
      );
    }

    return ServiceResult.failure(errorMessage);
  }
}