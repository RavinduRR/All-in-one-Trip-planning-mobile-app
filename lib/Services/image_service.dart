import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'dart:io';

class ImageService {
  static const String _unsplashAccessKey =
      'Fk5mOqa8rw_uMQOZuJS604kndueYxIlsL8i2tjTQa-w';

  static Future<http.Client> _getHttpClient() async {
    final HttpClient client = HttpClient();
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return IOClient(client);
  }

  static Future<String> getPlaceImage(
    String placeName, {
    String city = '',
  }) async {
    final String query = city.isNotEmpty ? '$placeName $city' : placeName;
    final client = await _getHttpClient();

    try {
      final response = await client.get(
        Uri.parse(
          'https://api.unsplash.com/search/photos?query=$query&per_page=1&client_id=$_unsplashAccessKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0]['urls']['regular'];
        }
      }
    } catch (e) {
      print('Error fetching image from Unsplash: $e');
    } finally {
      client.close();
    }

    return 'https://via.placeholder.com/400x300/4F46E5/FFFFFF?text=${Uri.encodeComponent(placeName)}';
  }
}
