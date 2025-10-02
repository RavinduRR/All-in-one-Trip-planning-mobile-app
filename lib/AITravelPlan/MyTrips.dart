import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:allinone/Services/firebase_service.dart';
import 'package:allinone/models/itinerary_model.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Saved Trips', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryColor,
      ),
      body: StreamBuilder<List<Itinerary>>(
        stream: FirebaseService.getItinerariesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No saved trips yet!\nGenerate and save some trips first.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final itineraries = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: itineraries.length,
            itemBuilder: (context, index) {
              final itinerary = itineraries[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(
                    Icons.travel_explore,
                    color: AppColors.secondaryColor,
                  ),
                  title: Text(
                    itinerary.destination,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${itinerary.duration} days • ${itinerary.budgetType}',
                  ),
                  trailing: Text(itinerary.createdAt.toString().split(' ')[0]),
                  onTap: () {
                    // Navigate to trip detail screen
                    _showTripDetails(context, itinerary);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showTripDetails(BuildContext context, Itinerary itinerary) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(itinerary.destination),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Traveler: ${itinerary.travelerType}'),
              Text('Budget: ${itinerary.budgetType}'),
              Text('Duration: ${itinerary.duration} days'),
              SizedBox(height: 16),
              Text('Created: ${itinerary.createdAt.toString().split(' ')[0]}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
