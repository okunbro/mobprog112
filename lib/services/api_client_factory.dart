import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class ApiClientFactory {
  static Dio createWeatherClient() {
    return _createClient(
      baseUrl: 'https://api.openweathermap.org/data/2.5',
      apiName: 'weather',
      maxRequests: 5,
      window: const Duration(seconds: 10),
    );
  }

  static Dio createNewsClient() {
    return _createClient(
      baseUrl: 'https://newsapi.org/v2',
      apiName: 'news',
      maxRequests: 5,
      window: const Duration(seconds: 10),
    );
  }

  static Dio createStocksClient() {
    return _createClient(
      baseUrl: 'https://www.alphavantage.co',
      apiName: 'stocks',
      maxRequests: 2,
      window: const Duration(seconds: 15),
    );
  }

  static Dio _createClient({
    required String baseUrl,
    required String apiName,
    required int maxRequests,
    required Duration window,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    dio.interceptors.add(
      RateLimitInterceptor(
        apiName: apiName,
        maxRequests: maxRequests,
        window: window,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
        ),
      );
    }

    return dio;
  }
}

class RateLimitInterceptor extends Interceptor {
  final String apiName;
  final int maxRequests;
  final Duration window;

  static final Map<String, Queue<DateTime>> _requestTimes = {};
  static final Map<String, Future<void>> _queues = {};

  RateLimitInterceptor({
    required this.apiName,
    required this.maxRequests,
    required this.window,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final previousTask = _queues[apiName] ?? Future.value();

    final currentTask = previousTask.then((_) async {
      final queue = _requestTimes.putIfAbsent(apiName, Queue<DateTime>.new);

      while (queue.isNotEmpty &&
          DateTime.now().difference(queue.first) >= window) {
        queue.removeFirst();
      }

      if (queue.length >= maxRequests) {
        final waitTime = window - DateTime.now().difference(queue.first);
        if (waitTime.inMilliseconds > 0) {
          await Future.delayed(waitTime);
        }

        while (queue.isNotEmpty &&
            DateTime.now().difference(queue.first) >= window) {
          queue.removeFirst();
        }
      }

      queue.add(DateTime.now());
    });

    _queues[apiName] = currentTask;
    await currentTask;
    handler.next(options);
  }
}