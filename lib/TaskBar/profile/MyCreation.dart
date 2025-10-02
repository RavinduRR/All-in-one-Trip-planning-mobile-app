import 'package:allinone/quickAction/VehicalDetails.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allinone/quickAction/HotelDetail.dart';
import 'package:allinone/quickAction/EventDetail.dart';

class MyCreationsPage extends StatelessWidget {
  const MyCreationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('My Creations')),
        body: Center(child: Text('Please sign in to view your creations')),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('My Creations'),
          backgroundColor: const Color.fromARGB(255, 160, 183, 236),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Hotels'),
              Tab(text: 'Vehicles'),
              Tab(text: 'Events'),
            ],
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 160, 183, 236),
        body: TabBarView(
          children: [
            _buildUserHotels(user.uid, context),
            _buildUserVehicles(user.uid, context),
            _buildUserEvents(user.uid, context),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHotels(String userId, BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('hotels')
          .where('createdBy', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No hotels created yet',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        final hotels = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: hotels.length,
          itemBuilder: (context, index) {
            final hotelDoc = hotels[index];
            final hotel = hotelDoc.data() as Map<String, dynamic>;
            return _buildHotelCard(hotel, hotelDoc.id, context);
          },
        );
      },
    );
  }

  Widget _buildUserVehicles(String userId, BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rental_vehicles')
          .where('createdBy', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No vehicles created yet',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        final vehicles = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: vehicles.length,
          itemBuilder: (context, index) {
            final vehicleDoc = vehicles[index];
            final vehicle = vehicleDoc.data() as Map<String, dynamic>;
            return _buildVehicleCard(vehicle, vehicleDoc.id, context);
          },
        );
      },
    );
  }

  Widget _buildUserEvents(String userId, BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .where('createdBy', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No events created yet',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        final events = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final eventDoc = events[index];
            final event = eventDoc.data() as Map<String, dynamic>;
            return _buildEventCard(event, eventDoc.id, context);
          },
        );
      },
    );
  }

  Widget _buildHotelCard(
    Map<String, dynamic> hotel,
    String hotelId,
    BuildContext context,
  ) {
    final imageUrls = hotel['imageUrls'] is List
        ? List<String>.from(hotel['imageUrls'] as List)
        : [];
    final createdAt = (hotel['createdAt'] as Timestamp).toDate();
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with image and hotel name
            GestureDetector(
              onTap: () => _viewHotelDetails(context, hotelId),
              child: Row(
                children: [
                  if (imageUrls.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: imageUrls.first,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hotel['name'] ?? 'Unknown Hotel',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${hotel['city'] ?? ''}',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 8),

            // Hotel Details
            Text(
              'Hotel Details:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Price: ${hotel['price'] ?? 'Not specified'}'),
            SizedBox(height: 4),
            if (hotel['rating'] != null)
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: Colors.amber),
                  SizedBox(width: 4),
                  Text('Rating: ${hotel['rating']}'),
                ],
              ),
            SizedBox(height: 4),
            if (hotel['facilities'] != null && hotel['facilities'] is List)
              Text(
                'Facilities: ${(hotel['facilities'] as List).join(', ')}',
                style: TextStyle(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Created: ${dateFormat.format(createdAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'ACTIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            // Action Buttons
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => _viewHotelDetails(context, hotelId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('View Hotel'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteItem(
                    context,
                    hotelId,
                    'hotel',
                    hotel['name'] ?? 'Hotel',
                    'hotels',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleCard(
    Map<String, dynamic> vehicle,
    String vehicleId,
    BuildContext context,
  ) {
    final imageUrls = vehicle['imageUrls'] is List
        ? List<String>.from(vehicle['imageUrls'] as List)
        : [];
    final createdAt = (vehicle['createdAt'] as Timestamp).toDate();
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with image and vehicle name
            GestureDetector(
              onTap: () => _viewVehicleDetails(context, vehicleId),
              child: Row(
                children: [
                  if (imageUrls.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: imageUrls.first,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehicle['brand'] ?? ''} ${vehicle['model'] ?? ''}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${vehicle['city'] ?? ''}',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 8),

            // Vehicle Details
            Text(
              'Vehicle Details:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Price: LKR ${vehicle['pricePerDay'] ?? '0'}/day'),
            SizedBox(height: 4),
            Text('Gear: ${vehicle['gearType'] ?? 'Not specified'}'),
            SizedBox(height: 4),
            Text('Fuel: ${vehicle['fuelType'] ?? 'Not specified'}'),
            SizedBox(height: 4),
            Text('Capacity: ${vehicle['passengerCapacity'] ?? '4'} persons'),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Created: ${dateFormat.format(createdAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: (vehicle['isAvailable'] ?? true)
                        ? Colors.green
                        : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    (vehicle['isAvailable'] ?? true) ? 'AVAILABLE' : 'BOOKED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            // Action Buttons
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => _viewVehicleDetails(context, vehicleId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('View Vehicle'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteItem(
                    context,
                    vehicleId,
                    'vehicle',
                    '${vehicle['brand']} ${vehicle['model']}',
                    'rental_vehicles',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(
    Map<String, dynamic> event,
    String eventId,
    BuildContext context,
  ) {
    final imageUrls = event['imageUrls'] is List
        ? List<String>.from(event['imageUrls'] as List)
        : [];
    final createdAt = event['createdAt'] != null
        ? (event['createdAt'] as Timestamp).toDate()
        : DateTime.now(); // Fallback to current date

    // Add null-safe handling for eventDate
    final eventDate = event['eventDate'] != null
        ? (event['eventDate'] as Timestamp).toDate()
        : DateTime.now().add(Duration(days: 7));
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with image and event name
            GestureDetector(
              onTap: () => _viewEventDetails(context, eventId),
              child: Row(
                children: [
                  if (imageUrls.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: imageUrls.first,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['name'] ?? 'Unknown Event',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          event['location'] ?? 'Location not specified',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 8),

            // Event Details
            Text(
              'Event Details:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Date: ${dateFormat.format(eventDate)}'),
            SizedBox(height: 4),
            if (event['price'] != null) Text('Price: LKR ${event['price']}'),
            SizedBox(height: 4),
            if (event['difficulty'] != null)
              Text('Difficulty: ${event['difficulty']}'),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Created: ${dateFormat.format(createdAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'ACTIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            // Action Buttons
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => _viewEventDetails(context, eventId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('View Event'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteItem(
                    context,
                    eventId,
                    'event',
                    event['name'] ?? 'Event',
                    'events',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteItem(
    BuildContext context,
    String itemId,
    String type,
    String itemName,
    String collectionName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this $type: $itemName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection(collectionName)
            .doc(itemId)
            .delete();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$type deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete $type: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _viewHotelDetails(BuildContext context, String hotelId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      final hotelDoc = await FirebaseFirestore.instance
          .collection('hotels')
          .doc(hotelId)
          .get();

      if (hotelDoc.exists) {
        final hotelData = hotelDoc.data() as Map<String, dynamic>;
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HotelDetailPage(hotel: hotelData, hotelId: hotelId),
          ),
        );
      } else {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Hotel not found')));
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading hotel details: $e')),
      );
    }
  }

  void _viewVehicleDetails(BuildContext context, String vehicleId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      final vehicleDoc = await FirebaseFirestore.instance
          .collection('rental_vehicles')
          .doc(vehicleId)
          .get();

      if (vehicleDoc.exists) {
        final vehicleData = vehicleDoc.data() as Map<String, dynamic>;
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RentalVehicleDetailPage(
              vehicle: vehicleData,
              vehicleId: vehicleId,
            ),
          ),
        );
      } else {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Vehicle not found')));
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading vehicle details: $e')),
      );
    }
  }

  void _viewEventDetails(BuildContext context, String eventId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      final eventDoc = await FirebaseFirestore.instance
          .collection('events')
          .doc(eventId)
          .get();

      if (eventDoc.exists) {
        final eventData = eventDoc.data() as Map<String, dynamic>;
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                EventDetailPage(event: eventData, eventId: eventId),
          ),
        );
      } else {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Event not found')));
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading event details: $e')),
      );
    }
  }
}
