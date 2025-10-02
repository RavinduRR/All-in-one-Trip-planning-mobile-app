// import 'dart:convert';
// import 'package:allinone/Services/image_service.dart';
// import 'package:allinone/Services/location_service.dart';
// import 'package:http/http.dart' as http;

// class GeminiService {
//   static const String _apiKey = 'AIzaSyAdFQZpYSBfP5ygLpYsDZ6dANakuNtkcDM';
//   static const String _correctBaseUrl =
//       'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

//   static Future<String> generateTravelPlan({
//     required String places,
//     required String travelerType,
//     required DateTime startDate,
//     required DateTime endDate,
//     required String budgetType,
//   }) async {
//     final int duration = endDate.difference(startDate).inDays + 1;

//     // UPDATED PROMPT - removed imageUrl and geoCoord from the template
//     final String prompt =
//         '''
// Create a detailed travel itinerary for $places for $duration days for $travelerType with a $budgetType budget.give price in LKR

// RESPONSE FORMAT MUST BE VALID JSON ONLY (no other text):

// {
//   "destination": "$places",
//   "duration": "$duration days",
//   "travelerType": "$travelerType",
//   "budget": "$budgetType",
//   "summary": "Brief overview of the trip",
//   "hotels": [
//     {
//       "name": "Hotel Name",
//       "address": "Full address",
//       "price": "\$100-\$200 per night",
//       "rating": 4.5,
//       "description": "Detailed description of the hotel"
//     }
//   ],
//   "itinerary": [
//     {
//       "day": 1,
//       "date": "${startDate.toIso8601String().split('T')[0]}",
//       "theme": "Day theme",
//       "activities": [
//         {
//           "time": "09:00 AM",
//           "placeName": "Place Name",
//           "placeDetails": "Detailed description",
//           "ticketPrice": "\$10-\$20",
//           "duration": "2-3 hours",
//           "travelTimeFromPrevious": "15 minutes",
//           "bestTimeToVisit": "Morning"
//         }
//       ]
//     }
//   ],
//   "totalEstimatedCost": "\$500-\$700",
//   "travelTips": ["Tip 1", "Tip 2", "Tip 3"]
// }

// IMPORTANT: Return ONLY valid JSON, no other text or explanations.
// ''';

//     try {
//       // Get the basic itinerary from Gemini
//       final String basicItinerary = await _getBasicItineraryFromGemini(prompt);

//       // Enhance with real images and coordinates
//       final String enhancedItinerary = await _enhanceItineraryWithRealData(
//         basicItinerary,
//         place,
//       );

//       return enhancedItinerary; // RETURN STRING AS BEFORE
//     } catch (e) {
//       throw Exception('Error generating travel plan: $e');
//     }
//   }

//   static Future<String> _getBasicItineraryFromGemini(String prompt) async {
//     final Uri url = Uri.parse('$_correctBaseUrl?key=$_apiKey');

//     final Map<String, dynamic> requestBody = {
//       "contents": [
//         {
//           "parts": [
//             {"text": prompt},
//           ],
//         },
//       ],
//       "generationConfig": {
//         "temperature": 0.7,
//         "topK": 40,
//         "topP": 0.95,
//         "maxOutputTokens": 4096,
//         "responseMimeType": "application/json",
//       },
//     };

//     final response = await http.post(
//       url,
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode(requestBody),
//     );

//     if (response.statusCode == 200) {
//       final Map<String, dynamic> data = jsonDecode(response.body);

//       if (data['candidates'] != null &&
//           data['candidates'].isNotEmpty &&
//           data['candidates'][0]['content'] != null &&
//           data['candidates'][0]['content']['parts'] != null &&
//           data['candidates'][0]['content']['parts'].isNotEmpty) {
//         final String responseText =
//             data['candidates'][0]['content']['parts'][0]['text'];

//         // Clean the response
//         return responseText
//             .replaceAll('```json', '')
//             .replaceAll('```', '')
//             .trim();
//       } else {
//         throw Exception('Invalid response format from Gemini API');
//       }
//     } else {
//       throw Exception('API Error ${response.statusCode}: ${response.body}');
//     }
//   }

//   static Future<String> _enhanceItineraryWithRealData(
//     String basicItinerary,
//     String city,
//   ) async {
//     final Map<String, dynamic> itinerary = jsonDecode(basicItinerary);

//     // Enhance hotels with real data
//     if (itinerary['hotels'] != null) {
//       for (var hotel in itinerary['hotels']) {
//         hotel['imageUrl'] = await ImageService.getPlaceImage(
//           hotel['name'],
//           city: city,
//         );
//         hotel['geoCoord'] = await LocationService.getCoordinates(
//           hotel['name'],
//           city,
//         );
//       }
//     }

//     // Enhance activities with real data
//     if (itinerary['itinerary'] != null) {
//       for (var day in itinerary['itinerary']) {
//         if (day['activities'] != null) {
//           for (var activity in day['activities']) {
//             activity['imageUrl'] = await ImageService.getPlaceImage(
//               activity['placeName'],
//               city: city,
//             );
//             activity['geoCoord'] = await LocationService.getCoordinates(
//               activity['placeName'],
//               city,
//             );
//           }
//         }
//       }
//     }

//     return jsonEncode(itinerary);
//   }
// }

import 'dart:convert';
import 'package:allinone/Services/image_service.dart';
import 'package:allinone/Services/location_service.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _apiKey = 'AIzaSyAdFQZpYSBfP5ygLpYsDZ6dANakuNtkcDM';
  static const String _correctBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  static Future<String> generateTravelPlan({
    required List<String> places, // Changed from String to List<String>
    required String travelerType,
    required DateTime startDate,
    required DateTime endDate,
    required String budgetType,
  }) async {
    final int duration = endDate.difference(startDate).inDays + 1;

    // Convert list of places to a comma-separated string for the prompt
    final String placesString = places.join(", ");

    // UPDATED PROMPT - removed imageUrl and geoCoord from the template
    final String prompt =
        '''
Create a detailed travel itinerary for $placesString for $duration days for $travelerType with a $budgetType budget.give price in LKR

RESPONSE FORMAT MUST BE VALID JSON ONLY (no other text):

{
  "destination": "$placesString",
  "duration": "$duration days",
  "travelerType": "$travelerType",
  "budget": "$budgetType",
  "summary": "Brief overview of the trip",
  "hotels": [
    {
      "name": "Hotel Name",
      "address": "Full address",
      "price": "\$100-\$200 per night",
      "rating": 4.5,
      "description": "Detailed description of the hotel"
    }
  ],
  "itinerary": [
    {
      "day": 1,
      "date": "${startDate.toIso8601String().split('T')[0]}",
      "theme": "Day theme",
      "activities": [
        {
          "time": "09:00 AM",
          "placeName": "Place Name",
          "placeDetails": "Detailed description",
          "ticketPrice": "\$10-\$20",
          "duration": "2-3 hours",
          "travelTimeFromPrevious": "15 minutes",
          "bestTimeToVisit": "Morning"
        }
      ]
    }
  ],
  "totalEstimatedCost": "\$500-\$700",
  "travelTips": ["Tip 1", "Tip 2", "Tip 3"]
}

IMPORTANT: Return ONLY valid JSON, no other text or explanations.
''';

    try {
      // Get the basic itinerary from Gemini
      final String basicItinerary = await _getBasicItineraryFromGemini(prompt);

      // Enhance with real images and coordinates for each place
      final String enhancedItinerary = await _enhanceItineraryWithRealData(
        basicItinerary,
        places, // Pass the list of places
      );

      return enhancedItinerary; // RETURN STRING AS BEFORE
    } catch (e) {
      throw Exception('Error generating travel plan: $e');
    }
  }

  static Future<String> _getBasicItineraryFromGemini(String prompt) async {
    final Uri url = Uri.parse('$_correctBaseUrl?key=$_apiKey');

    final Map<String, dynamic> requestBody = {
      "contents": [
        {
          "parts": [
            {"text": prompt},
          ],
        },
      ],
      "generationConfig": {
        "temperature": 0.7,
        "topK": 40,
        "topP": 0.95,
        "maxOutputTokens": 4096,
        "responseMimeType": "application/json",
      },
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data['candidates'] != null &&
          data['candidates'].isNotEmpty &&
          data['candidates'][0]['content'] != null &&
          data['candidates'][0]['content']['parts'] != null &&
          data['candidates'][0]['content']['parts'].isNotEmpty) {
        final String responseText =
            data['candidates'][0]['content']['parts'][0]['text'];

        // Clean the response
        return responseText
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
      } else {
        throw Exception('Invalid response format from Gemini API');
      }
    } else {
      throw Exception('API Error ${response.statusCode}: ${response.body}');
    }
  }

  static Future<String> _enhanceItineraryWithRealData(
    String basicItinerary,
    List<String> places, // Changed from String to List<String>
  ) async {
    final Map<String, dynamic> itinerary = jsonDecode(basicItinerary);

    // Enhance hotels with real data
    if (itinerary['hotels'] != null) {
      for (var hotel in itinerary['hotels']) {
        // Try to get image and coordinates for each place
        for (String place in places) {
          try {
            hotel['imageUrl'] = await ImageService.getPlaceImage(
              hotel['name'],
              city: place,
            );
            hotel['geoCoord'] = await LocationService.getCoordinates(
              hotel['name'],
              place,
            );
            break; // If successful, break the loop
          } catch (e) {
            // If failed for this place, try the next one
            continue;
          }
        }
      }
    }

    // Enhance activities with real data
    if (itinerary['itinerary'] != null) {
      for (var day in itinerary['itinerary']) {
        if (day['activities'] != null) {
          for (var activity in day['activities']) {
            // Try to get image and coordinates for each place
            for (String place in places) {
              try {
                activity['imageUrl'] = await ImageService.getPlaceImage(
                  activity['placeName'],
                  city: place,
                );
                activity['geoCoord'] = await LocationService.getCoordinates(
                  activity['placeName'],
                  place,
                );
                break; // If successful, break the loop
              } catch (e) {
                // If failed for this place, try the next one
                continue;
              }
            }
          }
        }
      }
    }

    return jsonEncode(itinerary);
  }
}
