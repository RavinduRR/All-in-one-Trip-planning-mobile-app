import 'package:allinone/quickAction/EventDetail.dart';
import 'package:allinone/quickAction/HotelDetail.dart';
import 'package:allinone/quickAction/VehicalDetails.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserBookingsPage extends StatelessWidget {
  const UserBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('My Bookings')),
        body: Center(child: Text('Please sign in to view your bookings')),
      );
    }

    return DefaultTabController(
      length: 3, // Changed from 2 to 3 tabs
      child: Scaffold(
        appBar: AppBar(
          title: Text('My Bookings'),
          backgroundColor: const Color.fromARGB(255, 160, 183, 236),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Hotels'),
              Tab(text: 'Events'),
              Tab(text: 'Rentals'), // New tab for rental vehicles
            ],
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 160, 183, 236),
        body: TabBarView(
          children: [
            _buildHotelBookings(user.uid, context),
            _buildEventBookings(user.uid, context),
            _buildRentalBookings(user.uid, context), // New tab content
          ],
        ),
      ),
    );
  }

  Widget _buildHotelBookings(String userId, BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('bookings')
          .orderBy('bookingDate', descending: true)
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
              'No hotel bookings found',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        final bookings = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final bookingDoc = bookings[index];
            final booking = bookingDoc.data() as Map<String, dynamic>;
            return _buildHotelBookingCard(
              booking,
              bookingDoc.id,
              userId,
              context,
            );
          },
        );
      },
    );
  }

  Widget _buildEventBookings(String userId, BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('event_bookings')
          .orderBy('bookingDate', descending: true)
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
              'No event bookings found',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        final bookings = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final bookingDoc = bookings[index];
            final booking = bookingDoc.data() as Map<String, dynamic>;
            return _buildEventBookingCard(
              booking,
              bookingDoc.id,
              userId,
              context,
            );
          },
        );
      },
    );
  }

  // New method for rental vehicle bookings
  Widget _buildRentalBookings(String userId, BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('rentals')
          .orderBy('rentalDate', descending: true)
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
              'No rental vehicle bookings found',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        final rentals = snapshot.data!.docs;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: rentals.length,
          itemBuilder: (context, index) {
            final rentalDoc = rentals[index];
            final rental = rentalDoc.data() as Map<String, dynamic>;
            return _buildRentalBookingCard(
              rental,
              rentalDoc.id,
              userId,
              context,
            );
          },
        );
      },
    );
  }

  Widget _buildHotelBookingCard(
    Map<String, dynamic> booking,
    String bookingId,
    String userId,
    BuildContext context,
  ) {
    final checkInDate = (booking['checkInDate'] as Timestamp).toDate();
    final checkOutDate = (booking['checkOutDate'] as Timestamp).toDate();
    final bookingDate = (booking['bookingDate'] as Timestamp).toDate();
    final dateFormat = DateFormat('MMM dd, yyyy');
    final duration = checkOutDate.difference(checkInDate).inDays;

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
              onTap: () => _viewHotelDetails(context, booking['hotelId']),
              child: Row(
                children: [
                  if (booking['hotelImage'] != null &&
                      booking['hotelImage'].isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: booking['hotelImage'],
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
                          booking['hotelName'] ?? 'Unknown Hotel',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${booking['hotelCity'] ?? ''}, ${booking['hotelDistrict'] ?? ''}',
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

            // Booking Details
            Text(
              'Booking Details:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('In: ${dateFormat.format(checkInDate)}'),
                Text('Out: ${dateFormat.format(checkOutDate)}'),
              ],
            ),
            SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Duration: $duration nights'),
                Text('Rooms: ${booking['roomsCount']}'),
              ],
            ),
            SizedBox(height: 4),
            Text(
              'Guests: ${booking['adultsCount']} adults, ${booking['childrenCount']} children',
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: LKR ${booking['totalPrice']?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(booking['bookingStatus']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    booking['bookingStatus']?.toString().toUpperCase() ??
                        'PENDING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Booked on: ${dateFormat.format(bookingDate)}',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 8),
            if (booking['hotelAddress'] != null)
              Text(
                'Address: ${booking['hotelAddress']}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),

            // Action Buttons
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () =>
                      _viewHotelDetails(context, booking['hotelId']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('View Hotel'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteBooking(
                    context,
                    bookingId,
                    userId,
                    'hotel',
                    booking['hotelName'] ?? 'Hotel Booking',
                    'bookings',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventBookingCard(
    Map<String, dynamic> booking,
    String bookingId,
    String userId,
    BuildContext context,
  ) {
    final eventDate = (booking['eventDate'] as Timestamp).toDate();
    final bookingDate = (booking['bookingDate'] as Timestamp).toDate();
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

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
              onTap: () => _viewEventDetails(context, booking['eventId']),
              child: Row(
                children: [
                  if (booking['eventImage'] != null &&
                      booking['eventImage'].isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: booking['eventImage'],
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
                          booking['eventName'] ?? 'Unknown Event',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          booking['eventLocation'] ?? 'Location not specified',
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Date: ${dateFormat.format(eventDate)}'),
                Text('Time: ${timeFormat.format(eventDate)}'),
              ],
            ),
            SizedBox(height: 4),
            Text('Participants: ${booking['participantsCount']} person(s)'),
            SizedBox(height: 4),
            if (booking['eventTypes'] != null &&
                (booking['eventTypes'] as List).isNotEmpty)
              Wrap(
                spacing: 4,
                runSpacing: 2,
                children: (booking['eventTypes'] as List).map((type) {
                  return Chip(
                    label: Text(
                      type.toString(),
                      style: TextStyle(fontSize: 10),
                    ),
                    backgroundColor: Colors.blue[50],
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: LKR ${booking['totalPrice']?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(booking['bookingStatus']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    booking['bookingStatus']?.toString().toUpperCase() ??
                        'PENDING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Booked on: ${dateFormat.format(bookingDate)}',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 8),
            if (booking['difficulty'] != null)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getDifficultyColor(booking['difficulty']),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Difficulty: ${booking['difficulty']}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            SizedBox(height: 8),
            if (booking['customerEmail'] != null)
              Text(
                'Contact Email: ${booking['customerEmail']}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            if (booking['phoneNumber'] != null)
              Text(
                'Contact Phone: ${booking['phoneNumber']}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),

            // Action Buttons
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () =>
                      _viewEventDetails(context, booking['eventId']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('View Event'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteBooking(
                    context,
                    bookingId,
                    userId,
                    'event',
                    booking['eventName'] ?? 'Event Booking',
                    'event_bookings',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // New method for rental vehicle booking card
  Widget _buildRentalBookingCard(
    Map<String, dynamic> rental,
    String rentalId,
    String userId,
    BuildContext context,
  ) {
    final pickupDate = (rental['pickupDate'] as Timestamp).toDate();
    final dropoffDate = (rental['dropoffDate'] as Timestamp).toDate();
    final rentalDate = (rental['rentalDate'] as Timestamp).toDate();
    final dateFormat = DateFormat('MMM dd, yyyy');
    final daysCount = rental['daysCount'] ?? 1;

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
              onTap: () => _viewRentalDetails(context, rental['vehicleId']),
              child: Row(
                children: [
                  if (rental['vehicleImage'] != null &&
                      rental['vehicleImage'].isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: rental['vehicleImage'],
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
                          rental['vehicleName'] ?? 'Unknown Vehicle',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          rental['vehicleCity'] ?? 'City not specified',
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

            // Rental Details
            Text(
              'Rental Details:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pickup: ${dateFormat.format(pickupDate)}'),
                Text('Dropoff: ${dateFormat.format(dropoffDate)}'),
              ],
            ),
            SizedBox(height: 4),
            Text('Duration: $daysCount day(s)'),
            SizedBox(height: 4),
            if (rental['licenseNumber'] != null)
              Text(
                'License: ${rental['licenseNumber']}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: LKR ${rental['totalPrice']?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(rental['rentalStatus']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    rental['rentalStatus']?.toString().toUpperCase() ??
                        'PENDING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Rented on: ${dateFormat.format(rentalDate)}',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 8),

            // Owner Information
            if (rental['ownerName'] != null || rental['ownerPhone'] != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Owner Information:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  if (rental['ownerName'] != null)
                    Text('Name: ${rental['ownerName']}'),
                  if (rental['ownerPhone'] != null)
                    Text('Phone: ${rental['ownerPhone']}'),
                  if (rental['ownerEmail'] != null)
                    Text('Email: ${rental['ownerEmail']}'),
                ],
              ),

            // Action Buttons
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () =>
                      _viewRentalDetails(context, rental['vehicleId']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('View Vehicle'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteBooking(
                    context,
                    rentalId,
                    userId,
                    'rental',
                    rental['vehicleName'] ?? 'Vehicle Rental',
                    'rentals',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  Color _getDifficultyColor(String? difficulty) {
    switch (difficulty?.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'challenging':
        return Colors.orange.shade700;
      case 'expert':
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  Future<void> _deleteBooking(
    BuildContext context,
    String bookingId,
    String userId,
    String type,
    String bookingName,
    String collectionName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text(
          'Are you sure you want to delete this $type booking for $bookingName?',
        ),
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
            .collection('users')
            .doc(userId)
            .collection(collectionName)
            .doc(bookingId)
            .delete();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete booking: $e'),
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

  // New method to view rental vehicle details
  void _viewRentalDetails(BuildContext context, String vehicleId) async {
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
}
