import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class WeatherService {
  static const String _apiKey = String.fromEnvironment('OPENWEATHER_API_KEY');

  /// Get city name from GPS coordinates
  Future<String> getCityFromLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'Cairo';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return 'Cairo';
      }
      if (permission == LocationPermission.deniedForever) return 'Cairo';

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        return placemarks.first.locality ??
            placemarks.first.administrativeArea ??
            'Cairo';
      }
      return 'Cairo';
    } catch (_) {
      return 'Cairo';
    }
  }

  Future<WeatherModel?> getWeather([String? city]) async {
    try {
      final cityName = city ?? await getCityFromLocation();
      final url =
          "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$_apiKey&units=metric";
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return WeatherModel.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<ForecastModel>> getForecast([String? city]) async {
    try {
      final cityName = city ?? await getCityFromLocation();
      final url =
          "https://api.openweathermap.org/data/2.5/forecast?q=$cityName&appid=$_apiKey&units=metric";
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body)['list'];
        return list.map((item) => ForecastModel.fromJson(item)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
