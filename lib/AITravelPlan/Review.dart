import 'package:allinone/AITravelPlan/AITripBuilder.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:flutter/material.dart';

class Review extends StatelessWidget {
  final List<String> places; // Changed to accept list of places
  final String travelerType;
  final DateTime startDate;
  final DateTime endDate;
  final String budgetType;

  const Review({
    required this.places,
    required this.travelerType,
    required this.startDate,
    required this.endDate,
    required this.budgetType,
    super.key,
  });

  String getTravelerText(String type) {
    switch (type) {
      case 'single':
        return 'Just Me';
      case 'couple':
        return 'A Couple';
      case 'family':
        return 'Family';
      case 'friends':
        return 'Friends';
      default:
        return type;
    }
  }

  String getBudgetText(String type) {
    switch (type) {
      case 'cheap':
        return '💰 Cheap';
      case 'moderate':
        return '💵 Moderate';
      case 'luxury':
        return '💎 Luxury';
      default:
        return type;
    }
  }

  String getBudgetIcon(String type) {
    switch (type) {
      case 'cheap':
        return '💰';
      case 'moderate':
        return '💵';
      case 'luxury':
        return '💎';
      default:
        return '💰';
    }
  }

  int getDuration() {
    return endDate.difference(startDate).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    final duration = getDuration();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(''),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 1.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 55,
                    color: AppColors.secondaryColor,
                  ),
                  Text(
                    'Trip Summary',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Review your trip details',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Trip Details Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trip Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(height: 16),
                    _buildPlacesRow(places),
                    _buildDetailRow(
                      '👥',
                      'Travelers',
                      getTravelerText(travelerType),
                    ),
                    _buildDetailRow(
                      '📅',
                      'Check-in',
                      startDate.toString().split(' ')[0],
                    ),
                    _buildDetailRow(
                      '📅',
                      'Check-out',
                      endDate.toString().split(' ')[0],
                    ),
                    _buildDetailRow('⏰', 'Duration', '$duration days'),
                    _buildDetailRow(
                      getBudgetIcon(budgetType),
                      'Budget',
                      getBudgetText(budgetType).replaceAll('(', '\n('),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AITripBuilder(
                            places: places, // Pass the list of places
                            travelerType: travelerType,
                            startDate: startDate,
                            endDate: endDate,
                            budgetType: budgetType,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Build My Trip',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String emoji, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$emoji ', style: TextStyle(fontSize: 20)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlacesRow(List<String> places) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📍 ', style: TextStyle(fontSize: 20)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Destinations',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: places.map((place) {
                    return Text(
                      '• $place',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
