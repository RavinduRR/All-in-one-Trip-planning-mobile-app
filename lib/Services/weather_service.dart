// services/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherService {
  // Replace with your actual OpenWeatherMap API key
  static const String apiKey = 'cb1b8e01b6e3e7bfe79d44bb38c9b179';
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  static Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      // Get current position
      final position = await _getCurrentLocation();

      // Fetch weather data from OpenWeatherMap
      final response = await http.get(
        Uri.parse(
          '$baseUrl/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric',
        ),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback to mock data if API fails (for development)
      return _getMockWeatherData();
    }
  }

  // Mock data for development or when API fails
  static Map<String, dynamic> _getMockWeatherData() {
    return {
      'name': 'Dambulla',
      'sys': {'country': 'LK'},
      'main': {'temp': 20.0},
      'weather': [
        {'main': 'Clear', 'description': 'clear sky'},
      ],
    };
  }

  static Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    // Get current position
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
  }

  static String getTimeZoneOffset() {
    final now = DateTime.now();
    final timeZoneOffset = now.timeZoneOffset;
    final hours = timeZoneOffset.inHours;
    final minutes = timeZoneOffset.inMinutes.remainder(60).abs();

    return 'GMT${hours >= 0 ? '+' : '-'}${hours.abs().toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }
}
