// // lib/AITravelPlan/BuildTrip.dartimport 'dart:convert';
// import 'dart:convert';

// import 'package:allinone/AITravelPlan/GiminiService.dart';
// import 'package:allinone/Home.dart';
// import 'package:allinone/Services/firebase_service.dart';
// import 'package:flutter/material.dart';
// import 'package:allinone/Colors/Colors.dart';

// class AITripBuilder extends StatefulWidget {
//   final List<String> places; // Changed from String to List<String>
//   final String travelerType;
//   final DateTime startDate;
//   final DateTime endDate;
//   final String budgetType;

//   const AITripBuilder({
//     required this.places,
//     required this.travelerType,
//     required this.startDate,
//     required this.endDate,
//     required this.budgetType,
//     super.key,
//   });

//   @override
//   State<AITripBuilder> createState() => _AITripBuilderState();
// }

// class _AITripBuilderState extends State<AITripBuilder> {
//   Map<String, dynamic>? tripPlan;
//   bool isLoading = true;
//   bool isSaving = false;
//   String errorMessage = '';
//   String saveStatus = '';

//   @override
//   void initState() {
//     super.initState();
//     generateTripPlan();
//   }

//   Future<void> generateTripPlan() async {
//     try {
//       final String response = await GeminiService.generateTravelPlan(
//         places: widget.places, // Updated to pass list of places
//         travelerType: widget.travelerType,
//         startDate: widget.startDate,
//         endDate: widget.endDate,
//         budgetType: widget.budgetType,
//       );

//       // Add debug print to see the raw response
//       print("Raw response from Gemini: $response");
//       setState(() {
//         tripPlan = jsonDecode(response);
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         errorMessage = 'Failed to generate trip plan: $e';
//         isLoading = false;
//       });
//       print('Error details: $e');
//     }
//   }

//   Future<void> saveToFirebase() async {
//     if (tripPlan == null) return;

//     // Check if user is logged in
//     if (!FirebaseService.isUserLoggedIn()) {
//       setState(() {
//         saveStatus = 'Please login to save trips! 🔐';
//       });
//       return;
//     }

//     setState(() {
//       isSaving = true;
//       saveStatus = 'Saving...';
//     });

//     try {
//       final String itineraryJson = jsonEncode(tripPlan);
//       final int duration =
//           widget.endDate.difference(widget.startDate).inDays + 1;

//       await FirebaseService.saveItinerary(
//         itineraryJson: itineraryJson,
//         destination: widget.places.join(", "), // Convert list to string
//         travelerType: widget.travelerType,
//         budgetType: widget.budgetType,
//         duration: duration,
//         startDate: widget.startDate,
//         endDate: widget.endDate,
//       );

//       // Navigate immediately to home page
//       _navigateToHomePage();
//     } catch (e) {
//       setState(() {
//         saveStatus = 'Save failed: $e ❌';
//         isSaving = false;
//       });

//       Future.delayed(const Duration(seconds: 5), () {
//         if (mounted) {
//           setState(() {
//             saveStatus = '';
//           });
//         }
//       });
//     }
//   }

//   void _navigateToHomePage() {
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (context) => HomePage()),
//       (Route<dynamic> route) => false,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('', style: TextStyle(color: Colors.white)),
//       ),
//       body: isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(
//                     valueColor: AlwaysStoppedAnimation<Color>(
//                       AppColors.secondaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   SizedBox(
//                     width: 200,
//                     height: 200,
//                     child: Image.asset(
//                       'assets/loading.gif',
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                   Text(
//                     'Please wait...',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.secondaryColor,
//                     ),
//                   ),
//                   Text(
//                     'Generating your personalized trip plan...',
//                     style: TextStyle(fontSize: 16, color: Colors.grey[600]),
//                   ),
//                   if (saveStatus.isNotEmpty)
//                     Padding(
//                       padding: EdgeInsets.only(top: 20),
//                       child: Text(
//                         saveStatus,
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: saveStatus.contains('✅')
//                               ? Colors.green
//                               : Colors.red,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             )
//           : errorMessage.isNotEmpty
//           ? Center(
//               child: Text(
//                 'Error: $errorMessage',
//                 style: TextStyle(color: Colors.red),
//               ),
//             )
//           : SingleChildScrollView(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Your ${tripPlan?['duration']} ${tripPlan?['budget']} Trip to ${widget.places.join(" & ")}',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.primaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   if (tripPlan?['hotels'] != null &&
//                       (tripPlan!['hotels'] as List).isNotEmpty)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Hotels',
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         ..._buildHotelList(),
//                         SizedBox(height: 20),
//                       ],
//                     ),
//                   if (tripPlan?['itinerary'] != null &&
//                       (tripPlan!['itinerary'] as List).isNotEmpty)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Itinerary',
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         ..._buildItinerary(),
//                       ],
//                     ),
//                   if ((tripPlan?['hotels'] == null ||
//                           (tripPlan!['hotels'] as List).isEmpty) &&
//                       (tripPlan?['itinerary'] == null ||
//                           (tripPlan!['itinerary'] as List).isEmpty))
//                     Center(
//                       child: Text(
//                         'No trip plan information available',
//                         style: TextStyle(fontSize: 16, color: Colors.grey),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//       floatingActionButton:
//           (!isLoading && errorMessage.isEmpty && tripPlan != null)
//           ? FloatingActionButton(
//               onPressed: isSaving ? null : saveToFirebase,
//               backgroundColor: AppColors.secondaryColor,
//               tooltip: 'Save Trip',
//               child: isSaving
//                   ? CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation(Colors.white),
//                     )
//                   : Icon(Icons.save, color: Colors.white),
//             )
//           : null,
//     );
//   }

//   List<Widget> _buildHotelList() {
//     if (tripPlan?['hotels'] == null) {
//       return [Text('No hotel information available')];
//     }

//     return (tripPlan!['hotels'] as List).map<Widget>((hotel) {
//       return Card(
//         margin: EdgeInsets.only(bottom: 10),
//         child: ListTile(
//           title: Text(hotel['name'] ?? 'Unknown Hotel'),
//           subtitle: Text(hotel['address'] ?? ''),
//           trailing: Text(hotel['price'] ?? ''),
//         ),
//       );
//     }).toList();
//   }

//   List<Widget> _buildItinerary() {
//     if (tripPlan?['itinerary'] == null) {
//       return [Text('No itinerary information available')];
//     }

//     return (tripPlan!['itinerary'] as List).map<Widget>((dayPlan) {
//       return Card(
//         margin: EdgeInsets.only(bottom: 15),
//         child: Padding(
//           padding: EdgeInsets.all(12),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Day ${dayPlan['day']} - ${dayPlan['date']}',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 10),
//               if (dayPlan['activities'] != null &&
//                   (dayPlan['activities'] as List).isNotEmpty)
//                 ..._buildActivities(dayPlan['activities']),
//             ],
//           ),
//         ),
//       );
//     }).toList();
//   }

//   List<Widget> _buildActivities(List<dynamic> activities) {
//     return activities.map<Widget>((activity) {
//       return Padding(
//         padding: EdgeInsets.symmetric(vertical: 8),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               '${activity['time']}: ${activity['placeName']}',
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 4),
//             if (activity['placeDetails'] != null)
//               Text(activity['placeDetails'] ?? ''),
//             SizedBox(height: 4),
//             if (activity['duration'] != null)
//               Text('Duration: ${activity['duration']}'),
//             if (activity['travelTimeFromPrevious'] != null)
//               Text('Travel time: ${activity['travelTimeFromPrevious']}'),
//             Divider(),
//           ],
//         ),
//       );
//     }).toList();
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'package:allinone/AITravelPlan/GiminiService.dart';
import 'package:allinone/Home.dart';
import 'package:allinone/Services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';

class AITripBuilder extends StatefulWidget {
  final List<String> places;
  final String travelerType;
  final DateTime startDate;
  final DateTime endDate;
  final String budgetType;

  const AITripBuilder({
    required this.places,
    required this.travelerType,
    required this.startDate,
    required this.endDate,
    required this.budgetType,
    super.key,
  });

  @override
  State<AITripBuilder> createState() => _AITripBuilderState();
}

class _AITripBuilderState extends State<AITripBuilder> {
  Map<String, dynamic>? tripPlan;
  bool isLoading = true;
  bool isSaving = false;
  String errorMessage = '';
  String saveStatus = '';
  int currentLoadingImageIndex = 0;
  late Timer loadingImageTimer;
  final PageController _pageController = PageController();

  // List of loading images
  final List<String> loadingImages = [
    'assets/loading/loading1.jpg',
    'assets/loading/loading2.jpg',
    'assets/loading/loading3.jpg',
    'assets/loading/loading4.jpg',
    'assets/loading/loading5.jpg',
    'assets/loading/loading6.jpg',
    'assets/loading/loading7.jpg',
    'assets/loading/loading8.jpg',
    'assets/loading/loading9.jpg',
    'assets/loading/loading10.jpg',
    'assets/loading/loading11.jpg',
    'assets/loading/loading12.jpg',
  ];

  @override
  void initState() {
    super.initState();
    // Start the loading image rotation timer
    loadingImageTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          currentLoadingImageIndex =
              (currentLoadingImageIndex + 1) % loadingImages.length;
        });

        // Animate to next page with smooth transition
        if (_pageController.hasClients) {
          final nextPage =
              (_pageController.page!.toInt() + 1) % loadingImages.length;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeInOut,
          );
        }
      }
    });
    generateTripPlan();
  }

  @override
  void dispose() {
    loadingImageTimer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> generateTripPlan() async {
    try {
      final String response = await GeminiService.generateTravelPlan(
        places: widget.places,
        travelerType: widget.travelerType,
        startDate: widget.startDate,
        endDate: widget.endDate,
        budgetType: widget.budgetType,
      );

      print("Raw response from Gemini: $response");
      setState(() {
        tripPlan = jsonDecode(response);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to generate trip plan: $e';
        isLoading = false;
      });
      print('Error details: $e');
    }
  }

  Future<void> saveToFirebase() async {
    if (tripPlan == null) return;

    if (!FirebaseService.isUserLoggedIn()) {
      setState(() {
        saveStatus = 'Please login to save trips! 🔐';
      });
      return;
    }

    setState(() {
      isSaving = true;
      saveStatus = 'Saving...';
    });

    try {
      final String itineraryJson = jsonEncode(tripPlan);
      final int duration =
          widget.endDate.difference(widget.startDate).inDays + 1;

      await FirebaseService.saveItinerary(
        itineraryJson: itineraryJson,
        destination: widget.places.join(", "),
        travelerType: widget.travelerType,
        budgetType: widget.budgetType,
        duration: duration,
        startDate: widget.startDate,
        endDate: widget.endDate,
      );

      _navigateToHomePage();
    } catch (e) {
      setState(() {
        saveStatus = 'Save failed: $e ❌';
        isSaving = false;
      });

      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            saveStatus = '';
          });
        }
      });
    }
  }

  void _navigateToHomePage() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
      (Route<dynamic> route) => false,
    );
  }

  void _goBack() {
    _navigateToHomePage(); // Navigate to home page instead of just popping
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? _buildFullScreenLoading()
          : errorMessage.isNotEmpty
          ? Center(
              child: Text(
                'Error: $errorMessage',
                style: TextStyle(color: Colors.red),
              ),
            )
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 60), // Space for back button
                      Text(
                        'Your ${tripPlan?['duration']} ${tripPlan?['budget']} Trip to ${widget.places.join(" & ")}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 20),
                      if (tripPlan?['hotels'] != null &&
                          (tripPlan!['hotels'] as List).isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hotels',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10),
                            ..._buildHotelList(),
                            SizedBox(height: 20),
                          ],
                        ),
                      if (tripPlan?['itinerary'] != null &&
                          (tripPlan!['itinerary'] as List).isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Itinerary',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10),
                            ..._buildItinerary(),
                          ],
                        ),
                      if ((tripPlan?['hotels'] == null ||
                              (tripPlan!['hotels'] as List).isEmpty) &&
                          (tripPlan?['itinerary'] == null ||
                              (tripPlan!['itinerary'] as List).isEmpty))
                        Center(
                          child: Text(
                            'No trip plan information available',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      SizedBox(height: 80), // Space for FABs
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton:
          (!isLoading && errorMessage.isEmpty && tripPlan != null)
          ? Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Back button near save button
                FloatingActionButton(
                  mini: true,
                  onPressed: _goBack,
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: Icon(Icons.arrow_back, color: AppColors.primaryColor),
                  heroTag: 'back_button', // Unique hero tag
                ),
                SizedBox(width: 16),
                // Save button
                FloatingActionButton(
                  onPressed: isSaving ? null : saveToFirebase,
                  backgroundColor: AppColors.secondaryColor,
                  tooltip: 'Save Trip',
                  child: isSaving
                      ? CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        )
                      : Icon(Icons.save, color: Colors.white),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildFullScreenLoading() {
    return Stack(
      children: [
        // PageView for continuous circular image swapping
        PageView.builder(
          controller: _pageController,
          physics:
              const NeverScrollableScrollPhysics(), // Disable user scrolling
          itemCount:
              loadingImages.length * 100, // Large number for infinite loop
          itemBuilder: (context, index) {
            final imageIndex = index % loadingImages.length;
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(loadingImages[imageIndex]),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        ),

        // Dark overlay for better text visibility
        Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black.withOpacity(0.4),
        ),

        // Loading content positioned at the bottom
        Positioned(
          bottom: 50,
          left: 0,
          right: 0,
          child: Column(
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.secondaryColor,
                ),
                strokeWidth: 4,
              ),
              SizedBox(height: 20),
              Text(
                'Crafting Your Perfect Journey',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Analyzing ${widget.places.join(", ")}...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 5),
              Text(
                'Tailoring for ${widget.travelerType} travelers',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Optimizing for ${widget.budgetType} budget',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(loadingImages.length, (index) {
                  return Container(
                    width: 8,
                    height: 8,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: currentLoadingImageIndex == index
                          ? AppColors.secondaryColor
                          : Colors.white.withOpacity(0.5),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),

        // Back button at top left during loading
        Positioned(
          top: 40,
          left: 16,
          child: FloatingActionButton(
            mini: true,
            onPressed: _goBack,
            backgroundColor: Colors.white.withOpacity(0.9),
            child: Icon(Icons.arrow_back, color: AppColors.primaryColor),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildHotelList() {
    if (tripPlan?['hotels'] == null) {
      return [Text('No hotel information available')];
    }

    return (tripPlan!['hotels'] as List).map<Widget>((hotel) {
      return Card(
        margin: EdgeInsets.only(bottom: 10),
        child: ListTile(
          title: Text(hotel['name'] ?? 'Unknown Hotel'),
          subtitle: Text(hotel['address'] ?? ''),
          trailing: Text(hotel['price'] ?? ''),
        ),
      );
    }).toList();
  }

  List<Widget> _buildItinerary() {
    if (tripPlan?['itinerary'] == null) {
      return [Text('No itinerary information available')];
    }

    return (tripPlan!['itinerary'] as List).map<Widget>((dayPlan) {
      return Card(
        margin: EdgeInsets.only(bottom: 15),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Day ${dayPlan['day']} - ${dayPlan['date']}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              if (dayPlan['activities'] != null &&
                  (dayPlan['activities'] as List).isNotEmpty)
                ..._buildActivities(dayPlan['activities']),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildActivities(List<dynamic> activities) {
    return activities.map<Widget>((activity) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${activity['time']}: ${activity['placeName']}',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            if (activity['placeDetails'] != null)
              Text(activity['placeDetails'] ?? ''),
            SizedBox(height: 4),
            if (activity['duration'] != null)
              Text('Duration: ${activity['duration']}'),
            if (activity['travelTimeFromPrevious'] != null)
              Text('Travel time: ${activity['travelTimeFromPrevious']}'),
            Divider(),
          ],
        ),
      );
    }).toList();
  }
}
