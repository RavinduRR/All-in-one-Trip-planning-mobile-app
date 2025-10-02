import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'dart:io';

class LocationService {
  static Future<http.Client> _getHttpClient() async {
    final HttpClient client = HttpClient();
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return IOClient(client);
  }

  static Future<Map<String, double>> getCoordinates(
    String placeName,
    String city,
  ) async {
    final String query = '$placeName, $city';
    final client = await _getHttpClient();

    try {
      final response = await client.get(
        Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          return {
            'lat': double.parse(data[0]['lat']),
            'lng': double.parse(data[0]['lon']),
          };
        }
      }
    } catch (e) {
      print('Error fetching coordinates from OpenStreetMap: $e');
    } finally {
      client.close();
    }

    return {'lat': 0.0, 'lng': 0.0};
  }
}
