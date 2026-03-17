class WeatherForecast {
  final String cityName;
  final double currentTemp;
  final String description;
  final List<ForecastItem> items;

  const WeatherForecast({
    required this.cityName,
    required this.currentTemp,
    required this.description,
    required this.items,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final city = Map<String, dynamic>.from(json['city'] ?? {});
    final rawList = List<Map<String, dynamic>>.from(json['list'] ?? []);

    final items = rawList
        .take(5)
        .map(ForecastItem.fromJson)
        .toList();

    final firstItem = rawList.isNotEmpty ? rawList.first : <String, dynamic>{};
    final mainData = Map<String, dynamic>.from(firstItem['main'] ?? {});
    final weatherList = List<Map<String, dynamic>>.from(firstItem['weather'] ?? []);
    final firstWeather =
        weatherList.isNotEmpty ? weatherList.first : <String, dynamic>{};

    return WeatherForecast(
      cityName: city['name']?.toString() ?? 'Unknown city',
      currentTemp: _toDouble(mainData['temp']),
      description: firstWeather['description']?.toString() ?? 'No description',
      items: items,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }
}

class ForecastItem {
  final DateTime dateTime;
  final double temp;

  const ForecastItem({
    required this.dateTime,
    required this.temp,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    final mainData = Map<String, dynamic>.from(json['main'] ?? {});
    final dtText = json['dt_txt']?.toString();

    DateTime parsedDate;
    if (dtText != null) {
      parsedDate = DateTime.tryParse(dtText) ?? DateTime.now();
    } else {
      final timestamp = json['dt'];
      if (timestamp is int) {
        parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
      } else {
        parsedDate = DateTime.now();
      }
    }

    return ForecastItem(
      dateTime: parsedDate,
      temp: WeatherForecast._toDouble(mainData['temp']),
    );
  }
}