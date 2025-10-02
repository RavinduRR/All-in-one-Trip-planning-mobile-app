import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class CreateListScreen extends StatefulWidget {
  final List<Map<String, dynamic>> tripPlans;

  const CreateListScreen({super.key, required this.tripPlans});

  @override
  _CreateListScreenState createState() => _CreateListScreenState();
}

class _CreateListScreenState extends State<CreateListScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isSaving = false;
  final TextEditingController _tripNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Trip Plan'),
        backgroundColor: const Color.fromARGB(255, 160, 183, 236),
        actions: [
          if (widget.tripPlans.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveTripToFirebase,
            ),
        ],
      ),
      body: widget.tripPlans.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.list, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No attractions added to your trip plan yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Explore Attractions'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Trip name input field
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _tripNameController,
                    decoration: InputDecoration(
                      labelText: 'Trip Name',
                      hintText: 'Enter a name for your trip',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      prefixIcon: const Icon(Icons.flag),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.info_outline),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Trip Naming Tip'),
                              content: const Text(
                                'Give your trip a descriptive name that will help you remember it later. For example: "Summer Beach Vacation" or "Mountain Hiking Adventure"',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.green),
                      SizedBox(width: 4),
                      Text(
                        'Places in your trip:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.tripPlans.length,
                    itemBuilder: (context, index) {
                      final plan = widget.tripPlans[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        child: ListTile(
                          leading: const Icon(Icons.place, color: Colors.blue),
                          title: Text(
                            plan['name'] ?? 'Attraction',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(plan['type'] ?? 'Attraction'),
                              if (plan['address'] != null)
                                Text(
                                  plan['address']!,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              Text(
                                '${plan['distance']?.toStringAsFixed(1)} km away',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              // Remove from trip plan
                              _removeFromTripPlan(index);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Save button at bottom
                if (widget.tripPlans.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveTripToFirebase,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: _isSaving
                            ? const Text('Saving...')
                            : const Text(
                                'Save Trip Plan',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _removeFromTripPlan(int index) {
    setState(() {
      widget.tripPlans.removeAt(index);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Removed from trip plan')));
  }

  // Helper method to convert LatLng to Firestore-compatible format
  Map<String, dynamic> _latLngToMap(LatLng latLng) {
    return {'latitude': latLng.latitude, 'longitude': latLng.longitude};
  }

  // Helper method to convert place data to Firestore-compatible format
  Map<String, dynamic> _preparePlaceData(Map<String, dynamic> place) {
    final Map<String, dynamic> preparedPlace = Map.from(place);

    // Convert LatLng objects to maps
    if (preparedPlace.containsKey('location') &&
        preparedPlace['location'] is LatLng) {
      preparedPlace['location'] = _latLngToMap(
        preparedPlace['location'] as LatLng,
      );
    }

    // Check for any other nested LatLng objects
    preparedPlace.forEach((key, value) {
      if (value is LatLng) {
        preparedPlace[key] = _latLngToMap(value);
      }
    });

    return preparedPlace;
  }

  Future<void> _saveTripToFirebase() async {
    if (_tripNameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a trip name')));
      return;
    }

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to save trips')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Prepare places data for Firestore
      final List<Map<String, dynamic>> preparedPlaces = widget.tripPlans
          .map(_preparePlaceData)
          .toList();

      // Create a structured trip data
      final Map<String, dynamic> tripData = {
        'name': _tripNameController.text,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'userId': user!.uid,
        'userEmail': user!.email,
        'places': preparedPlaces,
        'status': 'upcoming', // upcoming, ongoing, completed
        'tripType': 'manual', // manual or ai-generated
      };

      // Save to Firestore using createitineraries collection
      await _firestore
          .collection('users')
          .doc(user!.uid)
          .collection('createitineraries')
          .add(tripData);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Trip "${_tripNameController.text}" saved successfully!',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      // Navigate back after a short delay
      Future.delayed(const Duration(milliseconds: 1500), () {
        Navigator.pop(context);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save trip: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  void dispose() {
    _tripNameController.dispose();
    super.dispose();
  }
}
