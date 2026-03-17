import 'news_article.dart';
import 'stock_quote.dart';
import 'weather_model.dart';
import '../services/service_result.dart';

class DashboardData {
  final ServiceResult<WeatherForecast> weatherResult;
  final ServiceResult<List<NewsArticle>> newsResult;
  final ServiceResult<List<StockQuote>> stocksResult;

  const DashboardData({
    required this.weatherResult,
    required this.newsResult,
    required this.stocksResult,
  });
}