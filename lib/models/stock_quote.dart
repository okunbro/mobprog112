class StockQuote {
  final String symbol;
  final double price;
  final double change;
  final String changePercent;

  const StockQuote({
    required this.symbol,
    required this.price,
    required this.change,
    required this.changePercent,
  });

  factory StockQuote.fromAlphaVantageJson(Map<String, dynamic> json) {
    final quote = Map<String, dynamic>.from(json['Global Quote'] ?? {});

    return StockQuote(
      symbol: quote['01. symbol']?.toString() ?? 'N/A',
      price: _toDouble(quote['05. price']),
      change: _toDouble(quote['09. change']),
      changePercent: quote['10. change percent']?.toString() ?? '0%',
    );
  }

  factory StockQuote.fromJson(Map<String, dynamic> json) {
    return StockQuote(
      symbol: json['symbol']?.toString() ?? 'N/A',
      price: _toDouble(json['price']),
      change: _toDouble(json['change']),
      changePercent: json['changePercent']?.toString() ?? '0%',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'price': price,
      'change': change,
      'changePercent': changePercent,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }
}