import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:weather_cts_app/widget/secret.dart';

class WeatherProvider extends ChangeNotifier {
  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get weatherData => _weatherData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final String apiUrl = API_URL;
  final String apiKey = API_KEY;

  Future<void> fetchWeather(String city) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$apiUrl?q=$city&APPID=$apiKey&units=metric'),
      );

      if (response.statusCode != 200) {
        throw Exception("Failed to load weather: ${response.statusCode}");
      }

      final data = jsonDecode(response.body);

      if (data['cod'] != 200 && data['cod'] != "200") {
        throw Exception(data['message'] ?? "Unknown error");
      }

      _weatherData = data;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
