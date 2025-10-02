import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Itinerary {
  final String id;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String travelerType;
  final String budgetType;
  final int duration;
  final Map<String, dynamic> itineraryData;
  final DateTime createdAt;
  final DateTime updatedAt;

  Itinerary({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.travelerType,
    required this.budgetType,
    required this.duration,
    required this.itineraryData,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Itinerary.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Itinerary(
      id: doc.id,
      destination: data['destination'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      travelerType: data['travelerType'] ?? '',
      budgetType: data['budgetType'] ?? '',
      duration: data['duration'] ?? 0,
      itineraryData: data['itineraryData'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'destination': destination,
      'travelerType': travelerType,
      'budgetType': budgetType,
      'duration': duration,
      'itineraryData': itineraryData,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Get today's activities count
  int getTodayActivitiesCount() {
    final today = DateTime.now();
    final itinerary = itineraryData['itinerary'] as List?;

    if (itinerary == null) return 0;

    for (var day in itinerary ?? []) {
      print(day['date']);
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

  // Format date range
  String getFormattedDateRange() {
    final startFormat = DateFormat('MMM d');
    final endFormat = DateFormat('MMM d, yyyy');
    return '${startFormat.format(startDate)}-${endFormat.format(endDate)}';
  }
}
