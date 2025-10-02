import 'package:allinone/models/itinerary_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<String> saveItinerary({
    required String itineraryJson,
    required String destination,
    required String travelerType,
    required String budgetType,
    required int duration,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final User? user = _auth.currentUser;

      if (user == null) {
        throw Exception('User must be logged in to save trips');
      }

      final Map<String, dynamic> itineraryData = jsonDecode(itineraryJson);

      // ✅ ORGANIZE BY USER ID: Create user-specific collection path
      final DocumentReference docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .add({
            'destination': destination,
            'travelerType': travelerType,
            'budgetType': budgetType,
            'duration': duration,
            'startDate': Timestamp.fromDate(startDate),
            'endDate': Timestamp.fromDate(endDate),
            'itineraryData': itineraryData,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            'userId': user.uid,
            'userEmail': user.email,
          });

      print(
        '✅ Itinerary saved to Firebase for user ${user.uid} with ID: ${docRef.id}',
      );
      return docRef.id;
    } catch (e) {
      print('❌ Error saving to Firebase: $e');
      throw Exception('Failed to save itinerary: $e');
    }
  }

  // Get all itineraries for current user only
  static Stream<QuerySnapshot> getUserItineraries() {
    final User? user = _auth.currentUser;
    if (user != null) {
      return _firestore
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .orderBy('createdAt', descending: true)
          .snapshots();
    }
    return const Stream.empty();
  }

  // Get a specific itinerary for current user
  static Future<DocumentSnapshot> getItinerary(String itineraryId) async {
    final User? user = _auth.currentUser;
    if (user != null) {
      return await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .doc(itineraryId)
          .get();
    }
    throw Exception('User not authenticated');
  }

  // Update an itinerary for current user
  static Future<void> updateItinerary({
    required String itineraryId,
    required String itineraryJson,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be logged in to update trips');
    }

    try {
      final Map<String, dynamic> itineraryData = jsonDecode(itineraryJson);

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .doc(itineraryId)
          .update({
            'itineraryData': itineraryData,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      print('✅ Itinerary updated successfully for user ${user.uid}');
    } catch (e) {
      print('❌ Error updating itinerary: $e');
      throw Exception('Failed to update itinerary: $e');
    }
  }

  // Delete an itinerary for current user
  static Future<void> deleteItinerary(String itineraryId) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be logged in to delete trips');
    }

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .doc(itineraryId)
          .delete();
      print('✅ Itinerary deleted successfully for user ${user.uid}');
    } catch (e) {
      print('❌ Error deleting itinerary: $e');
      throw Exception('Failed to delete itinerary: $e');
    }
  }

  // Get itineraries as Itinerary objects
  static Stream<List<Itinerary>> getItinerariesStream() {
    return getUserItineraries().map((querySnapshot) {
      return querySnapshot.docs.map((doc) {
        return Itinerary.fromFirestore(doc);
      }).toList();
    });
  }

  // Check if user is logged in
  static bool isUserLoggedIn() {
    return _auth.currentUser != null;
  }

  // Get current user ID
  static String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Get current user email
  static String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }
}
