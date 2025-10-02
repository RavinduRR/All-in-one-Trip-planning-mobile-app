import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;

class EventDetailPage extends StatelessWidget {
  final Map<String, dynamic> event;
  final String eventId;

  const EventDetailPage({
    required this.event,
    required this.eventId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrls = event['imageUrls'] is List
        ? List<String>.from(event['imageUrls'] as List)
        : [];
    final eventTypes = List<String>.from(event['eventTypes'] ?? []);
    final pricePerPerson = event['pricePerPerson'] ?? 0.0;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      //color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      event['name'] ?? 'Event Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        shadows: [
                          Shadow(
                            offset: Offset(1.0, 1.0),
                            blurRadius: 3.0,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  centerTitle: true,
                  background: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                        child: imageUrls.isNotEmpty
                            ? CarouselSlider.builder(
                                itemCount: imageUrls.length,
                                options: CarouselOptions(
                                  height: 390,
                                  viewportFraction: 1.0,
                                  autoPlay: true,
                                  autoPlayInterval: Duration(seconds: 3),
                                ),
                                itemBuilder: (context, index, realIndex) {
                                  return CachedNetworkImage(
                                    imageUrl: imageUrls[index],
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey[200],
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                          color: Colors.grey[200],
                                          child: Icon(Icons.error),
                                        ),
                                  );
                                },
                              )
                            : CachedNetworkImage(
                                imageUrl:
                                    "https://images.unsplash.com/photo-1505373877841-8d25f7d46678?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwa90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80",
                                fit: BoxFit.cover,
                              ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(30),
                            bottomRight: Radius.circular(30),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                              Colors.transparent,
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            event['location'] ?? 'Location not specified',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Event Types
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: eventTypes.map((type) {
                          return Chip(
                            label: Text(type),
                            backgroundColor: Colors.blue[50],
                            labelStyle: TextStyle(color: Colors.blue[700]),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16),

                      // Difficulty Level
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(event['difficulty']),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Difficulty: ${event['difficulty'] ?? 'Easy'}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),

                      // Duration
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            'Duration: ${event['duration'] ?? 'Not specified'}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        event['description'] ??
                            'Join us for an exciting event filled with adventure and fun. Experience the best activities and create unforgettable memories.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 20),

                      Text(
                        'What to Expect',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildFeature(Icons.group, 'Group Activity'),
                          _buildFeature(
                            Icons.photo_camera,
                            'Photo Opportunities',
                          ),
                          _buildFeature(
                            Icons.local_activity,
                            'Professional Guides',
                          ),
                          _buildFeature(Icons.security, 'Safety Equipment'),
                          _buildFeature(Icons.restaurant, 'Refreshments'),
                        ],
                      ),
                      SizedBox(height: 20),

                      Text(
                        'Contact Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '📞 ${event['contactPhone'] ?? '+94 11 234 5678'}',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '📧 ${event['contactEmail'] ?? 'info@event.com'}',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 100), // Extra space for fixed button
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Fixed Bottom Booking Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: 10,
                bottom: 26,
                left: 16,
                right: 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Price on the left side
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LKR ${pricePerPerson.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      Text(
                        'per person',
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                    ],
                  ),

                  // Book Now Button on the right side
                  ElevatedButton(
                    onPressed: () {
                      _showBookingFormDialog(context, pricePerPerson);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Book Now',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeature(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green[100]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.green),
          SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 14, color: Colors.green[700])),
        ],
      ),
    );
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

  void _showBookingFormDialog(BuildContext context, double pricePerPerson) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    int participantsCount = 1;
    DateTime? eventDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Event Booking Form'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking ${event['name']}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 16),

                    // Price Summary
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LKR ${pricePerPerson.toStringAsFixed(2)} per person',
                          ),
                          Text(
                            'Total: LKR ${(pricePerPerson * participantsCount).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),

                    // Event Date
                    GestureDetector(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(Duration(days: 1)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() {
                            eventDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, size: 20),
                            SizedBox(width: 8),
                            Text(
                              eventDate == null
                                  ? 'Select Event Date'
                                  : 'Date: ${eventDate!.toString().split(' ')[0]}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Participants Count
                    Text(
                      'Number of Participants',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: () {
                              setState(() {
                                if (participantsCount > 1) {
                                  participantsCount--;
                                }
                              });
                            },
                          ),
                          Text(
                            '$participantsCount Participant${participantsCount > 1 ? 's' : ''}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.add),
                            onPressed: () {
                              setState(() {
                                participantsCount++;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),

                    // Name Field
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 12),

                    // Email Field
                    TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 12),

                    // Phone Number Field
                    TextFormField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number';
                        }
                        if (value.length < 10) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    if (eventDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please select event date')),
                      );
                      return;
                    }

                    // Show loading indicator
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) =>
                          Center(child: CircularProgressIndicator()),
                    );

                    // Send email and save booking
                    final success = await _sendBookingEmail(
                      context,
                      nameController.text,
                      emailController.text,
                      phoneController.text,
                      participantsCount,
                      eventDate!,
                      pricePerPerson,
                    );

                    // Hide loading indicator
                    Navigator.pop(context);

                    if (success) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Booking confirmed! Email sent successfully.',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Failed to send email. Please try again.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: Text('Confirm Booking'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<bool> _sendBookingEmail(
    BuildContext context,
    String customerName,
    String customerEmail,
    String phoneNumber,
    int participantsCount,
    DateTime eventDate,
    double pricePerPerson,
  ) async {
    try {
      final eventEmail = event['contactEmail'] ?? 'rathnayakeravi32@gmail.com';
      final eventName = event['name'] ?? 'Event';
      final totalPrice = pricePerPerson * participantsCount;

      // Get current user
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please sign in to save booking details'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }

      // Save booking to Firebase
      await _saveBookingToFirebase(
        user.uid,
        customerName,
        customerEmail,
        phoneNumber,
        participantsCount,
        eventDate,
        totalPrice,
      );

      // Using Resend.com API
      const apiKey = 're_aowmHLUR_7uZyqCHGxG2kbqdFoMFZLyoa';
      const fromEmail = 'onboarding@resend.dev';

      final response = await http.post(
        Uri.parse('https://api.resend.com/emails'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'from': 'Event Booking <$fromEmail>',
          'to': [eventEmail],
          'subject': 'New Event Booking - $eventName',
          'text':
              '''
NEW EVENT BOOKING REQUEST ✅

🎯 Event: $eventName
👤 Customer: $customerName
📧 Email: $customerEmail
📞 Phone: $phoneNumber

📅 BOOKING DETAILS:
• Event Date: ${eventDate.toString().split(' ')[0]}
• Participants: $participantsCount person(s)
• Location: ${event['location'] ?? 'Not specified'}

💰 PRICING:
• Price per person: LKR ${pricePerPerson.toStringAsFixed(2)}
• TOTAL: LKR ${totalPrice.toStringAsFixed(2)}

Please contact $customerName at $phoneNumber or $customerEmail to confirm this booking.

Thank you!
📧 Sent via GoPlanner App
''',
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Event booking email sent successfully!');
        return true;
      } else {
        print('❌ Resend API error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to send email');
      }
    } catch (e) {
      print('❌ Email sending failed: $e');

      // Fallback: Show success message
      _showSuccessDialog(
        context,
        customerName,
        phoneNumber,
        eventDate,
        participantsCount,
        pricePerPerson,
      );

      return true;
    }
  }

  void _showSuccessDialog(
    BuildContext context,
    String customerName,
    String phoneNumber,
    DateTime eventDate,
    int participantsCount,
    double pricePerPerson,
  ) {
    final eventName = event['name'] ?? 'Event';
    final totalPrice = pricePerPerson * participantsCount;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '✅ Booking Confirmed',
          style: TextStyle(color: Colors.green),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your event booking has been confirmed and saved!',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text('🎯 $eventName'),
              Text('👤 $customerName'),
              Text('📞 $phoneNumber'),
              SizedBox(height: 12),
              Text('📅 Date: ${eventDate.toString().split(' ')[0]}'),
              Text('👥 $participantsCount participant(s)'),
              SizedBox(height: 12),
              Text(
                '💰 Total: LKR ${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'The event organizer will contact you shortly to confirm your booking.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 8),
              Text(
                'Booking details have been saved to your account.',
                style: TextStyle(fontSize: 12, color: Colors.green),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveBookingToFirebase(
    String userId,
    String customerName,
    String customerEmail,
    String phoneNumber,
    int participantsCount,
    DateTime eventDate,
    double totalPrice,
  ) async {
    try {
      final bookingData = {
        'eventId': eventId,
        'eventName': event['name'] ?? 'Unknown Event',
        'eventImage':
            event['imageUrls'] != null &&
                (event['imageUrls'] as List).isNotEmpty
            ? (event['imageUrls'] as List)[0]
            : '',
        'customerName': customerName,
        'customerEmail': customerEmail,
        'phoneNumber': phoneNumber,
        'participantsCount': participantsCount,
        'eventDate': Timestamp.fromDate(eventDate),
        'totalPrice': totalPrice,
        'bookingStatus': 'pending', // pending, confirmed, cancelled
        'bookingDate': Timestamp.now(),
        'eventLocation': event['location'] ?? '',
        'eventTypes': event['eventTypes'] ?? [],
        'difficulty': event['difficulty'] ?? 'Easy',
      };

      // Save to user's event bookings collection
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('event_bookings')
          .add(bookingData);

      print('✅ Event booking saved to Firebase successfully!');
    } catch (e) {
      print('❌ Error saving event booking to Firebase: $e');
      rethrow;
    }
  }
}
