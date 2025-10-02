import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:allinone/Colors/Colors.dart';

class ManualTripDetailPage extends StatelessWidget {
  final Map<String, dynamic> tripData;
  final String tripId;

  const ManualTripDetailPage({
    required this.tripData,
    required this.tripId,
    super.key,
  });

  // Function to delete the trip from Firebase
  Future<void> _deleteTrip(BuildContext context) async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to delete trips')),
      );
      return;
    }

    // Show confirmation dialog
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Trip'),
          content: const Text(
            'Are you sure you want to delete this trip? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmDelete != true) {
      return; // User cancelled the deletion
    }

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      // Delete the trip from Firebase
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('createitineraries')
          .doc(tripId)
          .delete();

      // Close loading indicator
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trip deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate back to previous screen
      Navigator.of(context).pop();
    } catch (e) {
      // Close loading indicator
      Navigator.of(context).pop();

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete trip: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Function to open Google Maps with location name
  Future<void> _openGoogleMaps(
    BuildContext context,
    Map<String, dynamic> place,
  ) async {
    final String name = place['name']?.toString() ?? '';
    final String address = place['address']?.toString() ?? '';

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No location name available')),
      );
      return;
    }

    // Use the location name as the primary search query
    String searchQuery = name;

    // If address is available, append it to provide more context
    if (address.isNotEmpty) {
      searchQuery += ', $address';
    }

    // Encode the query for URL
    final String encodedQuery = Uri.encodeComponent(searchQuery);

    // Create Google Maps URL with the location name
    final String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$encodedQuery';

    // Create alternative URLs for different map apps
    final String appleMapsUrl = 'https://maps.apple.com/?q=$encodedQuery';

    try {
      // Try to launch Google Maps
      if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
        await launchUrl(Uri.parse(googleMapsUrl));
      }
      // Fallback to Apple Maps on iOS
      else if (await canLaunchUrl(Uri.parse(appleMapsUrl))) {
        await launchUrl(Uri.parse(appleMapsUrl));
      }
      // Fallback to opening in browser
      else {
        await launchUrl(
          Uri.parse('https://www.google.com/maps/search/$encodedQuery'),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open maps: $e')));
    }
  }

  // Function to show map options dialog
  Future<void> _showMapOptions(
    BuildContext context,
    Map<String, dynamic> place,
  ) async {
    final String name = place['name']?.toString() ?? 'this location';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Get Directions'),
          content: Text('Open "$name" in Google Maps?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _openGoogleMaps(context, place);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
              child: const Text('Open Maps'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String tripName = tripData['name']?.toString() ?? 'Unnamed Trip';
    final List<dynamic> places = tripData['places'] as List<dynamic>? ?? [];
    final String status = tripData['status']?.toString() ?? 'upcoming';

    return Scaffold(
      appBar: AppBar(
        title: Text(tripName),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteTrip(context),
            tooltip: 'Delete Trip',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trip Info Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            tripName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Created: ${_getFormattedDate(tripData['createdAt'])}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.update, size: 18, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          'Updated: ${_getFormattedDate(tripData['updatedAt'])}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.place, size: 18, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          '${places.length} ${places.length == 1 ? 'place' : 'places'}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Places List
            const Text(
              'Places in this trip:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (places.isEmpty)
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.list, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No places added to this trip',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: places.length,
                itemBuilder: (context, index) {
                  final place = places[index];
                  return _buildPlaceCard(context, place, index);
                },
              ),

            // Delete button at the bottom
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _deleteTrip(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.delete),
                label: const Text('Delete Trip'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    String statusText;

    switch (status.toLowerCase()) {
      case 'ongoing':
        backgroundColor = const Color(0xFFFFF9C4);
        textColor = const Color(0xFFF57F17);
        statusText = 'Ongoing';
        break;
      case 'completed':
        backgroundColor = const Color(0xFFC8E6C9);
        textColor = const Color(0xFF2E7D32);
        statusText = 'Completed';
        break;
      case 'upcoming':
      default:
        backgroundColor = const Color(0xFFE3F2FD);
        textColor = const Color(0xFF1565C0);
        statusText = 'Upcoming';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildPlaceCard(
    BuildContext context,
    Map<String, dynamic> place,
    int index,
  ) {
    final String name = place['name']?.toString() ?? 'Unknown Place';
    final String type = place['type']?.toString() ?? 'Attraction';
    final String address = place['address']?.toString() ?? '';
    final double distance = (place['distance'] as num?)?.toDouble() ?? 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.place, color: AppColors.primaryColor),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(type),
            if (address.isNotEmpty)
              Text(
                address,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            const SizedBox(height: 4),
            Text(
              '${distance.toStringAsFixed(1)} km away',
              style: TextStyle(
                color: Colors.green[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.directions, color: AppColors.primaryColor),
          onPressed: () => _showMapOptions(context, place),
          tooltip: 'Get Directions to $name',
        ),
      ),
    );
  }

  String _getFormattedDate(dynamic timestamp) {
    try {
      if (timestamp == null) return 'Unknown date';

      DateTime date;

      if (timestamp is Timestamp) {
        date = timestamp.toDate();
      } else if (timestamp is String) {
        date = DateTime.parse(timestamp);
      } else {
        return 'Unknown date';
      }

      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return 'Unknown date';
    }
  }
}
