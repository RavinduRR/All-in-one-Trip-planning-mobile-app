// import 'package:allinone/TripDetailScreen/TripDetailPage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:allinone/Colors/Colors.dart';

// class TripCard extends StatelessWidget {
//   final Map<String, dynamic> tripData;
//   final VoidCallback onTap;
//   final String documentId;
//   final bool forceOngoing; // Add this parameter

//   const TripCard({
//     required this.tripData,
//     required this.onTap,
//     required this.documentId,
//     this.forceOngoing = false, // Default to false
//     super.key,
//   });

//   @override
//   Widget build(BuildContext context) {
//     // Safely extract data with null checks
//     final itineraryData =
//         tripData['itineraryData'] as Map<String, dynamic>? ?? {};
//     final hotels = itineraryData['hotels'] as List<dynamic>? ?? [];
//     final String imageUrl = hotels.isNotEmpty
//         ? (hotels[0]['imageUrl'] as String? ?? '')
//         : '';

//     // Modified: Use forceOngoing parameter or check normally
//     final bool isOngoing = forceOngoing || _checkIfOngoing(itineraryData);
//     final int todayActivities = isOngoing
//         ? _getTodayActivitiesCount(itineraryData)
//         : 0;

//     return Card(
//       margin: EdgeInsets.all(0),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Trip Image
//             Container(
//               height: 180,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(12),
//                   bottom: Radius.circular(16),
//                 ),
//                 image: imageUrl.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(imageUrl),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//                 color: Colors.grey[200],
//               ),
//               child: imageUrl.isEmpty
//                   ? Center(
//                       child: Icon(
//                         Icons.landscape,
//                         size: 50,
//                         color: Colors.grey[400],
//                       ),
//                     )
//                   : Stack(
//                       children: [
//                         if (isOngoing)
//                           Positioned(
//                             top: 8,
//                             right: 8,
//                             child: Container(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 4,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: const Color.fromARGB(120, 64, 137, 127),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Text(
//                                 'ONGOING',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 10,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//             ),

//             // Trip Info
//             Padding(
//               padding: EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Destination
//                   Text(
//                     tripData['destination']?.toString() ??
//                         'Unknown Destination',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.primaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 4),

//                   // Dates and Duration
//                   Text(
//                     '${itineraryData['duration']?.toString() ?? 'N/A'} • ${_getFormattedDate(tripData['createdAt'])}',
//                     style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//                   ),
//                   SizedBox(height: 8),

//                   // Budget and Traveler Type
//                   Row(
//                     children: [
//                       _buildChip(
//                         tripData['budgetType']?.toString() ?? 'moderate',
//                         Icons.attach_money,
//                       ),
//                       SizedBox(width: 8),
//                       _buildChip(
//                         itineraryData['travelerType']?.toString() ?? 'family',
//                         Icons.people,
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 12),

//                   // Estimated Cost
//                   Text(
//                     'Estimated Cost: ${itineraryData['totalEstimatedCost']?.toString() ?? 'N/A'}',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.primaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 8),

//                   // Today's Activities (only for ongoing trips)
//                   if (isOngoing)
//                     Container(
//                       padding: EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: AppColors.secondaryColor.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'TODAY\'S PLAN',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.bold,
//                                   color: AppColors.secondaryColor,
//                                 ),
//                               ),
//                               Text(
//                                 todayActivities > 0
//                                     ? '$todayActivities Activities scheduled'
//                                     : 'Explore your trip',
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           ElevatedButton(
//                             onPressed: () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => TripDetailPage(
//                                     tripData: tripData,
//                                     tripId: documentId,
//                                   ),
//                                 ),
//                               );
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColors.secondaryColor,
//                               foregroundColor: Colors.white,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                             ),
//                             child: Text('View'),
//                           ),
//                         ],
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChip(String label, IconData icon) {
//     return Chip(
//       label: Text(
//         StringExtension(label).capitalize(),
//         style: TextStyle(fontSize: 12),
//       ),
//       avatar: Icon(icon, size: 16),
//       backgroundColor: AppColors.primaryColor.withOpacity(0.1),
//       labelPadding: EdgeInsets.symmetric(horizontal: 4),
//     );
//   }

//   bool _checkIfOngoing(Map<String, dynamic> itineraryData) {
//     try {
//       final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
//       final now = DateTime.now();

//       // If no itinerary exists, it's not ongoing
//       if (itinerary.isEmpty) return false;

//       // Check if any day in the itinerary matches today
//       for (var day in itinerary) {
//         final dateStr = day['date'] as String?;
//         if (dateStr != null && dateStr.isNotEmpty) {
//           try {
//             final date = DateTime.parse(dateStr);

//             // Check if this date is today
//             if (_isSameDay(date, now)) {
//               return true;
//             }
//           } catch (e) {
//             // Skip invalid date formats
//             continue;
//           }
//         }
//       }
//       return false;
//     } catch (e) {
//       return false;
//     }
//   }

//   // Helper method to check if two dates are the same day
//   bool _isSameDay(DateTime date1, DateTime date2) {
//     return date1.year == date2.year &&
//         date1.month == date2.month &&
//         date1.day == date2.day;
//   }

//   int _getTodayActivitiesCount(Map<String, dynamic> itineraryData) {
//     try {
//       final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
//       final now = DateTime.now();

//       for (var day in itinerary) {
//         final dateStr = day['date'] as String?;
//         if (dateStr != null) {
//           final date = DateTime.parse(dateStr);
//           if (date.year == now.year &&
//               date.month == now.month &&
//               date.day == now.day) {
//             final activities = day['activities'] as List<dynamic>? ?? [];
//             return activities.length;
//           }
//         }
//       }
//       return 0;
//     } catch (e) {
//       return 0;
//     }
//   }

//   String _getFormattedDate(dynamic timestamp) {
//     try {
//       if (timestamp == null) return 'Created: Unknown date';

//       DateTime date;

//       if (timestamp is Timestamp) {
//         date = timestamp.toDate();
//       } else if (timestamp is String) {
//         date = DateTime.parse(timestamp);
//       } else {
//         return 'Created: Unknown date';
//       }

//       return 'Created: ${DateFormat('dd MMM yyyy').format(date)}';
//     } catch (e) {
//       return 'Created: Unknown date';
//     }
//   }
// }

// // Extension for string capitalization
// extension StringExtension on String {
//   String capitalize() {
//     if (isEmpty) return this;
//     return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
//   }
// }

import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:allinone/TripDetailScreen/TripDetailPage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:provider/provider.dart';

class TripCard extends StatelessWidget {
  final Map<String, dynamic> tripData;
  final VoidCallback onTap;
  final String documentId;
  final bool forceOngoing;

  const TripCard({
    required this.tripData,
    required this.onTap,
    required this.documentId,
    this.forceOngoing = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final itineraryData =
        tripData['itineraryData'] as Map<String, dynamic>? ?? {};
    final hotels = itineraryData['hotels'] as List<dynamic>? ?? [];
    final String imageUrl = hotels.isNotEmpty
        ? (hotels[0]['imageUrl'] as String? ?? '')
        : '';

    final bool isOngoing = forceOngoing || _checkIfOngoing(itineraryData);
    final int todayActivities = isOngoing
        ? _getTodayActivitiesCount(itineraryData)
        : 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: themeProvider.useTransparentMode
            ? AppColors.transparent
            : AppColors.solidWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: themeProvider.useTransparentMode
              ? AppColors.transparent
              : AppColors.solidWhite,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Trip Image with Gradient Overlay
                Stack(
                  children: [
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        image: imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(imageUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                        color: Colors.grey[200],
                      ),
                      child: imageUrl.isEmpty
                          ? Center(
                              child: Icon(
                                Icons.landscape,
                                size: 50,
                                color: Colors.grey[400],
                              ),
                            )
                          : null,
                    ),

                    // Gradient Overlay
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withOpacity(0.2),
                          ],
                        ),
                      ),
                    ),

                    // Ongoing Badge
                    if (isOngoing)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(180, 64, 137, 127),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            'ONGOING',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),

                    // Destination Overlay
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Text(
                        tripData['destination']?.toString() ??
                            'Unknown Destination',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Trip Info
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dates and Duration
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: const Color.fromARGB(200, 0, 0, 0),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${itineraryData['duration']?.toString() ?? 'N/A'} days',
                            style: TextStyle(
                              fontSize: 14,
                              color: const Color.fromARGB(200, 0, 0, 0),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getFormattedDate(tripData['createdAt']),
                            style: TextStyle(
                              fontSize: 14,
                              color: const Color.fromARGB(200, 0, 0, 0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Budget and Traveler Type
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildModernChip(
                            tripData['budgetType']?.toString() ?? 'moderate',
                            Icons.attach_money,
                          ),
                          _buildModernChip(
                            itineraryData['travelerType']?.toString() ??
                                'family',
                            Icons.people,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Estimated Cost
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              size: 20,
                              color: AppColors.primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Estimated Cost: ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              itineraryData['totalEstimatedCost']?.toString() ??
                                  'N/A',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Today's Activities (only for ongoing trips)
                      if (isOngoing)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "TODAY'S PLAN",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondaryColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    todayActivities > 0
                                        ? '$todayActivities Activities scheduled'
                                        : 'Explore your trip',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => TripDetailPage(
                                            tripData: tripData,
                                            tripId: documentId,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.secondaryColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 8,
                                      ),
                                    ),
                                    child: const Text('View Details'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryColor),
          const SizedBox(width: 4),
          Text(
            StringExtension(label).capitalize(),
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  bool _checkIfOngoing(Map<String, dynamic> itineraryData) {
    try {
      final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
      final now = DateTime.now();

      if (itinerary.isEmpty) return false;

      for (var day in itinerary) {
        final dateStr = day['date'] as String?;
        if (dateStr != null && dateStr.isNotEmpty) {
          try {
            final date = DateTime.parse(dateStr);
            if (_isSameDay(date, now)) {
              return true;
            }
          } catch (e) {
            continue;
          }
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  int _getTodayActivitiesCount(Map<String, dynamic> itineraryData) {
    try {
      final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
      final now = DateTime.now();

      for (var day in itinerary) {
        final dateStr = day['date'] as String?;
        if (dateStr != null) {
          final date = DateTime.parse(dateStr);
          if (date.year == now.year &&
              date.month == now.month &&
              date.day == now.day) {
            final activities = day['activities'] as List<dynamic>? ?? [];
            return activities.length;
          }
        }
      }
      return 0;
    } catch (e) {
      return 0;
    }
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

// Extension for string capitalization
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
