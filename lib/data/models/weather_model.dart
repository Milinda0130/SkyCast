class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String iconCode;
  final double windSpeed;
  final int humidity;
  final DateTime date;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.iconCode,
    required this.windSpeed,
    required this.humidity,
    required this.date,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // Handle both current weather (root level name) and forecast (no root name, date in dt)
    // This is a simplified parser, might need adjustment based on specific API response structure for lists

    final main = json['main'] ?? {};
    final weather = (json['weather'] as List?)?.isNotEmpty == true
        ? json['weather'][0]
        : {};
    final wind = json['wind'] ?? {};

    return WeatherModel(
      cityName: json['name'] ?? '',
      temperature: (main['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (main['feels_like'] as num?)?.toDouble() ?? 0.0,
      minTemp: (main['temp_min'] as num?)?.toDouble() ?? 0.0,
      maxTemp: (main['temp_max'] as num?)?.toDouble() ?? 0.0,
      description: weather['description'] ?? '',
      iconCode: weather['icon'] ?? '',
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      date: json['dt'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000)
          : DateTime.now(),
    );
  }
}
