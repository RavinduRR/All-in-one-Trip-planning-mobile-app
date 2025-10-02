// models/trip_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Trip {
  final String id;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String budgetType;
  final String travelerType;
  final int duration;
  final Map<String, dynamic> itineraryData;
  final String? imageUrl;
  final DateTime createdAt;

  Trip({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budgetType,
    required this.travelerType,
    required this.duration,
    required this.itineraryData,
    this.imageUrl,
    required this.createdAt,
  });

  factory Trip.fromMap(String id, Map<String, dynamic> data) {
    return Trip(
      id: id,
      destination: data['destination'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      budgetType: data['budgetType'] ?? '',
      travelerType: data['travelerType'] ?? '',
      duration: data['duration'] ?? 0,
      itineraryData: data['itineraryData'] ?? {},
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Get today's activities count
  int getTodayActivitiesCount() {
    final today = DateTime.now();
    final itinerary = itineraryData['itinerary'] as List?;

    if (itinerary == null) return 0;

    for (var day in itinerary) {
      final dayDate = DateTime.parse(day['date']);
      if (dayDate.year == today.year &&
          dayDate.month == today.month &&
          dayDate.day == today.day) {
        return (day['activities'] as List).length;
      }
    }
    return 0;
  }

  // Check if trip is ongoing
  bool get isOngoing {
    final now = DateTime.now();
    return now.isAfter(startDate) &&
        now.isBefore(endDate.add(Duration(days: 1)));
  }

  // Get first image from itinerary
  String? getFirstImage() {
    final itinerary = itineraryData['itinerary'] as List?;
    if (itinerary != null && itinerary.isNotEmpty) {
      final firstDay = itinerary.first;
      final activities = firstDay['activities'] as List;
      if (activities.isNotEmpty) {
        return activities.first['imageUrl'];
      }
    }
    return null;
  }
}
