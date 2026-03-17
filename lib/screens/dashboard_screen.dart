import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_data.dart';
import '../models/news_article.dart';
import '../models/stock_quote.dart';
import '../models/weather_model.dart';
import '../services/dashboard_service.dart';
import '../services/service_result.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardService _dashboardService = DashboardService();

  DashboardData? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    final data = await _dashboardService.loadDashboardData();

    if (!mounted) return;

    setState(() {
      _dashboardData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardData = _dashboardData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multi-API Aggregator'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadDashboardData,
        child: const Icon(Icons.refresh),
      ),
      body: _isLoading && dashboardData == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildWeatherSection(dashboardData?.weatherResult),
                  const SizedBox(height: 12),
                  _buildNewsSection(dashboardData?.newsResult),
                  const SizedBox(height: 12),
                  _buildStocksSection(dashboardData?.stocksResult),
                ],
              ),
            ),
    );
  }

  Widget _buildWeatherSection(ServiceResult<WeatherForecast>? result) {
    final weather = result?.data;

    return _SectionCard(
      title: 'Weather',
      icon: Icons.cloud_outlined,
      fromCache: result?.fromCache ?? false,
      child: weather == null
          ? _ErrorText(message: result?.error ?? 'Дані про погоду недоступні.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weather.cityName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${weather.currentTemp.toStringAsFixed(1)} °C • ${weather.description}',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Forecast',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ...weather.items.take(3).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${DateFormat('dd.MM HH:mm').format(item.dateTime)} — ${item.temp.toStringAsFixed(1)} °C',
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNewsSection(ServiceResult<List<NewsArticle>>? result) {
    final articles = result?.data;

    return _SectionCard(
      title: 'News',
      icon: Icons.article_outlined,
      fromCache: result?.fromCache ?? false,
      child: articles == null || articles.isEmpty
          ? _ErrorText(message: result?.error ?? 'Новини недоступні.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: articles
                  .take(5)
                  .map(
                    (article) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${article.sourceName}${article.publishedAt != null ? ' • ${DateFormat('dd.MM.yyyy HH:mm').format(article.publishedAt!)}' : ''}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _buildStocksSection(ServiceResult<List<StockQuote>>? result) {
    final quotes = result?.data;

    return _SectionCard(
      title: 'Stocks',
      icon: Icons.show_chart,
      fromCache: result?.fromCache ?? false,
      child: quotes == null || quotes.isEmpty
          ? _ErrorText(message: result?.error ?? 'Котирування недоступні.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: quotes.map((quote) {
                final isPositive = quote.change >= 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          quote.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text('\$${quote.price.toStringAsFixed(2)}'),
                      const SizedBox(width: 12),
                      Text(
                        quote.changePercent,
                        style: TextStyle(
                          color: isPositive ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final bool fromCache;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    required this.fromCache,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (fromCache) ...[
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Показано кешовані дані.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String message;

  const _ErrorText({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}