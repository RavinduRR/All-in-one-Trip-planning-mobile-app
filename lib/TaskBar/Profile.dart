// import 'dart:ui';

// import 'package:allinone/CreateTrip/ManualTripList.dart';
// import 'package:allinone/Form/AddSos.dart';
// import 'package:allinone/Colors/Colors.dart';
// import 'package:allinone/TaskBar/profile/CreatePost.dart';
// import 'package:allinone/TaskBar/profile/MyCreation.dart';
// import 'package:allinone/Form/AddEvent.dart';
// import 'package:allinone/TaskBar/profile/Bookings.dart';
// import 'package:allinone/TaskBar/profile/TripHistory.dart';
// import 'package:allinone/Form/AddHotel.dart';
// import 'package:allinone/Form/AddVehical.dart';
// import 'package:allinone/CreateTrip/locationSearch.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ProfilePage extends StatefulWidget {
//   final String userId;

//   const ProfilePage({super.key, required this.userId});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   final List<String> _profileImages = [
//     'assets/profile/1.jpg',
//     'assets/profile/2.jpg',
//     'assets/profile/3.jpg',
//     'assets/profile/4.jpg',
//     'assets/profile/5.jpg',
//     'assets/profile/6.jpg',
//     'assets/profile/7.jpg',
//     'assets/profile/8.jpg',
//   ];

//   Future<Map<String, dynamic>?> _getUserData() async {
//     DocumentSnapshot doc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(widget.userId)
//         .get();
//     return doc.data() as Map<String, dynamic>?;
//   }

//   Future<void> _updateProfileImage(String imagePath) async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(widget.userId)
//           .update({
//             'profileImage': imagePath,
//             'updatedAt': FieldValue.serverTimestamp(),
//           });

//       // Update local state
//       setState(() {});

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Profile picture updated!')));
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to update profile picture: $e')),
//       );
//     }
//   }

//   void _showImageSelectionDialog(BuildContext context, String currentImage) {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         backgroundColor: const Color.fromARGB(240, 255, 255, 255),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//           child: Container(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   'Choose Profile Picture',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 16),
//                 SizedBox(
//                   width: double.maxFinite,
//                   height: 400,
//                   child: GridView.builder(
//                     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 3,
//                       crossAxisSpacing: 10,
//                       mainAxisSpacing: 10,
//                     ),
//                     itemCount: _profileImages.length,
//                     itemBuilder: (context, index) {
//                       final imagePath = _profileImages[index];
//                       final isSelected = currentImage == imagePath;

//                       return GestureDetector(
//                         onTap: () {
//                           _updateProfileImage(imagePath);
//                           Navigator.pop(context);
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: isSelected
//                                 ? Border.all(color: Colors.blue, width: 3)
//                                 : null,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Image.asset(imagePath, fit: BoxFit.cover),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//                 SizedBox(height: 16),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text('Cancel'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showAddOptionsDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         backgroundColor: const Color.fromARGB(240, 255, 255, 255),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//           child: Container(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   'Add New',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 16),
//                 ListTile(
//                   leading: Icon(Icons.hotel, color: Colors.blue),
//                   title: Text('Add Hotel'),
//                   onTap: () {
//                     Navigator.pop(context);
//                     _navigateToAddHotel(context);
//                   },
//                 ),
//                 Divider(),
//                 ListTile(
//                   leading: Icon(Icons.event, color: Colors.green),
//                   title: Text('Add Event'),
//                   onTap: () {
//                     Navigator.pop(context);
//                     _navigateToAddEvent(context);
//                   },
//                 ),
//                 Divider(),
//                 ListTile(
//                   leading: Icon(Icons.taxi_alert, color: Colors.green),
//                   title: Text('Add Vehicale for Rent'),
//                   onTap: () {
//                     Navigator.pop(context);
//                     _navigateToAddVehical(context);
//                   },
//                 ),
//                 // ListTile(
//                 //   leading: Icon(Icons.taxi_alert, color: Colors.green),
//                 //   title: Text('Add Vehicale for Rent'),
//                 //   onTap: () {
//                 //     Navigator.pop(context);
//                 //     _navigateToAddSos(context);
//                 //   },
//                 // ),
//                 SizedBox(height: 16),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text('Cancel'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currentUser = FirebaseAuth.instance.currentUser;

//     return Scaffold(
//       backgroundColor: AppColors.primaryLightColor,

//       body: Container(
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage("assets/Homebg.png"),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
//           child: Container(
//             color: Colors.black.withOpacity(0.1),
//             child: Stack(
//               children: [
//                 // Main Content
//                 FutureBuilder<Map<String, dynamic>?>(
//                   future: _getUserData(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return Center(
//                         child: CircularProgressIndicator(
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             const Color.fromARGB(200, 255, 255, 255),
//                           ),
//                         ),
//                       );
//                     }

//                     if (!snapshot.hasData || snapshot.data == null) {
//                       return Center(
//                         child: Text(
//                           'No profile data found.',
//                           style: TextStyle(color: Colors.white, fontSize: 16),
//                         ),
//                       );
//                     }

//                     final data = snapshot.data!;
//                     final username = data['username'] ?? 'User';
//                     final email = data['email'] ?? currentUser?.email ?? '';
//                     final profileImage =
//                         data['profileImage'] ?? _profileImages[0];

//                     return SingleChildScrollView(
//                       child: Column(
//                         children: [
//                           // Profile Header Section
//                           _buildProfileHeader(
//                             profileImage,
//                             username,
//                             email,
//                             context,
//                           ),

//                           const SizedBox(height: 24),

//                           // Menu Sections
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 16),
//                             child: Column(
//                               children: [
//                                 _buildMenuSection(
//                                   title: 'Add Post',
//                                   icon: Icons.post_add,
//                                   onTap: () async =>
//                                       await _showCreatePostDialog(context),
//                                 ),
//                                 _buildMenuSection(
//                                   title: 'My Bookings',
//                                   icon: Icons.book_rounded,
//                                   onTap: () => _navigateToBookings(context),
//                                 ),
//                                 _buildMenuSection(
//                                   title: 'Trip History',
//                                   icon: Icons.card_travel,
//                                   onTap: () => _navigateToTrips(context),
//                                 ),
//                                 _buildMenuSection(
//                                   title: 'Add Hotel, Events',
//                                   icon: Icons.add,
//                                   onTap: () => _showAddOptionsDialog(context),
//                                 ),
//                                 _buildMenuSection(
//                                   title: 'My creations',
//                                   icon: Icons.help_center,
//                                   onTap: () => _navigateToMyCreation(context),
//                                 ),
//                                 _buildMenuSection(
//                                   title: 'Help & Support',
//                                   icon: Icons.help_center,
//                                   onTap: () => _navigateToSupport(context),
//                                 ),
//                                 _buildMenuSection(
//                                   title: 'Search',
//                                   icon: Icons.help_center,
//                                   onTap: () => _navigateToLocatoion(context),
//                                 ),
//                               ],
//                             ),
//                           ),

//                           const SizedBox(height: 20),

//                           // Logout Button
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 16),
//                             child: SizedBox(
//                               width: double.infinity,
//                               child: ElevatedButton(
//                                 onPressed: () => _showLogoutDialog(context),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.red.withOpacity(0.8),
//                                   foregroundColor: Colors.white,
//                                   padding: const EdgeInsets.symmetric(
//                                     vertical: 16,
//                                   ),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                 ),
//                                 child: const Text('Logout'),
//                               ),
//                             ),
//                           ),

//                           const SizedBox(height: 20),
//                         ],
//                       ),
//                     );
//                   },
//                 ),

//                 // Back Button in top-left corner
//                 Positioned(
//                   top: 40,
//                   left: 16,
//                   child: Container(
//                     child: IconButton(
//                       icon: Icon(
//                         Icons.arrow_back_ios_new,
//                         color: const Color.fromARGB(255, 255, 255, 255),
//                       ),
//                       onPressed: () => Navigator.of(context).pop(),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProfileHeader(
//     String profileImage,
//     String username,
//     String email,
//     BuildContext context,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       margin: const EdgeInsets.only(
//         top: 60,
//       ), // Added margin to avoid overlap with back button
//       decoration: BoxDecoration(
//         color: AppColors.transparent,
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(30),
//           bottomRight: Radius.circular(30),
//           topLeft: Radius.circular(30),
//           topRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         children: [
//           // Profile Picture with edit option
//           GestureDetector(
//             onTap: () => _showImageSelectionDialog(context, profileImage),
//             child: Stack(
//               children: [
//                 CircleAvatar(
//                   radius: 50,
//                   backgroundColor: Colors.blue[100],
//                   backgroundImage: AssetImage(profileImage),
//                 ),
//                 Positioned(
//                   bottom: 0,
//                   right: 0,
//                   child: Container(
//                     padding: EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: Colors.blue,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(Icons.edit, color: Colors.white, size: 16),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 16),

//           // User Name
//           Text(
//             username,
//             style: const TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),

//           const SizedBox(height: 8),

//           // Email
//           Text(email, style: TextStyle(fontSize: 16, color: Colors.grey[600])),

//           const SizedBox(height: 16),

//           // Edit Profile Button
//           OutlinedButton(
//             onPressed: () => _showImageSelectionDialog(context, profileImage),
//             style: OutlinedButton.styleFrom(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               side: BorderSide(color: Colors.blue.shade300),
//             ),
//             child: const Text('Change Profile Picture'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMenuSection({
//     required String title,
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       color: AppColors.transparent,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: ListTile(
//         leading: Container(
//           width: 40,
//           height: 40,
//           decoration: BoxDecoration(
//             color: Colors.blue[50],
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, color: Colors.blue, size: 20),
//         ),
//         title: Text(
//           title,
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//         ),
//         trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//         onTap: onTap,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       ),
//     );
//   }

//   void _navigateToBookings(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => UserBookingsPage()),
//     );
//   }

//   // Add this method to your _ProfilePageState class
//   Future<void> _showCreatePostDialog(BuildContext context) async {
//     final userData = await _getCurrentUserData();
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white.withOpacity(0.9),
//       builder: (context) => BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//         child: CreatePostDialog(userId: widget.userId, userData: userData),
//       ),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(20),
//           topRight: Radius.circular(20),
//         ),
//       ),
//     );
//   }

//   Future<Map<String, dynamic>> _getCurrentUserData() async {
//     DocumentSnapshot doc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(widget.userId)
//         .get();
//     return doc.data() as Map<String, dynamic>;
//   }

//   void _navigateToTrips(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => TripsPage(userId: widget.userId)),
//     );
//   }

//   void _navigateToAddHotel(BuildContext context) {
//     // Navigate to Add Hotel page
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => AddHotelForm(
//           onSubmit: (hotelData) {
//             setState(() {});
//           },
//         ),
//       ),
//     );
//   }

//   void _navigateToAddEvent(BuildContext context) {
//     // Navigate to Add Event page
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => AddEventForm(
//           onSubmit: (eventData) {
//             // Optional: Handle the submitted data
//             print('Event created: $eventData');
//           },
//         ),
//       ),
//     );
//   }

//   void _navigateToAddVehical(BuildContext context) {
//     // Navigate to Add Event page
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => AddRentalVehicleForm(
//           onSubmit: (eventData) {
//             // Optional: Handle the submitted data
//             print('Event created: $eventData');
//           },
//         ),
//       ),
//     );
//   }

//   // void _navigateToAddSos(BuildContext context) {
//   //   // Navigate to Add Event page
//   //   Navigator.push(
//   //     context,
//   //     MaterialPageRoute(
//   //       builder: (context) => AddEmergencyContactForm(
//   //         onSubmit: (eventData) {
//   //           // Optional: Handle the submitted data
//   //           print('Event created: $eventData');
//   //         },
//   //       ),
//   //     ),
//   //   );
//   // }

//   void _navigateToLocatoion(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ManualTripsListPage()),
//     );
//   }

//   void _navigateToSupport(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => SupportPage()),
//     );
//   }

//   void _navigateToMyCreation(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => MyCreationsPage()),
//     );
//   }

//   void _showLogoutDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         backgroundColor: Colors.white.withOpacity(0.9),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//           child: Container(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   'Logout',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 16),
//                 Text('Are you sure you want to logout?'),
//                 SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     TextButton(
//                       onPressed: () => Navigator.pop(context),
//                       child: Text('Cancel'),
//                     ),
//                     SizedBox(width: 10),
//                     TextButton(
//                       onPressed: () {
//                         FirebaseAuth.instance.signOut();
//                         Navigator.popUntil(context, (route) => route.isFirst);
//                       },
//                       child: Text(
//                         'Logout',
//                         style: TextStyle(color: Colors.red),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class SupportPage extends StatelessWidget {
//   const SupportPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Help & Support')),
//       body: Container(
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage("assets/Homebg.png"),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
//           child: Container(
//             color: Colors.black.withOpacity(0.2),
//             child: Center(
//               child: Container(
//                 padding: EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.85),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   'Support Page Content',
//                   style: TextStyle(fontSize: 18),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:ui';

import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:allinone/Colors/ThemeToggle.dart';
import 'package:allinone/CreateTrip/ManualTripList.dart';
import 'package:allinone/Form/AddSos.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:allinone/TaskBar/profile/CreatePost.dart';
import 'package:allinone/TaskBar/profile/MyCreation.dart';
import 'package:allinone/Form/AddEvent.dart';
import 'package:allinone/TaskBar/profile/Bookings.dart';
import 'package:allinone/TaskBar/profile/Support.dart';
import 'package:allinone/TaskBar/profile/TripHistory.dart';
import 'package:allinone/Form/AddHotel.dart';
import 'package:allinone/Form/AddVehical.dart';
import 'package:allinone/CreateTrip/locationSearch.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  final String userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final List<String> _profileImages = [
    'assets/profile/1.jpg',
    'assets/profile/2.jpg',
    'assets/profile/3.jpg',
    'assets/profile/4.jpg',
    'assets/profile/5.jpg',
    'assets/profile/6.jpg',
    'assets/profile/7.jpg',
    'assets/profile/8.jpg',
  ];

  Future<Map<String, dynamic>?> _getUserData() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();
    return doc.data() as Map<String, dynamic>?;
  }

  Future<void> _updateProfileImage(String imagePath) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({
            'profileImage': imagePath,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      // Update local state
      setState(() {});

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Profile picture updated!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile picture: $e')),
      );
    }
  }

  void _showImageSelectionDialog(BuildContext context, String currentImage) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color.fromARGB(240, 255, 255, 255),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Choose Profile Picture',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.maxFinite,
                  height: 400,
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _profileImages.length,
                    itemBuilder: (context, index) {
                      final imagePath = _profileImages[index];
                      final isSelected = currentImage == imagePath;

                      return GestureDetector(
                        onTap: () {
                          _updateProfileImage(imagePath);
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: isSelected
                                ? Border.all(color: Colors.blue, width: 3)
                                : null,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset(imagePath, fit: BoxFit.cover),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddOptionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color.fromARGB(240, 255, 255, 255),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add New',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                ListTile(
                  leading: Icon(Icons.hotel, color: Colors.blue),
                  title: Text('Add Hotel'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToAddHotel(context);
                  },
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.event, color: Colors.green),
                  title: Text('Add Event'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToAddEvent(context);
                  },
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.taxi_alert, color: Colors.green),
                  title: Text('Add Vehicale for Rent'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToAddVehical(context);
                  },
                ),
                // ListTile(
                //   leading: Icon(Icons.taxi_alert, color: Colors.green),
                //   title: Text('Add Vehicale for Rent'),
                //   onTap: () {
                //     Navigator.pop(context);
                //     _navigateToAddSos(context);
                //   },
                // ),
                SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.primaryLightColor,

      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/Homebg.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Container(
            color: Colors.black.withOpacity(0.1),
            child: Stack(
              children: [
                // Main Content
                FutureBuilder<Map<String, dynamic>?>(
                  future: _getUserData(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            const Color.fromARGB(200, 255, 255, 255),
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data == null) {
                      return Center(
                        child: Text(
                          'No profile data found.',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      );
                    }

                    final data = snapshot.data!;
                    final username = data['username'] ?? 'User';
                    final email = data['email'] ?? currentUser?.email ?? '';
                    final profileImage =
                        data['profileImage'] ?? _profileImages[0];

                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          // Profile Header Section
                          _buildProfileHeader(
                            profileImage,
                            username,
                            email,
                            context,
                            themeProvider,
                          ),

                          const SizedBox(height: 24),

                          // Menu Sections
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                _buildMenuSection(
                                  title: 'Add Post',
                                  icon: Icons.post_add,
                                  onTap: () async =>
                                      await _showCreatePostDialog(context),
                                  themeProvider: themeProvider,
                                ),
                                _buildMenuSection(
                                  title: 'My Bookings',
                                  icon: Icons.book_rounded,
                                  onTap: () => _navigateToBookings(context),
                                  themeProvider: themeProvider,
                                ),
                                _buildMenuSection(
                                  title: 'Trip History',
                                  icon: Icons.card_travel,
                                  onTap: () => _navigateToTrips(context),
                                  themeProvider: themeProvider,
                                ),
                                _buildMenuSection(
                                  title: 'Add Hotel, Events',
                                  icon: Icons.add,
                                  onTap: () => _showAddOptionsDialog(context),
                                  themeProvider: themeProvider,
                                ),
                                _buildMenuSection(
                                  title: 'My creations',
                                  icon: Icons.help_center,
                                  onTap: () => _navigateToMyCreation(context),
                                  themeProvider: themeProvider,
                                ),
                                _buildMenuSection(
                                  title: 'Help & Support',
                                  icon: Icons.help_center,
                                  onTap: () => _navigateToSupport(context),
                                  themeProvider: themeProvider,
                                ),
                                _buildMenuSection(
                                  title: 'Ravindu',
                                  icon: Icons.help_center,
                                  onTap: () => _navigateToSupport(context),
                                  themeProvider: themeProvider,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Logout Button
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => _showLogoutDialog(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withOpacity(0.8),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Logout'),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  },
                ),

                // Back Button in top-left corner
                Positioned(
                  top: 40,
                  left: 16,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: const Color.fromARGB(255, 255, 255, 255),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),

                // Use the global ThemeToggle instead of local button
                Positioned(top: 40, right: 16, child: ThemeToggle()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    String profileImage,
    String username,
    String email,
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(top: 60),
      decoration: BoxDecoration(
        color: themeProvider.useTransparentMode
            ? AppColors.transparent
            : AppColors.solidWhite,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // Profile Picture with edit option
          GestureDetector(
            onTap: () => _showImageSelectionDialog(context, profileImage),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue[100],
                  backgroundImage: AssetImage(profileImage),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.edit, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // User Name
          Text(
            username,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 8),

          // Email
          Text(email, style: TextStyle(fontSize: 16, color: Colors.grey[600])),

          const SizedBox(height: 16),

          // Edit Profile Button
          OutlinedButton(
            onPressed: () => _showImageSelectionDialog(context, profileImage),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: BorderSide(color: Colors.blue.shade300),
            ),
            child: const Text('Change Profile Picture'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required ThemeProvider themeProvider,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      color: themeProvider.useTransparentMode
          ? AppColors.transparent
          : AppColors.solidWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.blue, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  void _navigateToBookings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => UserBookingsPage()),
    );
  }

  // Add this method to your _ProfilePageState class
  Future<void> _showCreatePostDialog(BuildContext context) async {
    final userData = await _getCurrentUserData();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color.fromARGB(0, 255, 255, 255),
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: CreatePostDialog(userId: widget.userId, userData: userData),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _getCurrentUserData() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();
    return doc.data() as Map<String, dynamic>;
  }

  void _navigateToTrips(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TripsPage(userId: widget.userId)),
    );
  }

  void _navigateToAddHotel(BuildContext context) {
    // Navigate to Add Hotel page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddHotelForm(
          onSubmit: (hotelData) {
            setState(() {});
          },
        ),
      ),
    );
  }

  void _navigateToAddEvent(BuildContext context) {
    // Navigate to Add Event page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventForm(
          onSubmit: (eventData) {
            // Optional: Handle the submitted data
            print('Event created: $eventData');
          },
        ),
      ),
    );
  }

  void _navigateToAddVehical(BuildContext context) {
    // Navigate to Add Event page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddRentalVehicleForm(
          onSubmit: (eventData) {
            // Optional: Handle the submitted data
            print('Event created: $eventData');
          },
        ),
      ),
    );
  }

  // void _navigateToAddSos(BuildContext context) {
  //   // Navigate to Add Event page
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => AddEmergencyContactForm(
  //         onSubmit: (eventData) {
  //           // Optional: Handle the submitted data
  //           print('Event created: $eventData');
  //         },
  //       ),
  //     ),
  //   );
  // }

  void _navigateToSupport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SupportPage()),
    );
  }

  void _navigateToMyCreation(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MyCreationsPage()),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white.withOpacity(0.9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Logout',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                Text('Are you sure you want to logout?'),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                    ),
                    SizedBox(width: 10),
                    TextButton(
                      onPressed: () {
                        FirebaseAuth.instance.signOut();
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      child: Text(
                        'Logout',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
