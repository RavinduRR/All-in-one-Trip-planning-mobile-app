import 'package:allinone/Components/trip_card.dart';
import 'package:allinone/CreateTrip/ManualTripCard.dart';
import 'package:allinone/TripDetailScreen/TripDetailPage.dart';
import 'package:allinone/CreateTrip/ManualTripDetail.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:allinone/Colors/Colors.dart';

class TripsPage extends StatefulWidget {
  final String userId;
  const TripsPage({super.key, required this.userId});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  late Stream<QuerySnapshot> _aiTripsStream;
  late Stream<QuerySnapshot> _manualTripsStream;
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _aiTripsStream = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('itineraries')
        .orderBy('createdAt', descending: true)
        .snapshots();

    _manualTripsStream = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('createitineraries')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Two tabs: AI Trips and Manual Trips
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All My Trips'),
          backgroundColor: const Color.fromARGB(255, 160, 183, 236),
          foregroundColor: Colors.white,
          bottom: TabBar(
            tabs: [
              Tab(text: 'AI Trips'),
              Tab(text: 'Manual Trips'),
            ],
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 160, 183, 236),
        body: user == null
            ? _buildNotSignedInUI()
            : TabBarView(
                children: [
                  // AI Trips Tab
                  StreamBuilder<QuerySnapshot>(
                    stream: _aiTripsStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            "Error: ${snapshot.error}",
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      if (!snapshot.hasData ||
                          snapshot.data == null ||
                          snapshot.data!.docs.isEmpty) {
                        return _buildEmptyState('AI Trips');
                      }

                      final trips = snapshot.data!.docs;

                      return ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: trips.length,
                        itemBuilder: (context, index) {
                          final trip = trips[index];
                          final tripData = trip.data() as Map<String, dynamic>;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: TripCard(
                              tripData: tripData,
                              documentId: trip.id,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TripDetailPage(
                                      tripData: tripData,
                                      tripId: trip.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),

                  // Manual Trips Tab
                  StreamBuilder<QuerySnapshot>(
                    stream: _manualTripsStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            "Error: ${snapshot.error}",
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      if (!snapshot.hasData ||
                          snapshot.data == null ||
                          snapshot.data!.docs.isEmpty) {
                        return _buildEmptyState('Manual Trips');
                      }

                      final trips = snapshot.data!.docs;

                      return ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: trips.length,
                        itemBuilder: (context, index) {
                          final trip = trips[index];
                          final tripData = trip.data() as Map<String, dynamic>;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: ManualTripCard(
                              tripData: tripData,
                              documentId: trip.id,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ManualTripDetailPage(
                                      tripData: tripData,
                                      tripId: trip.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildNotSignedInUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_outline, size: 64, color: Colors.white),
          const SizedBox(height: 16),
          const Text(
            'Please Sign In',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sign in to view your trips',
            style: TextStyle(fontSize: 16, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String tripType) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.travel_explore, size: 64, color: Colors.white),
          const SizedBox(height: 16),
          Text(
            'No $tripType Yet',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tripType == 'AI Trips'
                ? 'Create your first AI-generated trip to see it here'
                : 'Create your first manual trip to see it here',
            style: const TextStyle(fontSize: 16, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
