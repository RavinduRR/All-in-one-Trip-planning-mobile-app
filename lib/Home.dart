// import 'package:allinone/AITravelPlan/SearchPlace.dart';
// import 'package:allinone/Auth/LoginScreen.dart';
// import 'package:allinone/Colors/Colors.dart';
// import 'package:allinone/Components/Header.dart';
// import 'package:allinone/Components/Taskbar.dart';
// import 'package:allinone/Components/trip_card.dart';
// import 'package:allinone/Components/weather_time_card.dart';
// import 'package:allinone/CreateTrip/locationSearch.dart';
// import 'package:allinone/quickAction/Events.dart';
// import 'package:allinone/quickAction/Restaurants.dart';
// import 'package:allinone/quickAction/Transport.dart';
// import 'package:allinone/quickAction/quick_actions.dart';
// import 'package:allinone/TripDetailScreen/TripDetailPage.dart';
// import 'package:allinone/quickAction/SriLankaHotelsPage.dart';
// import 'package:allinone/sos.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'dart:ui'; // Import for ImageFilter.blur

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   final User? _user = FirebaseAuth.instance.currentUser;
//   late Stream<User?> _authStateChanges;
//   TextEditingController searchController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _authStateChanges = FirebaseAuth.instance.authStateChanges();
//   }

//   void _handleQuickAction(String action) {
//     // Handle quick action selection
//     print('Quick action selected: $action');

//     // You can navigate to different pages based on the action
//     switch (action) {
//       case 'Hotels':
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => HotelsPage()),
//         );
//         break;
//       case 'Activities':
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => EventsPage()),
//         );
//         break;
//       case 'Transport':
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => RentalVehiclesPage()),
//         );
//         break;
//       case 'Restaurants':
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => RestaurantsMapScreen()),
//         );
//         break;
//     }

//     // Show a snackbar for demo
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$action selected'),
//         duration: const Duration(milliseconds: 500),
//       ),
//     );
//   }

//   void _showSearchOptions(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (BuildContext context) {
//         return BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.9),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(25.0),
//                 topRight: Radius.circular(25.0),
//               ),
//             ),
//             padding: const EdgeInsets.all(20.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Drag indicator
//                 Container(
//                   width: 40,
//                   height: 5,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[400],
//                     borderRadius: BorderRadius.circular(2.5),
//                   ),
//                 ),
//                 const SizedBox(height: 20),

//                 // Title
//                 const Text(
//                   'Create a Trip',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Color.fromARGB(255, 160, 183, 236),
//                   ),
//                 ),
//                 const SizedBox(height: 15),

//                 // Option 1: Build with AI
//                 _buildOptionCard(
//                   context,
//                   icon: Icons.auto_awesome,
//                   title: 'Build with AI',
//                   subtitle: 'Let AI create a personalized trip for you',
//                   onTap: () {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => SearchPlace()),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 15),

//                 // Option 2: Create manually
//                 _buildOptionCard(
//                   context,
//                   icon: Icons.edit,
//                   title: 'Create Manually',
//                   subtitle: 'Build your trip step by step',
//                   onTap: () {
//                     Navigator.pop(context);
//                     // Navigate to manual trip creation page
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => AttractionsMapScreen(),
//                       ),
//                     );
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Manual trip creation selected')),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildOptionCard(
//     BuildContext context, {
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required VoidCallback onTap,
//   }) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(15.0),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Row(
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: const Color.fromARGB(
//                     255,
//                     160,
//                     183,
//                     236,
//                   ).withOpacity(0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   icon,
//                   color: const Color.fromARGB(255, 160, 183, 236),
//                   size: 28,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       subtitle,
//                       style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//                     ),
//                   ],
//                 ),
//               ),
//               const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(255, 160, 183, 236),
//       body: Stack(
//         children: [
//           // Background image that covers entire screen
//           Container(
//             decoration: BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage("assets/Homebg.png"),
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),

//           // Blur overlay for main content
//           BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
//             child: Container(
//               color: Colors.black.withOpacity(0.2),
//               child: StreamBuilder<User?>(
//                 stream: _authStateChanges,
//                 builder: (context, authSnapshot) {
//                   if (authSnapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final currentUser = authSnapshot.data;

//                   if (currentUser == null) {
//                     return _buildNotSignedInUI();
//                   }

//                   return Column(
//                     children: [
//                       Header(),
//                       _buildSearchField(context),
//                       Expanded(
//                         child: SingleChildScrollView(
//                           child: Column(
//                             children: [
//                               // Weather and Time Cards
//                               const WeatherTimeCard(),

//                               // Trip List
//                               _buildTripsList(currentUser),

//                               // Quick Actions
//                               QuickActions(
//                                 onActionSelected: _handleQuickAction,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ),
//           // In your HomePage build method, inside the Stack:
//           Positioned(
//             bottom: 8, // Adjust based on your taskbar height
//             right: 20,
//             child: FloatingActionButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const SOSPage()),
//                 );
//               },
//               backgroundColor: Colors.red,
//               child: const Icon(Icons.emergency, color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: ClipRRect(
//         // Clip the curved corners of the Taskbar
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(20.0),
//           topRight: Radius.circular(20.0),
//         ),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(
//             sigmaX: 5,
//             sigmaY: 5,
//           ), // Apply blur to Taskbar area too
//           child: Container(
//             color: Colors.black.withOpacity(0.1), // Light overlay for Taskbar
//             child: Taskbar(
//               currentIndex: 0,
//               onTabSelected: (index) {
//                 // Handle navigation
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSearchField(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(
//         top: 10.0,
//         left: 20.0,
//         right: 20.0,
//         bottom: 1.0,
//       ),
//       child: GestureDetector(
//         onTap: () {
//           _showSearchOptions(context);
//         },
//         child: AbsorbPointer(
//           child: TextField(
//             controller: searchController,
//             decoration: InputDecoration(
//               hintText: 'Place to Go...',
//               prefixIcon: const Icon(Icons.search_outlined),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(35.0),
//                 borderSide: BorderSide.none,
//               ),
//               filled: true,
//               fillColor: AppColors.transparent,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTripsList(User user) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('users')
//           .doc(user.uid)
//           .collection('itineraries')
//           .orderBy('createdAt', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Padding(
//             padding: EdgeInsets.all(20.0),
//             child: Center(child: CircularProgressIndicator()),
//           );
//         }

//         if (snapshot.hasError) {
//           return Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Center(
//               child: Text(
//                 "Error: ${snapshot.error}",
//                 style: const TextStyle(color: Colors.red),
//               ),
//             ),
//           );
//         }

//         if (!snapshot.hasData ||
//             snapshot.data == null ||
//             snapshot.data!.docs.isEmpty) {
//           return const Padding(
//             padding: EdgeInsets.all(16.0),
//             child: Center(
//               child: Text(
//                 "No trips found",
//                 style: TextStyle(color: Colors.white, fontSize: 16),
//               ),
//             ),
//           );
//         }

//         final trips = snapshot.data!.docs;

//         return Column(
//           children: [
//             // Show only the first trip and force it to be ongoing
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: TripCard(
//                 tripData: trips[0].data() as Map<String, dynamic>,
//                 documentId: trips[0].id,
//                 forceOngoing: true,
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => TripDetailPage(
//                         tripData: trips[0].data() as Map<String, dynamic>,
//                         tripId: trips[0].id,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),

//             // Show carousel indicator if more than 1 trip
//             if (trips.length > 1)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 16),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     for (int i = 0; i < trips.length; i++)
//                       Container(
//                         width: 8,
//                         height: 8,
//                         margin: const EdgeInsets.symmetric(horizontal: 4),
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: i == 0
//                               ? const Color.fromARGB(255, 160, 183, 236)
//                               : Colors.grey[300],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildNotSignedInUI() {
//     return Column(
//       children: [
//         Header(),
//         _buildSearchField(context),
//         Expanded(
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
//                 const SizedBox(height: 20),
//                 const Text(
//                   'Please Sign In',
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   'Sign in to view and manage your trips',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.white.withOpacity(0.8),
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 30),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => LoginScreen()),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white.withOpacity(0.9),
//                     foregroundColor: const Color.fromARGB(255, 160, 183, 236),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 32,
//                       vertical: 16,
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(25),
//                     ),
//                   ),
//                   child: const Text(
//                     'Sign In',
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:allinone/AITravelPlan/SearchPlace.dart';
import 'package:allinone/Auth/LoginScreen.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:allinone/Components/Header.dart';
import 'package:allinone/Components/Taskbar.dart';
import 'package:allinone/Components/trip_card.dart';
import 'package:allinone/Components/weather_time_card.dart';
import 'package:allinone/CreateTrip/ManualTripCard.dart';
import 'package:allinone/CreateTrip/ManualTripDetail.dart';
import 'package:allinone/CreateTrip/locationSearch.dart';
import 'package:allinone/quickAction/Events.dart';
import 'package:allinone/quickAction/Restaurants.dart';
import 'package:allinone/quickAction/Transport.dart';
import 'package:allinone/quickAction/quick_actions.dart';
import 'package:allinone/TripDetailScreen/TripDetailPage.dart';
import 'package:allinone/quickAction/SriLankaHotelsPage.dart';
import 'package:allinone/sos.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:provider/provider.dart'; // Import for ImageFilter.blur

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final User? _user = FirebaseAuth.instance.currentUser;
  late Stream<User?> _authStateChanges;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _authStateChanges = FirebaseAuth.instance.authStateChanges();
  }

  void _handleQuickAction(String action) {
    // Handle quick action selection
    print('Quick action selected: $action');

    // You can navigate to different pages based on the action
    switch (action) {
      case 'Hotels':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HotelsPage()),
        );
        break;
      case 'Activities':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EventsPage()),
        );
        break;
      case 'Transport':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RentalVehiclesPage()),
        );
        break;
      case 'Restaurants':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RestaurantsMapScreen()),
        );
        break;
    }

    // Show a snackbar for demo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$action selected'),
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _showSearchOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.transparent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25.0),
                topRight: Radius.circular(25.0),
              ),
            ),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag indicator
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                const Text(
                  'Create a Trip',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(200, 10, 48, 136),
                  ),
                ),
                const SizedBox(height: 15),

                // Option 1: Build with AI
                _buildOptionCard(
                  context,
                  icon: Icons.auto_awesome,
                  title: 'Build with AI',
                  subtitle: 'Let AI create a personalized trip for you',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SearchPlace()),
                    );
                  },
                ),
                const SizedBox(height: 15),

                // Option 2: Create manually
                _buildOptionCard(
                  context,
                  icon: Icons.edit,
                  title: 'Create Manually',
                  subtitle: 'Build your trip step by step',
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to manual trip creation page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AttractionsMapScreen(),
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Manual trip creation selected')),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(
                    255,
                    160,
                    183,
                    236,
                  ).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: const Color.fromARGB(255, 160, 183, 236),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 160, 183, 236),
      body: Stack(
        children: [
          // Background image that covers entire screen
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/Homebg.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Blur overlay for main content
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(
              color: Colors.black.withOpacity(0.2),
              child: StreamBuilder<User?>(
                stream: _authStateChanges,
                builder: (context, authSnapshot) {
                  if (authSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final currentUser = authSnapshot.data;

                  if (currentUser == null) {
                    return _buildNotSignedInUI();
                  }

                  return Column(
                    children: [
                      Header(),
                      _buildSearchField(context),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Weather and Time Cards
                              const WeatherTimeCard(),

                              // Trip List - AI Trips
                              _buildAITripsList(currentUser),

                              // Trip List - Manual Trips
                              _buildManualTripsList(currentUser),

                              // Quick Actions
                              QuickActions(
                                onActionSelected: _handleQuickAction,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          // In your HomePage build method, inside the Stack:
          Positioned(
            bottom: 8, // Adjust based on your taskbar height
            right: 20,
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SOSPage()),
                );
              },
              backgroundColor: Colors.red,
              child: const Icon(Icons.emergency, color: Colors.white),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClipRRect(
        // Clip the curved corners of the Taskbar
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 5,
            sigmaY: 5,
          ), // Apply blur to Taskbar area too
          child: Container(
            color: Colors.black.withOpacity(0.1), // Light overlay for Taskbar
            child: Taskbar(
              currentIndex: 0,
              onTabSelected: (index) {
                // Handle navigation
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Padding(
      padding: const EdgeInsets.only(
        top: 10.0,
        left: 20.0,
        right: 20.0,
        bottom: 1.0,
      ),
      child: GestureDetector(
        onTap: () {
          _showSearchOptions(context);
        },
        child: AbsorbPointer(
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Place to Go...',
              prefixIcon: const Icon(Icons.search_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(35.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: themeProvider.useTransparentMode
                  ? AppColors.transparent
                  : AppColors.solidWhite,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAITripsList(User user) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data == null ||
            snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink(); // Return empty widget if no AI trips
        }

        final trips = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title for AI trips
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'AI Generated Trips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            // Show only the first AI trip and force it to be ongoing
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TripCard(
                tripData: trips[0].data() as Map<String, dynamic>,
                documentId: trips[0].id,
                forceOngoing: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TripDetailPage(
                        tripData: trips[0].data() as Map<String, dynamic>,
                        tripId: trips[0].id,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Show carousel indicator if more than 1 AI trip
            if (trips.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < trips.length; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0
                              ? const Color.fromARGB(255, 160, 183, 236)
                              : Colors.grey[300],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildManualTripsList(User user) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('createitineraries')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(10.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                "Error loading manual trips: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data == null ||
            snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink(); // Return empty widget if no manual trips
        }

        final trips = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title for manual trips
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'Manual Trips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            // Show only the first manual trip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ManualTripCard(
                tripData: trips[0].data() as Map<String, dynamic>,
                documentId: trips[0].id,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManualTripDetailPage(
                        tripData: trips[0].data() as Map<String, dynamic>,
                        tripId: trips[0].id,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Show carousel indicator if more than 1 manual trip
            if (trips.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < trips.length; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0
                              ? const Color.fromARGB(255, 160, 183, 236)
                              : Colors.grey[300],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildNotSignedInUI() {
    return Column(
      children: [
        Header(),
        _buildSearchField(context),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 20),
                const Text(
                  'Please Sign In',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sign in to view and manage your trips',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    foregroundColor: const Color.fromARGB(255, 160, 183, 236),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
