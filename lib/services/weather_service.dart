import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // 1. API CONFIGURATION
  static const String _apiKey =
      '9466dd5761a549599c023740261703'; // Replace with valid WeatherAPI key
  static const String _baseUrl = 'http://api.weatherapi.com/v1/current.json';

  Future<WeatherModel> getWeather(double lat, double lon) async {
    // Added &lang=id to get Indonesian mapping out of the box where possible
    final url = Uri.parse('$_baseUrl?key=$_apiKey&q=$lat,$lon&aqi=yes&lang=id');

    try {
      if (kDebugMode) {
        print('=== WEATHERAPI.COM REQUEST ===');
        print('URL: $url');
      }

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw Exception('Weather API Connection Timeout'),
          );

      // 1. API CONFIGURATION: Print Status Code and Body
      if (kDebugMode) {
        print('STATUS CODE: ${response.statusCode}');
        print('RAW JSON RESPONSE: ${response.body}');
        print('=============================');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        print("API Key might be invalid or unauthorized.");
        throw Exception('API_KEY_ERROR');
      } else {
        throw Exception('Failed to fetch weather data: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('WeatherService Error: $e');
      }
      rethrow;
    }
  }
}
