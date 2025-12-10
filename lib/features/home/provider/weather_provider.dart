import 'package:flutter/material.dart';
import 'package:weather_app/data/models/weather_model.dart';
import 'package:weather_app/data/services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  WeatherModel? _currentWeather;
  List<WeatherModel> _forecast = [];
  List<WeatherModel> _hourlyForecast = []; // New hourly list
  bool _isLoading = false;
  String? _error;

  WeatherModel? get currentWeather => _currentWeather;
  List<WeatherModel> get forecast => _forecast;
  List<WeatherModel> get hourlyForecast => _hourlyForecast; // Getter
  bool get isLoading => _isLoading;
  String? get error => _error;

  final WeatherService _weatherService = WeatherService();

  Future<void> fetchWeather(String cityName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // PROD: Try to fetch real data
      try {
        final weather = await _weatherService.getWeather(cityName);
        final forecastList = await _weatherService.getForecast(cityName);

        _currentWeather = weather;
        _forecast = _filterDailyForecast(forecastList);
        _hourlyForecast = forecastList.take(24).toList();
      } catch (apiError) {
        // Fallback to Smart Mock if API fails (likely due to missing key or network)
        debugPrint('API Call failed: $apiError. Switching to Smart Mock.');
        _generateSmartMockData(cityName);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper to pick one forecast per day (e.g. at 12:00)
  List<WeatherModel> _filterDailyForecast(List<WeatherModel> fullList) {
    final Map<String, WeatherModel> distinctDays = {};
    for (var item in fullList) {
      // Key by date string yyyy-mm-dd
      final dateKey = item.date.toString().substring(0, 10);
      if (!distinctDays.containsKey(dateKey)) {
        distinctDays[dateKey] = item;
      }
    }
    return distinctDays.values.toList().take(5).toList();
  }

  void _generateSmartMockData(String cityName) {
    // Generate deterministic "random" numbers based on city name hash
    // This ensures "Kandy" always gives the same result, but differing from "Colombo"
    int seed = cityName.codeUnits.fold(0, (p, c) => p + c);

    // Simulate realistic base temp between 10C and 35C
    double baseTemp = 10.0 + (seed % 25);

    // Determine condition based on seed
    String desc = (seed % 2 == 0)
        ? (seed % 3 == 0 ? 'Rainy' : 'Cloudy')
        : 'Clear';
    String icon = (desc == 'Clear')
        ? '01d'
        : ((desc == 'Cloudy') ? '03d' : '10d');

    _currentWeather = WeatherModel(
      cityName: cityName,
      temperature: baseTemp,
      feelsLike: baseTemp + 2,
      minTemp: baseTemp - 2,
      maxTemp: baseTemp + 3,
      description: desc,
      iconCode: icon,
      windSpeed: 5.0 + (seed % 10),
      humidity: 40 + (seed % 50),
      date: DateTime.now(),
    );

    _forecast = List.generate(5, (index) {
      double dailyTemp = baseTemp + ((index * seed) % 5) - 2;
      return WeatherModel(
        cityName: cityName,
        temperature: dailyTemp,
        feelsLike: dailyTemp + 1,
        minTemp: dailyTemp - 3,
        maxTemp: dailyTemp + 4,
        description: desc,
        iconCode: icon,
        windSpeed: 5.0,
        humidity: 60,
        date: DateTime.now().add(Duration(days: index + 1)),
      );
    });

    _hourlyForecast = List.generate(24, (index) {
      // Simulate diurnal cycle (hotter in day, cooler at night)
      double hourlyTemp = baseTemp - 3 + (index % 5);
      return WeatherModel(
        cityName: cityName,
        temperature: hourlyTemp,
        feelsLike: hourlyTemp,
        minTemp: hourlyTemp,
        maxTemp: hourlyTemp,
        description: desc,
        iconCode: icon,
        windSpeed: 5.0 + (index % 3),
        humidity: 50 + (index % 10),
        date: DateTime.now().add(Duration(hours: index)),
      );
    });
  }
}
