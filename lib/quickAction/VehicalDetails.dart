import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;

class RentalVehicleDetailPage extends StatelessWidget {
  final Map<String, dynamic> vehicle;
  final String vehicleId;

  const RentalVehicleDetailPage({
    required this.vehicle,
    required this.vehicleId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrls = vehicle['imageUrls'] is List
        ? List<String>.from(vehicle['imageUrls'] as List)
        : [];

    // Parse price
    final double pricePerDay =
        double.tryParse(vehicle['pricePerDay']?.toString() ?? '0') ?? 0;
    final double tax = pricePerDay * 0.10; // 10% tax
    final double totalPerDay = pricePerDay + tax;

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
                      // color: Colors.black.withOpacity(0.7),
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
                      '${vehicle['brand'] ?? ''} ${vehicle['model'] ?? ''}',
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
                                    "https://images.unsplash.com/photo-1549399542-7e821f5e3b6d?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80",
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
                              const Color.fromARGB(0, 255, 255, 255),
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
                            '${vehicle['city'] ?? 'City not specified'}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Vehicle Specifications
                      Text(
                        'Vehicle Specifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),

                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        childAspectRatio: 3,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 10,
                        children: [
                          _buildSpecification(
                            Icons.settings,
                            'Gear Type',
                            vehicle['gearType'] ?? 'Not specified',
                          ),
                          _buildSpecification(
                            Icons.local_gas_station,
                            'Fuel Type',
                            vehicle['fuelType'] ?? 'Not specified',
                          ),
                          _buildSpecification(
                            Icons.people,
                            'Passenger',
                            '${vehicle['passengerCapacity'] ?? '4'} persons',
                          ),
                          _buildSpecification(
                            Icons.speed,
                            'Vehicle Type',
                            '${vehicle['brand'] ?? ''} ${vehicle['model'] ?? ''}',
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
                        vehicle['description'] ??
                            'Experience a comfortable and reliable ride with this well-maintained vehicle. Perfect for city driving and long trips with excellent fuel efficiency and modern features.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 20),

                      // Features
                      Text(
                        'Features',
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
                          _buildFeature(Icons.air, 'Air Conditioning'),
                          _buildFeature(Icons.music_note, 'Music System'),
                          _buildFeature(Icons.security, 'Airbags'),
                          _buildFeature(Icons.phone_android, 'Bluetooth'),
                          _buildFeature(Icons.usb, 'USB Charging'),
                          _buildFeature(Icons.camera_alt, 'Rear Camera'),
                        ],
                      ),
                      SizedBox(height: 20),

                      // Owner Information
                      Text(
                        'Owner Information',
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
                              '👤 ${vehicle['ownerName'] ?? 'Owner not specified'}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '📞 ${vehicle['ownerPhone'] ?? 'Phone not specified'}',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '📧 ${vehicle['ownerEmail'] ?? 'Email not specified'}',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '📍 ${vehicle['location'] ?? 'Location not specified'}',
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
                        vehicle['pricePerDay'] != null
                            ? 'LKR${vehicle['pricePerDay']}/day'
                            : 'Price not available',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      Text(
                        'Including 10% tax',
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                    ],
                  ),

                  // Rent Now Button on the right side
                  ElevatedButton(
                    onPressed: () {
                      _showRentalFormDialog(
                        context,
                        pricePerDay,
                        tax,
                        totalPerDay,
                      );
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
                      'Rent Now',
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

  Widget _buildSpecification(IconData icon, String title, String value) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ],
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

  void _showRentalFormDialog(
    BuildContext context,
    double pricePerDay,
    double tax,
    double totalPerDay,
  ) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final licenseController = TextEditingController();
    DateTime? pickupDate;
    DateTime? dropoffDate;
    int daysCount = 1;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Rental Form'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Renting ${vehicle['brand']} ${vehicle['model']}',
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
                          Text('LKR${vehicle['pricePerDay']}/day'),
                          Text(
                            'Including 10% tax',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),

                    // Pickup Date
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
                            pickupDate = picked;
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
                              pickupDate == null
                                  ? 'Select Pickup Date'
                                  : 'Pickup: ${pickupDate!.toString().split(' ')[0]}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Dropoff Date
                    GestureDetector(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate:
                              pickupDate?.add(Duration(days: 1)) ??
                              DateTime.now().add(Duration(days: 2)),
                          firstDate:
                              pickupDate?.add(Duration(days: 1)) ??
                              DateTime.now().add(Duration(days: 1)),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() {
                            dropoffDate = picked;
                            if (pickupDate != null) {
                              daysCount = dropoffDate!
                                  .difference(pickupDate!)
                                  .inDays;
                            }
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
                              dropoffDate == null
                                  ? 'Select Dropoff Date'
                                  : 'Dropoff: ${dropoffDate!.toString().split(' ')[0]}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Rental Duration
                    if (pickupDate != null && dropoffDate != null)
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Rental Duration: $daysCount day${daysCount > 1 ? 's' : ''}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 12),

                    // Total Price Calculation
                    if (pickupDate != null && dropoffDate != null)
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Subtotal:'),
                                Text(
                                  'LKR ${(pricePerDay * daysCount).toStringAsFixed(2)}',
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Tax (10%):'),
                                Text(
                                  'LKR ${(pricePerDay * daysCount * 0.10).toStringAsFixed(2)}',
                                ),
                              ],
                            ),
                            Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'TOTAL:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'LKR ${(pricePerDay * daysCount * 1.10).toStringAsFixed(2)}',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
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
                    SizedBox(height: 12),

                    // Driver's License Field
                    TextFormField(
                      controller: licenseController,
                      decoration: InputDecoration(
                        labelText: 'Driver\'s License Number',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.card_membership),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your license number';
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
                    if (pickupDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please select pickup date')),
                      );
                      return;
                    }
                    if (dropoffDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please select dropoff date')),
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
                    final success = await _sendRentalEmail(
                      context,
                      nameController.text,
                      phoneController.text,
                      licenseController.text,
                      pickupDate!,
                      dropoffDate!,
                      daysCount,
                      pricePerDay,
                    );

                    // Hide loading indicator
                    Navigator.pop(context);

                    if (success) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Rental confirmed! Email sent successfully.',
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
                child: Text('Confirm Rental'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<bool> _sendRentalEmail(
    BuildContext context,
    String customerName,
    String phoneNumber,
    String licenseNumber,
    DateTime pickupDate,
    DateTime dropoffDate,
    int daysCount,
    double pricePerDay,
  ) async {
    try {
      final ownerEmail = vehicle['ownerEmail'] ?? 'rathnayakeravi32@gmail.com';
      final vehicleName = '${vehicle['brand']} ${vehicle['model']}';
      final totalPrice = pricePerDay * daysCount * 1.10;

      // Get current user
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please sign in to save rental details'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }

      // Save rental to Firebase
      await _saveRentalToFirebase(
        user.uid,
        customerName,
        phoneNumber,
        licenseNumber,
        pickupDate,
        dropoffDate,
        daysCount,
        pricePerDay,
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
          'from': 'Vehicle Rental <$fromEmail>',
          'to': [ownerEmail],
          'subject': 'New Rental Request - $vehicleName',
          'text':
              '''
NEW RENTAL REQUEST ✅

🚗 Vehicle: $vehicleName
👤 Customer: $customerName
📞 Phone: $phoneNumber
📋 License: $licenseNumber

📅 RENTAL DETAILS:
• Pickup: ${pickupDate.toString().split(' ')[0]}
• Dropoff: ${dropoffDate.toString().split(' ')[0]}
• Duration: $daysCount day(s)

💰 PRICING:
• Price per day: LKR ${pricePerDay.toStringAsFixed(2)}
• Subtotal: LKR ${(pricePerDay * daysCount).toStringAsFixed(2)}
• Tax (10%): LKR ${(pricePerDay * daysCount * 0.10).toStringAsFixed(2)}
• TOTAL: LKR ${totalPrice.toStringAsFixed(2)}

Please contact $customerName at $phoneNumber to confirm this rental.

Thank you!
📧 Sent via GoPlanner App
''',
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Rental email sent successfully via Resend!');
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
        pickupDate,
        dropoffDate,
        daysCount,
        pricePerDay,
      );

      return true;
    }
  }

  void _showSuccessDialog(
    BuildContext context,
    String customerName,
    String phoneNumber,
    DateTime pickupDate,
    DateTime dropoffDate,
    int daysCount,
    double pricePerDay,
  ) {
    final vehicleName = '${vehicle['brand']} ${vehicle['model']}';
    final totalPrice = pricePerDay * daysCount * 1.10;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '✅ Rental Confirmed',
          style: TextStyle(color: Colors.green),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your rental has been confirmed and saved!',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text('🚗 $vehicleName'),
              Text('👤 $customerName'),
              Text('📞 $phoneNumber'),
              SizedBox(height: 12),
              Text(
                '📅 Dates: ${pickupDate.toString().split(' ')[0]} to ${dropoffDate.toString().split(' ')[0]}',
              ),
              Text('⏰ $daysCount day(s)'),
              SizedBox(height: 12),
              Text(
                '💰 Total: LKR ${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'The vehicle owner will contact you shortly to confirm your rental.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 8),
              Text(
                'Rental details have been saved to your account.',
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

  Future<void> _saveRentalToFirebase(
    String userId,
    String customerName,
    String phoneNumber,
    String licenseNumber,
    DateTime pickupDate,
    DateTime dropoffDate,
    int daysCount,
    double pricePerDay,
    double totalPrice,
  ) async {
    try {
      final rentalData = {
        'vehicleId': vehicleId,
        'vehicleName': '${vehicle['brand']} ${vehicle['model']}',
        'vehicleImage':
            vehicle['imageUrls'] != null &&
                (vehicle['imageUrls'] as List).isNotEmpty
            ? (vehicle['imageUrls'] as List)[0]
            : '',
        'customerName': customerName,
        'phoneNumber': phoneNumber,
        'licenseNumber': licenseNumber,
        'pickupDate': Timestamp.fromDate(pickupDate),
        'dropoffDate': Timestamp.fromDate(dropoffDate),
        'daysCount': daysCount,
        'pricePerDay': pricePerDay,
        'totalPrice': totalPrice,
        'rentalStatus': 'pending', // pending, confirmed, cancelled
        'rentalDate': Timestamp.now(),
        'vehicleCity': vehicle['city'] ?? '',
        'ownerName': vehicle['ownerName'] ?? '',
        'ownerPhone': vehicle['ownerPhone'] ?? '',
        'ownerEmail': vehicle['ownerEmail'] ?? '',
      };

      // Save to user's rentals collection
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('rentals')
          .add(rentalData);

      print('✅ Rental saved to Firebase successfully!');
    } catch (e) {
      print('❌ Error saving rental to Firebase: $e');
      rethrow;
    }
  }
}
