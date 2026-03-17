import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String handle(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Час очікування з’єднання вичерпано.';
        case DioExceptionType.sendTimeout:
          return 'Час відправки запиту вичерпано.';
        case DioExceptionType.receiveTimeout:
          return 'Час отримання відповіді вичерпано.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;

          if (statusCode == 401) {
            return 'Помилка авторизації API.';
          }
          if (statusCode == 403) {
            return 'Доступ заборонено.';
          }
          if (statusCode == 404) {
            return 'Ресурс не знайдено.';
          }
          if (statusCode == 429) {
            return 'Перевищено ліміт запитів.';
          }

          return 'Сервер повернув помилку: $statusCode.';
        case DioExceptionType.cancel:
          return 'Запит було скасовано.';
        case DioExceptionType.connectionError:
          return 'Немає з’єднання з інтернетом.';
        case DioExceptionType.badCertificate:
          return 'Проблема із сертифікатом безпеки.';
        case DioExceptionType.unknown:
          return 'Невідома мережева помилка.';
      }
    }

    return 'Сталася непередбачена помилка.';
  }
}