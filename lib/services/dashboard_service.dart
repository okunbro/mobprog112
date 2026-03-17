import '../models/dashboard_data.dart';
import '../models/news_article.dart';
import '../models/stock_quote.dart';
import '../models/weather_model.dart';
import 'news_service.dart';
import 'service_result.dart';
import 'stocks_service.dart';
import 'weather_service.dart';

class DashboardService {
  DashboardService();

  final WeatherService _weatherService = WeatherService();
  final NewsService _newsService = NewsService();
  final StocksService _stocksService = StocksService();

  Future<DashboardData> loadDashboardData() async {
    final results = await Future.wait<Object>([
      _weatherService.fetchForecast(),
      _newsService.fetchTopHeadlines(),
      _stocksService.fetchWatchlistQuotes(),
    ]);

    return DashboardData(
      weatherResult: results[0] as ServiceResult<WeatherForecast>,
      newsResult: results[1] as ServiceResult<List<NewsArticle>>,
      stocksResult: results[2] as ServiceResult<List<StockQuote>>,
    );
  }
}