// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:allinone/Colors/Colors.dart';

// class DayPlanPage extends StatefulWidget {
//   final Map<String, dynamic> dayData;
//   final int dayNumber;
//   final Map<String, dynamic> tripData;

//   const DayPlanPage({
//     required this.dayData,
//     required this.dayNumber,
//     required this.tripData,
//     super.key,
//   });

//   @override
//   State<DayPlanPage> createState() => _DayPlanPageState();
// }

// class _DayPlanPageState extends State<DayPlanPage> {
//   final Map<String, bool> _completedActivities = {};
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadCompletedActivities();
//   }

//   // Load completed activities from SharedPreferences
//   Future<void> _loadCompletedActivities() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final activities = widget.dayData['activities'] as List<dynamic>? ?? [];

//       for (int i = 0; i < activities.length; i++) {
//         final activityKey = _getActivityKey(i);
//         final isCompleted = prefs.getBool(activityKey) ?? false;
//         _completedActivities[activityKey] = isCompleted;
//       }
//     } catch (e) {
//       print('Error loading completed activities: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // Generate a unique key for each activity
//   String _getActivityKey(int index) {
//     final dateStr = widget.dayData['date'] as String? ?? '';
//     return 'completed_${widget.tripData['destination']}_${dateStr}_activity_$index';
//   }

//   // Toggle activity completion status
//   Future<void> _toggleActivityCompletion(int index) async {
//     final activityKey = _getActivityKey(index);
//     final newValue = !(_completedActivities[activityKey] ?? false);

//     setState(() {
//       _completedActivities[activityKey] = newValue;
//     });

//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setBool(activityKey, newValue);

//       // Show a subtle snackbar to indicate status change
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             newValue
//                 ? 'Activity marked as completed'
//                 : 'Activity marked as incomplete',
//           ),
//           duration: Duration(seconds: 1),
//         ),
//       );
//     } catch (e) {
//       print('Error saving completion status: $e');
//       // Revert on error
//       setState(() {
//         _completedActivities[activityKey] = !newValue;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final activities = widget.dayData['activities'] as List<dynamic>? ?? [];
//     final dateStr = widget.dayData['date'] as String? ?? '';
//     final theme = widget.dayData['theme'] as String? ?? '';
//     DateTime? date;

//     if (dateStr.isNotEmpty) {
//       try {
//         date = DateTime.parse(dateStr);
//       } catch (e) {
//         // Handle parsing error
//       }
//     }

//     // Extract trip information
//     final itineraryData =
//         widget.tripData['itineraryData'] as Map<String, dynamic>? ?? {};
//     final budgetType = itineraryData['budget'] as String? ?? 'luxury';
//     final destination =
//         itineraryData['destination'] as String? ?? 'Nuwara Eliya';
//     final duration = itineraryData['duration'] as String? ?? '3 days';
//     final summary = itineraryData['summary'] as String? ?? '';
//     final travelTips = itineraryData['travelTips'] as List<dynamic>? ?? [];
//     final travelerType = itineraryData['travelerType'] as String? ?? 'couple';
//     final totalEstimatedCost =
//         itineraryData['totalEstimatedCost'] as String? ?? '';

//     if (_isLoading) {
//       return Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Date Header
//             Stack(
//               children: [
//                 Container(
//                   width: double.infinity,
//                   padding: EdgeInsets.only(top: 60, bottom: 30),
//                   color: AppColors.primaryColor.withOpacity(0.1),
//                   child: Column(
//                     children: [
//                       if (date != null)
//                         Text(
//                           DateFormat('EEEE, MMMM dd, yyyy').format(date),
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.primaryColor,
//                           ),
//                         ),
//                       SizedBox(height: 4),
//                       if (theme.isNotEmpty) ...[
//                         SizedBox(height: 8),
//                         Text(
//                           theme,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontStyle: FontStyle.italic,
//                             color: AppColors.secondaryColor,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),

//                 // Back button positioned at the top left
//                 Positioned(
//                   top: 30,
//                   left: 5,
//                   child: Container(
//                     child: IconButton(
//                       icon: Icon(Icons.arrow_back_ios_new, size: 30),
//                       onPressed: () {
//                         Navigator.of(context).pop();
//                       },
//                       constraints: BoxConstraints(),
//                     ),
//                   ),
//                 ),
//               ],
//             ),

//             // Trip Overview Section
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Trip Overview',
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                   SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildInfoCard(
//                           'Destination',
//                           destination,
//                           Icons.location_on,
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Expanded(
//                         child: _buildInfoCard(
//                           'Duration',
//                           duration,
//                           Icons.calendar_today,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 8),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildInfoCard(
//                           'Budget Type',
//                           budgetType.capitalize(),
//                           Icons.attach_money,
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Expanded(
//                         child: _buildInfoCard(
//                           'Traveler Type',
//                           travelerType.capitalize(),
//                           Icons.people,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 8),
//                   if (totalEstimatedCost.isNotEmpty)
//                     _buildInfoCard(
//                       'Estimated Cost',
//                       totalEstimatedCost,
//                       Icons.account_balance_wallet,
//                     ),
//                   SizedBox(height: 16),
//                   if (summary.isNotEmpty) ...[
//                     Text(
//                       'Trip Summary',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 8),
//                     Text(summary, style: TextStyle(fontSize: 14)),
//                   ],
//                 ],
//               ),
//             ),

//             // Activities List with Completion Progress
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Activities (${activities.length})',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       // Completion progress indicator
//                       Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.primaryColor.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           '${_getCompletedCount()}/${activities.length} completed',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w500,
//                             color: AppColors.primaryColor,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 8),
//                   // Progress bar
//                   LinearProgressIndicator(
//                     value: activities.isEmpty
//                         ? 0
//                         : _getCompletedCount() / activities.length,
//                     backgroundColor: Colors.grey[300],
//                     valueColor: AlwaysStoppedAnimation<Color>(
//                       AppColors.secondaryColor,
//                     ),
//                     minHeight: 6,
//                     borderRadius: BorderRadius.circular(3),
//                   ),
//                 ],
//               ),
//             ),

//             // Activities
//             ListView.builder(
//               physics: NeverScrollableScrollPhysics(),
//               shrinkWrap: true,
//               itemCount: activities.length,
//               itemBuilder: (context, index) {
//                 final activity =
//                     activities[index] as Map<String, dynamic>? ?? {};
//                 final isCompleted =
//                     _completedActivities[_getActivityKey(index)] ?? false;

//                 return _buildActivityCard(
//                   activity,
//                   index + 1,
//                   index,
//                   isCompleted,
//                 );
//               },
//             ),

//             // Travel Tips Section
//             if (travelTips.isNotEmpty) ...[
//               Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Travel Tips',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 8),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: travelTips.map((tip) {
//                         return Padding(
//                           padding: const EdgeInsets.symmetric(vertical: 4.0),
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('• ', style: TextStyle(fontSize: 16)),
//                               Expanded(
//                                 child: Text(
//                                   tip.toString(),
//                                   style: TextStyle(fontSize: 14),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//             SizedBox(height: 16),
//           ],
//         ),
//       ),
//     );
//   }

//   // Get count of completed activities
//   int _getCompletedCount() {
//     return _completedActivities.values
//         .where((isCompleted) => isCompleted)
//         .length;
//   }

//   Widget _buildInfoCard(String title, String value, IconData icon) {
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(icon, size: 16, color: AppColors.primaryColor),
//                 SizedBox(width: 4),
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 4),
//             Text(
//               value,
//               style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildActivityCard(
//     Map<String, dynamic> activity,
//     int displayIndex,
//     int actualIndex,
//     bool isCompleted,
//   ) {
//     final time = activity['time'] as String? ?? '';
//     final title = activity['title'] as String? ?? 'Activity';
//     final description = activity['description'] as String? ?? '';
//     final location = activity['location'] as String? ?? '';
//     final imageUrl = activity['imageUrl'] as String? ?? '';
//     final cost = activity['cost'] as String? ?? '';
//     final placeName = activity['placeName'] as String? ?? '';
//     final placeDetails = activity['placeDetails'] as String? ?? '';
//     final bestTimeToVisit = activity['bestTimeToVisit'] as String? ?? '';
//     final duration = activity['duration'] as String? ?? '';
//     final travelTimeFromPrevious =
//         activity['travelTimeFromPrevious'] as String? ?? '';

//     return GestureDetector(
//       onTap: () => _toggleActivityCompletion(actualIndex),
//       child: Card(
//         margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         color: isCompleted ? Colors.green[50] : null,
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Activity Number with completion indicator
//                   Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       Container(
//                         width: 30,
//                         height: 30,
//                         decoration: BoxDecoration(
//                           color: isCompleted
//                               ? AppColors.secondaryColor
//                               : AppColors.primaryColor.withOpacity(0.2),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Center(
//                           child: Text(
//                             '$displayIndex',
//                             style: TextStyle(
//                               color: isCompleted ? Colors.white : Colors.black,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (isCompleted)
//                         Positioned(
//                           right: 0,
//                           bottom: 0,
//                           child: Container(
//                             padding: EdgeInsets.all(2),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(
//                               Icons.check_circle,
//                               size: 14,
//                               color: Colors.green,
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                   SizedBox(width: 16),

//                   // Activity Details
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         if (time.isNotEmpty)
//                           Text(
//                             time,
//                             style: TextStyle(
//                               color: isCompleted
//                                   ? Colors.green[700]
//                                   : AppColors.secondaryColor,
//                               fontWeight: FontWeight.bold,
//                               decoration: isCompleted
//                                   ? TextDecoration.lineThrough
//                                   : null,
//                             ),
//                           ),
//                         SizedBox(height: 4),
//                         Text(
//                           title,
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             decoration: isCompleted
//                                 ? TextDecoration.lineThrough
//                                 : null,
//                             color: isCompleted ? Colors.grey[600] : null,
//                           ),
//                         ),
//                         if (placeName.isNotEmpty && placeName != title) ...[
//                           SizedBox(height: 4),
//                           Text(
//                             placeName,
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w500,
//                               color: AppColors.primaryColor,
//                               decoration: isCompleted
//                                   ? TextDecoration.lineThrough
//                                   : null,
//                             ),
//                           ),
//                         ],
//                         if (location.isNotEmpty) ...[
//                           SizedBox(height: 4),
//                           Row(
//                             children: [
//                               Icon(
//                                 Icons.location_on,
//                                 size: 16,
//                                 color: Colors.grey,
//                               ),
//                               SizedBox(width: 4),
//                               Text(
//                                 location,
//                                 style: TextStyle(
//                                   color: Colors.grey[600],
//                                   decoration: isCompleted
//                                       ? TextDecoration.lineThrough
//                                       : null,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                         if (bestTimeToVisit.isNotEmpty) ...[
//                           SizedBox(height: 4),
//                           Row(
//                             children: [
//                               Icon(
//                                 Icons.access_time,
//                                 size: 16,
//                                 color: Colors.grey,
//                               ),
//                               SizedBox(width: 4),
//                               Text(
//                                 'Best time: $bestTimeToVisit',
//                                 style: TextStyle(
//                                   color: Colors.grey[600],
//                                   decoration: isCompleted
//                                       ? TextDecoration.lineThrough
//                                       : null,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                         if (duration.isNotEmpty) ...[
//                           SizedBox(height: 4),
//                           Row(
//                             children: [
//                               Icon(Icons.timer, size: 16, color: Colors.grey),
//                               SizedBox(width: 4),
//                               Text(
//                                 'Duration: $duration',
//                                 style: TextStyle(
//                                   color: Colors.grey[600],
//                                   decoration: isCompleted
//                                       ? TextDecoration.lineThrough
//                                       : null,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                         if (travelTimeFromPrevious.isNotEmpty) ...[
//                           SizedBox(height: 4),
//                           Row(
//                             children: [
//                               Icon(
//                                 Icons.directions_car,
//                                 size: 16,
//                                 color: Colors.grey,
//                               ),
//                               SizedBox(width: 4),
//                               Text(
//                                 'Travel time: $travelTimeFromPrevious',
//                                 style: TextStyle(
//                                   color: Colors.grey[600],
//                                   decoration: isCompleted
//                                       ? TextDecoration.lineThrough
//                                       : null,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                         if (placeDetails.isNotEmpty) ...[
//                           SizedBox(height: 8),
//                           Text(
//                             placeDetails,
//                             style: TextStyle(
//                               fontSize: 14,
//                               decoration: isCompleted
//                                   ? TextDecoration.lineThrough
//                                   : null,
//                               color: isCompleted ? Colors.grey[600] : null,
//                             ),
//                           ),
//                         ],
//                         if (cost.isNotEmpty && cost != 'Free') ...[
//                           SizedBox(height: 8),
//                           Text(
//                             'Cost: $cost',
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.secondaryColor,
//                               decoration: isCompleted
//                                   ? TextDecoration.lineThrough
//                                   : null,
//                             ),
//                           ),
//                         ] else if (cost == 'Free') ...[
//                           SizedBox(height: 8),
//                           Text(
//                             'Free Entry',
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green,
//                               decoration: isCompleted
//                                   ? TextDecoration.lineThrough
//                                   : null,
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                   ),
//                 ],
//               ),

//               // Activity Image (if available)
//               if (imageUrl.isNotEmpty) ...[
//                 SizedBox(height: 12),
//                 Container(
//                   height: 150,
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     image: DecorationImage(
//                       image: NetworkImage(imageUrl),
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Extension for string capitalization
// extension StringExtension on String {
//   String capitalize() {
//     if (isEmpty) return this;
//     return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
//   }
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:allinone/Colors/Colors.dart';

class DayPlanPage extends StatefulWidget {
  final Map<String, dynamic> dayData;
  final int dayNumber;
  final Map<String, dynamic> tripData;

  const DayPlanPage({
    required this.dayData,
    required this.dayNumber,
    required this.tripData,
    super.key,
  });

  @override
  State<DayPlanPage> createState() => _DayPlanPageState();
}

class _DayPlanPageState extends State<DayPlanPage> {
  final Map<String, bool> _completedActivities = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCompletedActivities();
  }

  // Load completed activities from SharedPreferences
  Future<void> _loadCompletedActivities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final activities = widget.dayData['activities'] as List<dynamic>? ?? [];

      for (int i = 0; i < activities.length; i++) {
        final activityKey = _getActivityKey(i);
        final isCompleted = prefs.getBool(activityKey) ?? false;
        _completedActivities[activityKey] = isCompleted;
      }
    } catch (e) {
      print('Error loading completed activities: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Generate a unique key for each activity
  String _getActivityKey(int index) {
    final dateStr = widget.dayData['date'] as String? ?? '';
    return 'completed_${widget.tripData['destination']}_${dateStr}_activity_$index';
  }

  // Toggle activity completion status
  Future<void> _toggleActivityCompletion(int index) async {
    final activityKey = _getActivityKey(index);
    final newValue = !(_completedActivities[activityKey] ?? false);

    setState(() {
      _completedActivities[activityKey] = newValue;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(activityKey, newValue);

      // Show a subtle snackbar to indicate status change
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newValue
                ? 'Activity marked as completed'
                : 'Activity marked as incomplete',
          ),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      print('Error saving completion status: $e');
      // Revert on error
      setState(() {
        _completedActivities[activityKey] = !newValue;
      });
    }
  }

  // Open Google Maps with search query
  Future<void> _openGoogleMaps(String query) async {
    final encodedQuery = Uri.encodeComponent(query);
    final url = 'https://www.google.com/maps/search/?api=1&query=$encodedQuery';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open Google Maps'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Show search options dialog
  void _showSearchOptions(Map<String, dynamic> activity) {
    final placeName = activity['placeName'] as String? ?? '';
    final location = activity['location'] as String? ?? '';
    final hotelName = activity['name'] as String? ?? '';
    final address = activity['address'] as String? ?? '';

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search in Google Maps',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              if (placeName.isNotEmpty)
                _buildSearchOptionTile(
                  'Search "$placeName"',
                  Icons.location_on,
                  () => _openGoogleMaps(placeName),
                ),
              if (location.isNotEmpty && location != placeName)
                _buildSearchOptionTile(
                  'Search "$location"',
                  Icons.map,
                  () => _openGoogleMaps(location),
                ),
              if (hotelName.isNotEmpty)
                _buildSearchOptionTile(
                  'Search "$hotelName"',
                  Icons.hotel,
                  () => _openGoogleMaps(hotelName),
                ),
              if (address.isNotEmpty)
                _buildSearchOptionTile(
                  'Search address',
                  Icons.location_city,
                  () => _openGoogleMaps(address),
                ),
              SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchOptionTile(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryColor),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activities = widget.dayData['activities'] as List<dynamic>? ?? [];
    final dateStr = widget.dayData['date'] as String? ?? '';
    final theme = widget.dayData['theme'] as String? ?? '';
    DateTime? date;

    if (dateStr.isNotEmpty) {
      try {
        date = DateTime.parse(dateStr);
      } catch (e) {
        // Handle parsing error
      }
    }

    // Extract trip information
    final itineraryData =
        widget.tripData['itineraryData'] as Map<String, dynamic>? ?? {};
    final budgetType = itineraryData['budget'] as String? ?? 'luxury';
    final destination =
        itineraryData['destination'] as String? ?? 'Nuwara Eliya';
    final duration = itineraryData['duration'] as String? ?? '3 days';
    final summary = itineraryData['summary'] as String? ?? '';
    final travelTips = itineraryData['travelTips'] as List<dynamic>? ?? [];
    final travelerType = itineraryData['travelerType'] as String? ?? 'couple';
    final totalEstimatedCost =
        itineraryData['totalEstimatedCost'] as String? ?? '';

    if (_isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Header
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(top: 60, bottom: 30),
                  color: AppColors.primaryColor.withOpacity(0.1),
                  child: Column(
                    children: [
                      if (date != null)
                        Text(
                          DateFormat('EEEE, MMMM dd, yyyy').format(date),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      SizedBox(height: 4),
                      if (theme.isNotEmpty) ...[
                        SizedBox(height: 8),
                        Text(
                          theme,
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Back button positioned at the top left
                Positioned(
                  top: 30,
                  left: 5,
                  child: Container(
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios_new, size: 30),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      constraints: BoxConstraints(),
                    ),
                  ),
                ),
              ],
            ),

            // Trip Overview Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trip Overview',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          'Destination',
                          destination,
                          Icons.location_on,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoCard(
                          'Duration',
                          duration,
                          Icons.calendar_today,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          'Budget Type',
                          budgetType.capitalize(),
                          Icons.attach_money,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoCard(
                          'Traveler Type',
                          travelerType.capitalize(),
                          Icons.people,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  if (totalEstimatedCost.isNotEmpty)
                    _buildInfoCard(
                      'Estimated Cost',
                      totalEstimatedCost,
                      Icons.account_balance_wallet,
                    ),
                  SizedBox(height: 16),
                  if (summary.isNotEmpty) ...[
                    Text(
                      'Trip Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(summary, style: TextStyle(fontSize: 14)),
                  ],
                ],
              ),
            ),

            // Activities List with Completion Progress
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Activities (${activities.length})',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Completion progress indicator
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_getCompletedCount()}/${activities.length} completed',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  // Progress bar
                  LinearProgressIndicator(
                    value: activities.isEmpty
                        ? 0
                        : _getCompletedCount() / activities.length,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.secondaryColor,
                    ),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ],
              ),
            ),

            // Activities
            ListView.builder(
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity =
                    activities[index] as Map<String, dynamic>? ?? {};
                final isCompleted =
                    _completedActivities[_getActivityKey(index)] ?? false;

                return _buildActivityCard(
                  activity,
                  index + 1,
                  index,
                  isCompleted,
                );
              },
            ),

            // Travel Tips Section
            if (travelTips.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Travel Tips',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: travelTips.map((tip) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('• ', style: TextStyle(fontSize: 16)),
                              Expanded(
                                child: Text(
                                  tip.toString(),
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Get count of completed activities
  int _getCompletedCount() {
    return _completedActivities.values
        .where((isCompleted) => isCompleted)
        .length;
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: AppColors.primaryColor),
                SizedBox(width: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(
    Map<String, dynamic> activity,
    int displayIndex,
    int actualIndex,
    bool isCompleted,
  ) {
    final time = activity['time'] as String? ?? '';
    final title = activity['title'] as String? ?? 'Activity';
    final description = activity['description'] as String? ?? '';
    final location = activity['location'] as String? ?? '';
    final imageUrl = activity['imageUrl'] as String? ?? '';
    final cost = activity['cost'] as String? ?? '';
    final placeName = activity['placeName'] as String? ?? '';
    final placeDetails = activity['placeDetails'] as String? ?? '';
    final bestTimeToVisit = activity['bestTimeToVisit'] as String? ?? '';
    final duration = activity['duration'] as String? ?? '';
    final travelTimeFromPrevious =
        activity['travelTimeFromPrevious'] as String? ?? '';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isCompleted ? Colors.green[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Activity Number with completion indicator
                GestureDetector(
                  onTap: () => _toggleActivityCompletion(actualIndex),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? AppColors.secondaryColor
                              : AppColors.primaryColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$displayIndex',
                            style: TextStyle(
                              color: isCompleted ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      if (isCompleted)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle,
                              size: 14,
                              color: Colors.green,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 16),

                // Activity Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (time.isNotEmpty)
                        Text(
                          time,
                          style: TextStyle(
                            color: isCompleted
                                ? Colors.green[700]
                                : AppColors.secondaryColor,
                            fontWeight: FontWeight.bold,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      SizedBox(height: 4),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: isCompleted ? Colors.grey[600] : null,
                        ),
                      ),
                      if (placeName.isNotEmpty && placeName != title) ...[
                        SizedBox(height: 4),
                        Text(
                          placeName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryColor,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                      if (location.isNotEmpty) ...[
                        SizedBox(height: 4),
                        GestureDetector(
                          onTap: () => _openGoogleMaps(location),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 16,
                                color: AppColors.primaryColor,
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: AppColors.primaryColor,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.open_in_new,
                                size: 14,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (bestTimeToVisit.isNotEmpty) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Best time: $bestTimeToVisit',
                              style: TextStyle(
                                color: Colors.grey[600],
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (duration.isNotEmpty) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.timer, size: 16, color: Colors.grey),
                            SizedBox(width: 4),
                            Text(
                              'Duration: $duration',
                              style: TextStyle(
                                color: Colors.grey[600],
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (travelTimeFromPrevious.isNotEmpty) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.directions_car,
                              size: 16,
                              color: Colors.grey,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Travel time: $travelTimeFromPrevious',
                              style: TextStyle(
                                color: Colors.grey[600],
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (placeDetails.isNotEmpty) ...[
                        SizedBox(height: 8),
                        Text(
                          placeDetails,
                          style: TextStyle(
                            fontSize: 14,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: isCompleted ? Colors.grey[600] : null,
                          ),
                        ),
                      ],
                      if (cost.isNotEmpty && cost != 'Free') ...[
                        SizedBox(height: 8),
                        Text(
                          'Cost: $cost',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryColor,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ] else if (cost == 'Free') ...[
                        SizedBox(height: 8),
                        Text(
                          'Free Entry',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // Activity Image (if available)
            if (imageUrl.isNotEmpty) ...[
              SizedBox(height: 12),
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],

            // Search in Maps Button
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _showSearchOptions(activity),
              icon: Icon(Icons.map, size: 18),
              label: Text('Search in Google Maps'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 40),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Extension for string capitalization
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
