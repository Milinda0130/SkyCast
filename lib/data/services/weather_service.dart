import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_app/core/constants/api_constants.dart';
import 'package:weather_app/data/models/weather_model.dart';

class WeatherService {
  Future<WeatherModel> getWeather(String cityName) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/weather?q=$cityName&appid=${ApiConstants.apiKey}&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<List<WeatherModel>> getForecast(String cityName) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/forecast?q=$cityName&appid=${ApiConstants.apiKey}&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> list = data['list'];
      return list.map((item) {
        // Inject city name into each item as it's not in the list items usually
        item['name'] = cityName;
        return WeatherModel.fromJson(item);
      }).toList();
    } else {
      throw Exception('Failed to load forecast data');
    }
  }
}
