// import 'package:allinone/TripDetailScreen/DayPlanPage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:allinone/Colors/Colors.dart';

// class TripDetailPage extends StatelessWidget {
//   final Map<String, dynamic> tripData;
//   final String tripId; // Add tripId to identify the document to delete

//   const TripDetailPage({
//     required this.tripData,
//     required this.tripId,
//     super.key,
//   });

//   Future<void> _deleteTrip(BuildContext context) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Please sign in to delete trips')));
//       return;
//     }

//     print('=== DELETE TRIP DEBUG ===');
//     print('Trip ID: $tripId');
//     print('Current user: ${user.uid}');

//     if (tripId.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: Cannot delete trip - invalid ID')),
//       );
//       return;
//     }

//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Delete Trip'),
//           content: Text(
//             'Are you sure you want to delete this trip plan? This action cannot be undone.',
//           ),
//           actions: <Widget>[
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(false),
//               child: Text('Cancel'),
//             ),
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(true),
//               child: Text('Delete', style: TextStyle(color: Colors.red)),
//             ),
//           ],
//         );
//       },
//     );

//     if (confirmed == true) {
//       try {
//         print('Attempting to delete from user itineraries subcollection...');

//         // DELETE FROM USER'S ITINERARIES SUBCOLLECTION
//         await FirebaseFirestore.instance
//             .collection('users')
//             .doc(user.uid) // Current user's UID
//             .collection('itineraries') // Subcollection name
//             .doc(tripId) // Trip document ID
//             .delete();

//         print('Delete successful!');

//         // Show success message
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Trip deleted successfully')));

//         // Navigate back
//         Navigator.of(context).pop();
//       } catch (e) {
//         print('DELETE ERROR: $e');

//         // Show error message
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error deleting trip: ${e.toString()}')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final itineraryData =
//         tripData['itineraryData'] as Map<String, dynamic>? ?? {};
//     final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
//     final hotels = itineraryData['hotels'] as List<dynamic>? ?? [];
//     final String imageUrl = hotels.isNotEmpty
//         ? (hotels[0]['imageUrl'] as String? ?? '')
//         : '';
//     final totalEstimatedCost =
//         itineraryData['totalEstimatedCost'] as String? ?? '';
//     final summary = itineraryData['summary'] as String? ?? '';
//     final budgetType = itineraryData['budget'] as String? ?? 'moderate';

//     return Scaffold(
//       body: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             expandedHeight: 180,
//             floating: false,
//             pinned: true,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Stack(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.only(
//                       bottomLeft: Radius.circular(30),
//                       bottomRight: Radius.circular(30),
//                     ),
//                     child: Container(
//                       decoration: BoxDecoration(
//                         image: imageUrl.isNotEmpty
//                             ? DecorationImage(
//                                 image: NetworkImage(imageUrl),
//                                 fit: BoxFit.cover,
//                               )
//                             : null,
//                         color: Colors.grey[200],
//                       ),
//                       child: imageUrl.isEmpty
//                           ? Center(
//                               child: Icon(
//                                 Icons.landscape,
//                                 size: 60,
//                                 color: Colors.grey[400],
//                               ),
//                             )
//                           : Container(
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   begin: Alignment.bottomCenter,
//                                   end: Alignment.topCenter,
//                                   colors: [
//                                     Colors.black.withOpacity(0.5),
//                                     Colors.transparent,
//                                   ],
//                                 ),
//                               ),
//                             ),
//                     ),
//                   ),
//                   Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.only(
//                         bottomLeft: Radius.circular(30),
//                         bottomRight: Radius.circular(30),
//                       ),
//                       gradient: LinearGradient(
//                         begin: Alignment.bottomCenter,
//                         end: Alignment.center,
//                         colors: [
//                           Colors.black.withOpacity(0.5),
//                           Colors.transparent,
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               title: Container(
//                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                 decoration: BoxDecoration(
//                   //color: Colors.black.withOpacity(0.5),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   tripData['destination']?.toString() ?? 'Destination',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               centerTitle: true,
//               titlePadding: EdgeInsets.only(bottom: 16),
//             ),
//             leading: IconButton(
//               icon: Container(
//                 padding: EdgeInsets.all(8),
//                 child: Icon(
//                   Icons.arrow_back_ios_new,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//             // Add delete button to app bar
//             actions: [
//               IconButton(
//                 icon: Icon(Icons.delete, color: Colors.white),
//                 onPressed: () => _deleteTrip(context),
//               ),
//             ],
//             backgroundColor: AppColors.primaryColor,
//             shape: ContinuousRectangleBorder(
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(65),
//                 bottomRight: Radius.circular(65),
//               ),
//             ),
//           ),

//           // Rest of your existing code remains the same...
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.all(20.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(height: 16),

//                   // Trip info chips
//                   Wrap(
//                     spacing: 12,
//                     runSpacing: 12,
//                     children: [
//                       _buildInfoChip(
//                         Icons.calendar_today,
//                         '${itineraryData['duration']?.toString() ?? 'N/A'} days',
//                       ),
//                       _buildInfoChip(
//                         Icons.attach_money,
//                         itineraryData['budgetType']?.toString() ?? 'moderate',
//                       ),
//                       _buildInfoChip(
//                         Icons.people,
//                         itineraryData['travelerType']?.toString() ?? 'family',
//                       ),
//                       if (totalEstimatedCost.isNotEmpty)
//                         _buildInfoChip(
//                           Icons.account_balance_wallet,
//                           totalEstimatedCost,
//                         ),
//                     ],
//                   ),
//                   SizedBox(height: 24),

//                   // Recommended Hotel Section
//                   if (hotels.isNotEmpty) ...[
//                     Text(
//                       'Recommended Hotel',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                     SizedBox(height: 12),
//                     _buildHotelCard(hotels[0], budgetType),
//                     SizedBox(height: 24),
//                   ],

//                   // Trip summary
//                   if (summary.isNotEmpty) ...[
//                     Text(
//                       'About This Trip',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                     SizedBox(height: 12),
//                     Container(
//                       padding: EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: AppColors.primaryColor.withOpacity(0.05),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: AppColors.primaryColor.withOpacity(0.1),
//                         ),
//                       ),
//                       child: Text(
//                         summary,
//                         style: TextStyle(
//                           fontSize: 14,
//                           height: 1.5,
//                           color: Colors.grey[700],
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 24),
//                   ],

//                   // Itinerary header
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Itinerary',
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.primaryColor,
//                         ),
//                       ),
//                       Text(
//                         '${itinerary.length} days',
//                         style: TextStyle(
//                           color: Colors.grey[600],
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // Days list
//           SliverList(
//             delegate: SliverChildBuilderDelegate((context, index) {
//               final day = itinerary[index] as Map<String, dynamic>? ?? {};
//               final activities = day['activities'] as List<dynamic>? ?? [];
//               return _buildDayCard(context, day, index + 1, activities);
//             }, childCount: itinerary.length),
//           ),
//           SliverToBoxAdapter(child: SizedBox(height: 20)),
//         ],
//       ),
//     );
//   }

//   Widget _buildHotelCard(Map<String, dynamic> hotel, String budgetType) {
//     final name = hotel['name'] as String? ?? 'Hotel';
//     final imageUrl = hotel['imageUrl'] as String? ?? '';
//     final price = hotel['price'] as String? ?? '';
//     final rating = hotel['rating'] as dynamic;
//     final address = hotel['address'] as String? ?? '';
//     final description = hotel['description'] as String? ?? '';

//     return Card(
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Hotel Image
//           ClipRRect(
//             borderRadius: BorderRadius.only(
//               topLeft: Radius.circular(16),
//               topRight: Radius.circular(16),
//             ),
//             child: Container(
//               height: 150,
//               width: double.infinity,
//               decoration: BoxDecoration(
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
//                         Icons.hotel,
//                         size: 40,
//                         color: Colors.grey[400],
//                       ),
//                     )
//                   : Container(
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.bottomCenter,
//                           end: Alignment.topCenter,
//                           colors: [
//                             Colors.black.withOpacity(0.6),
//                             Colors.transparent,
//                           ],
//                         ),
//                       ),
//                     ),
//             ),
//           ),

//           // Hotel Details
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: Text(
//                         name,
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.primaryColor,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     if (rating != null)
//                       Row(
//                         children: [
//                           Icon(Icons.star, size: 16, color: Colors.amber),
//                           SizedBox(width: 4),
//                           Text(
//                             rating.toString(),
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               color: Colors.grey[700],
//                             ),
//                           ),
//                         ],
//                       ),
//                   ],
//                 ),
//                 SizedBox(height: 8),

//                 // Budget tag
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: _getBudgetColor(budgetType),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     StringExtension(budgetType).capitalize(),
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 8),

//                 // Price
//                 if (price.isNotEmpty)
//                   Text(
//                     price,
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.secondaryColor,
//                     ),
//                   ),
//                 SizedBox(height: 8),

//                 // Address
//                 if (address.isNotEmpty)
//                   Row(
//                     children: [
//                       Icon(Icons.location_on, size: 14, color: Colors.grey),
//                       SizedBox(width: 4),
//                       Expanded(
//                         child: Text(
//                           address,
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey[600],
//                           ),
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 SizedBox(height: 8),

//                 // Description
//                 if (description.isNotEmpty)
//                   Text(
//                     description,
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.grey[700],
//                       height: 1.4,
//                     ),
//                     maxLines: 3,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getBudgetColor(String budgetType) {
//     switch (budgetType.toLowerCase()) {
//       case 'luxury':
//         return Colors.deepPurple;
//       case 'moderate':
//         return AppColors.secondaryColor;
//       case 'budget':
//         return Colors.green;
//       default:
//         return AppColors.primaryColor;
//     }
//   }

//   Widget _buildInfoChip(IconData icon, String text) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: BoxDecoration(
//         color: AppColors.primaryColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 16, color: AppColors.primaryColor),
//           SizedBox(width: 6),
//           Text(
//             StringExtension(text).capitalize(),
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: AppColors.primaryColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDayCard(
//     BuildContext context,
//     Map<String, dynamic> day,
//     int dayNumber,
//     List<dynamic> activities,
//   ) {
//     final dateStr = day['date'] as String? ?? '';
//     final theme = day['theme'] as String? ?? '';
//     DateTime? date;

//     if (dateStr.isNotEmpty) {
//       try {
//         date = DateTime.parse(dateStr);
//       } catch (e) {
//         // Handle parsing error
//       }
//     }

//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//       child: Card(
//         elevation: 2,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: InkWell(
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => DayPlanPage(
//                   dayData: day,
//                   dayNumber: dayNumber,
//                   tripData: tripData,
//                 ),
//               ),
//             );
//           },
//           borderRadius: BorderRadius.circular(16),
//           child: Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Day $dayNumber',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                     if (date != null)
//                       Text(
//                         DateFormat('MMM dd').format(date),
//                         style: TextStyle(
//                           color: Colors.grey[600],
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                   ],
//                 ),
//                 SizedBox(height: 8),
//                 if (theme.isNotEmpty) ...[
//                   Text(
//                     theme,
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontStyle: FontStyle.italic,
//                       color: AppColors.secondaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                 ],
//                 Row(
//                   children: [
//                     Icon(
//                       Icons.check_circle_outline,
//                       size: 16,
//                       color: Colors.grey[500],
//                     ),
//                     SizedBox(width: 6),
//                     Text(
//                       '${activities.length} activities',
//                       style: TextStyle(color: Colors.grey[600]),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 16),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => DayPlanPage(
//                             dayData: day,
//                             dayNumber: dayNumber,
//                             tripData: tripData,
//                           ),
//                         ),
//                       );
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.secondaryColor,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       padding: EdgeInsets.symmetric(vertical: 12),
//                     ),
//                     child: Text(
//                       'View Day Plan',
//                       style: TextStyle(fontWeight: FontWeight.w600),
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

//   String _getFormattedDate(dynamic timestamp) {
//     try {
//       if (timestamp == null) return 'Unknown date';

//       DateTime date;

//       if (timestamp is Timestamp) {
//         date = timestamp.toDate();
//       } else if (timestamp is String) {
//         date = DateTime.parse(timestamp);
//       } else {
//         return 'Unknown date';
//       }

//       return DateFormat('dd MMM yyyy').format(date);
//     } catch (e) {
//       return 'Unknown date';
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

import 'dart:convert';
import 'dart:io';
import 'package:allinone/TripDetailScreen/DayPlanPage.dart';
import 'package:allinone/quickAction/HotelDetail.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TripDetailPage extends StatelessWidget {
  final Map<String, dynamic> tripData;
  final String tripId;

  const TripDetailPage({
    required this.tripData,
    required this.tripId,
    super.key,
  });

  // Helper method to convert Firestore data to JSON-serializable format
  dynamic _convertFirestoreTypes(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    } else if (value is GeoPoint) {
      return {'latitude': value.latitude, 'longitude': value.longitude};
    } else if (value is DocumentReference) {
      return value.path;
    } else if (value is List) {
      return value.map((item) => _convertFirestoreTypes(item)).toList();
    } else if (value is Map) {
      return value.map<String, dynamic>(
        (key, value) => MapEntry(key.toString(), _convertFirestoreTypes(value)),
      );
    }
    return value;
  }

  Future<void> _deleteTrip(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please sign in to delete trips')));
      return;
    }

    print('=== DELETE TRIP DEBUG ===');
    print('Trip ID: $tripId');
    print('Current user: ${user.uid}');

    if (tripId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: Cannot delete trip - invalid ID')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Trip'),
          content: Text(
            'Are you sure you want to delete this trip plan? This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        print('Attempting to delete from user itineraries subcollection...');

        // DELETE FROM USER'S ITINERARIES SUBCOLLECTION
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid) // Current user's UID
            .collection('itineraries') // Subcollection name
            .doc(tripId) // Trip document ID
            .delete();

        print('Delete successful!');

        // Show success message
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Trip deleted successfully')));

        // Navigate back
        Navigator.of(context).pop();
      } catch (e) {
        print('DELETE ERROR: $e');

        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting trip: ${e.toString()}')),
        );
      }
    }
  }

  // Generate PDF document with all trip data and images
  Future<pw.Document> _generatePdf() async {
    final itineraryData =
        tripData['itineraryData'] as Map<String, dynamic>? ?? {};
    final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
    final hotels = itineraryData['hotels'] as List<dynamic>? ?? [];
    final totalEstimatedCost =
        itineraryData['totalEstimatedCost'] as String? ?? '';
    final summary = itineraryData['summary'] as String? ?? '';
    final budgetType = itineraryData['budget'] as String? ?? 'moderate';
    final destination =
        tripData['destination']?.toString() ?? 'Unknown Destination';
    final duration = itineraryData['duration']?.toString() ?? 'N/A';
    final budgetTypeValue =
        itineraryData['budgetType']?.toString() ?? 'moderate';
    final travelerType = itineraryData['travelerType']?.toString() ?? 'family';

    final pdf = pw.Document();

    // Add cover page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                destination.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'TRIP PLAN',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey,
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Text(
                'Generated on ${DateFormat('MMMM dd, yyyy').format(DateTime.now())}',
                style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
              ),
            ],
          );
        },
      ),
    );

    // Add trip information page
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Trip Information',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 20),

            // Trip details table
            pw.TableHelper.fromTextArray(
              context: context,
              data: [
                ['Destination', destination],
                ['Duration', '$duration days'],
                ['Budget Type', StringExtension(budgetTypeValue).capitalize()],
                ['Traveler Type', StringExtension(travelerType).capitalize()],
                if (totalEstimatedCost.isNotEmpty)
                  ['Estimated Cost', totalEstimatedCost],
              ],
              cellStyle: pw.TextStyle(fontSize: 12),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 12,
              ),
              cellAlignment: pw.Alignment.centerLeft,
              cellPadding: pw.EdgeInsets.all(4),
            ),

            pw.SizedBox(height: 20),

            // Trip Summary
            if (summary.isNotEmpty) ...[
              pw.Text(
                'Trip Summary',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(summary, style: pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 20),
            ],

            // Recommended Hotels
            if (hotels.isNotEmpty) ...[
              pw.Text(
                'Recommended Hotels',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              ...hotels.map((hotel) => _buildHotelPdfCard(hotel)),
            ],
          ];
        },
      ),
    );

    // Add itinerary pages
    for (int i = 0; i < itinerary.length; i++) {
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Day ${i + 1} Itinerary',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 20),

              _buildDayItineraryDetailed(
                itinerary[i] as Map<String, dynamic>?,
                i + 1,
              ),
            ];
          },
        ),
      );
    }

    return pdf;
  }

  // // Detailed day itinerary for PDF with better error handling
  // pw.Widget _buildDayItineraryDetailed(
  //   Map<String, dynamic>? day,
  //   int dayNumber,
  // ) {
  //   final activities = day?['activities'] as List<dynamic>? ?? [];
  //   final theme = day?['theme'] as String? ?? '';
  //   final dateStr = day?['date'] as String? ?? '';
  //   final dayNotes = day?['notes'] as String? ?? '';
  //   final dayBudget = day?['dailyBudget'] as String? ?? '';

  //   // Debug print to see day structure
  //   print('Day $dayNumber data: ${day?.toString()}');

  //   return pw.Column(
  //     crossAxisAlignment: pw.CrossAxisAlignment.start,
  //     children: [
  //       // Day header
  //       pw.Container(
  //         width: double.infinity,
  //         padding: const pw.EdgeInsets.all(12),
  //         decoration: pw.BoxDecoration(
  //           color: PdfColors.blue50,
  //           borderRadius: pw.BorderRadius.circular(8),
  //         ),
  //         child: pw.Column(
  //           crossAxisAlignment: pw.CrossAxisAlignment.start,
  //           children: [
  //             pw.Text(
  //               'DAY $dayNumber',
  //               style: pw.TextStyle(
  //                 fontSize: 16,
  //                 fontWeight: pw.FontWeight.bold,
  //                 color: PdfColors.blue800,
  //               ),
  //             ),

  //             if (dateStr.isNotEmpty)
  //               pw.Text(
  //                 _formatDate(dateStr),
  //                 style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
  //               ),

  //             if (theme.isNotEmpty)
  //               pw.Text(
  //                 'Theme: $theme',
  //                 style: pw.TextStyle(
  //                   fontSize: 12,
  //                   fontWeight: pw.FontWeight.bold,
  //                   color: PdfColors.green700,
  //                 ),
  //               ),
  //           ],
  //         ),
  //       ),

  //       pw.SizedBox(height: 15),

  //       // Day notes and budget
  //       if (dayNotes.isNotEmpty || dayBudget.isNotEmpty)
  //         pw.Container(
  //           padding: const pw.EdgeInsets.all(10),
  //           decoration: pw.BoxDecoration(
  //             border: pw.Border.all(color: PdfColors.grey300),
  //             borderRadius: pw.BorderRadius.circular(6),
  //           ),
  //           child: pw.Column(
  //             crossAxisAlignment: pw.CrossAxisAlignment.start,
  //             children: [
  //               if (dayNotes.isNotEmpty) ...[
  //                 pw.Text(
  //                   'Day Notes:',
  //                   style: pw.TextStyle(
  //                     fontSize: 12,
  //                     fontWeight: pw.FontWeight.bold,
  //                   ),
  //                 ),
  //                 pw.SizedBox(height: 4),
  //                 pw.Text(dayNotes, style: pw.TextStyle(fontSize: 11)),
  //               ],

  //               if (dayBudget.isNotEmpty) ...[
  //                 pw.SizedBox(height: 6),
  //                 pw.Text(
  //                   'Daily Budget: $dayBudget',
  //                   style: pw.TextStyle(
  //                     fontSize: 12,
  //                     fontWeight: pw.FontWeight.bold,
  //                     color: PdfColors.green700,
  //                   ),
  //                 ),
  //               ],
  //             ],
  //           ),
  //         ),

  //       pw.SizedBox(height: 15),

  //       // Activities header
  //       pw.Text(
  //         'ACTIVITIES',
  //         style: pw.TextStyle(
  //           fontSize: 14,
  //           fontWeight: pw.FontWeight.bold,
  //           color: PdfColors.grey700,
  //         ),
  //       ),

  //       pw.SizedBox(height: 10),

  //       // Activities list
  //       if (activities.isEmpty)
  //         pw.Text(
  //           'No activities planned for this day',
  //           style: pw.TextStyle(
  //             fontSize: 12,
  //             fontStyle: pw.FontStyle.italic,
  //             color: PdfColors.grey500,
  //           ),
  //         )
  //       else
  //         ...activities.map((activity) {
  //           // Handle different activity data structures
  //           if (activity is Map<String, dynamic>) {
  //             return _buildActivityCard(activity);
  //           } else if (activity is String) {
  //             // If activity is just a string, create a simple card
  //             return _buildSimpleActivityCard(activity.toString());
  //           } else {
  //             // Fallback for any other data type
  //             return _buildSimpleActivityCard(activity.toString());
  //           }
  //         }),
  //     ],
  //   );
  // }

  // Simple activity card for string-only activities
  pw.Widget _buildSimpleActivityCard(String activityText) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
        color: PdfColors.white,
      ),
      child: pw.Text(activityText, style: pw.TextStyle(fontSize: 12)),
    );
  }

  // Build activity card for PDF with comprehensive data
  pw.Widget _buildActivityCard(Map<String, dynamic> activity) {
    // Extract activity data based on your actual structure
    final name =
        activity['placeName'] as String? ??
        activity['name'] as String? ??
        'Activity';

    final time = activity['time'] as String? ?? '';

    final description =
        activity['placeDetails'] as String? ??
        activity['description'] as String? ??
        '';

    final location = ''; // Not available in your data structure

    final cost =
        activity['ticketPrice'] as String? ?? activity['cost'] as String? ?? '';

    final type = ''; // Not available in your data structure

    final duration = activity['duration'] as String? ?? '';

    final notes =
        activity['bestTimeToVisit'] as String? ??
        activity['notes'] as String? ??
        '';

    // Debug print to see what data is actually available
    print('Activity data for PDF: ${activity.toString()}');

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 1),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColors.grey50,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Activity name and time in header
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  name,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue800,
                  ),
                ),
              ),
              if (time.isNotEmpty)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(
                    time,
                    style: pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.blue700,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),

          pw.SizedBox(height: 8),

          // Activity details in a grid layout
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left column - basic info
              pw.Expanded(
                flex: 2,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (duration.isNotEmpty)
                      _buildDetailRow('Duration', duration),
                    if (cost.isNotEmpty) _buildDetailRow('Cost', cost),
                    if (notes.isNotEmpty) _buildDetailRow('Best Time', notes),
                  ],
                ),
              ),

              // Right column - description and notes
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (description.isNotEmpty) ...[
                      pw.Text(
                        'Description:',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(description, style: pw.TextStyle(fontSize: 11)),
                      pw.SizedBox(height: 6),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Also update the _buildDayItineraryDetailed method to better handle activities
  pw.Widget _buildDayItineraryDetailed(
    Map<String, dynamic>? day,
    int dayNumber,
  ) {
    final activities = day?['activities'] as List<dynamic>? ?? [];
    final theme = day?['theme'] as String? ?? '';
    final dateStr = day?['date'] as String? ?? '';
    final dayNotes = day?['notes'] as String? ?? '';
    final dayBudget = day?['dailyBudget'] as String? ?? '';

    _debugPrintActivityStructure(activities);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Day header
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue50,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'DAY $dayNumber',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),

              if (dateStr.isNotEmpty)
                pw.Text(
                  _formatDate(dateStr),
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                ),

              if (theme.isNotEmpty)
                pw.Text(
                  'Theme: $theme',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green700,
                  ),
                ),
            ],
          ),
        ),

        pw.SizedBox(height: 15),

        // Day notes and budget
        if (dayNotes.isNotEmpty || dayBudget.isNotEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (dayNotes.isNotEmpty) ...[
                  pw.Text(
                    'Day Notes:',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(dayNotes, style: pw.TextStyle(fontSize: 11)),
                ],

                if (dayBudget.isNotEmpty) ...[
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Daily Budget: $dayBudget',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green700,
                    ),
                  ),
                ],
              ],
            ),
          ),

        pw.SizedBox(height: 15),

        // Activities header
        pw.Text(
          'ACTIVITIES',
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
          ),
        ),

        pw.SizedBox(height: 10),

        // Activities list - improved handling
        if (activities.isEmpty)
          pw.Text(
            'No activities planned for this day',
            style: pw.TextStyle(
              fontSize: 12,
              fontStyle: pw.FontStyle.italic,
              color: PdfColors.grey500,
            ),
          )
        else
          ...activities.asMap().entries.map((entry) {
            final index = entry.key;
            final activity = entry.value;

            // Handle different activity data structures
            if (activity is Map<String, dynamic>) {
              return _buildActivityCard(activity);
            } else if (activity is String) {
              // If activity is just a string, create a simple card
              return _buildSimpleActivityCard(
                '${index + 1}. ${activity.toString()}',
              );
            } else {
              // Fallback for any other data type
              return _buildSimpleActivityCard(
                '${index + 1}. ${activity.toString()}',
              );
            }
          }),
      ],
    );
  }

  // Helper method to build detail rows
  pw.Widget _buildDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '$label: ',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey700,
            ),
          ),
          pw.Expanded(child: pw.Text(value, style: pw.TextStyle(fontSize: 11))),
        ],
      ),
    );
  }

  // Build hotel card for PDF
  pw.Widget _buildHotelPdfCard(Map<String, dynamic> hotel) {
    final name = hotel['name'] as String? ?? 'Hotel';
    final price = hotel['price'] as String? ?? '';
    final rating = hotel['rating'] as dynamic;
    final address = hotel['address'] as String? ?? '';
    final description = hotel['description'] as String? ?? '';
    final imageUrl = hotel['imageUrl'] as String? ?? '';

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 15),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 1),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColors.white,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            name,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
            ),
          ),

          pw.SizedBox(height: 8),

          if (imageUrl.isNotEmpty)
            pw.Container(
              height: 120,
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(6),
                // Note: PDF package doesn't support network images directly
                // You might need to download the image first or use a placeholder
                color: PdfColors.grey200,
              ),
              child: pw.Center(
                child: pw.Text(
                  'Hotel Image',
                  style: pw.TextStyle(
                    color: PdfColors.grey600,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ),
            ),

          pw.SizedBox(height: 8),

          if (rating != null)
            pw.Row(
              children: [
                pw.Text(
                  'Rating: ',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  rating.toString(),
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.amber),
                ),
                pw.SizedBox(width: 4),
                pw.Icon(
                  pw.IconData(0x2605), // Star icon
                  size: 12,
                  color: PdfColors.amber,
                ),
              ],
            ),

          if (price.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Price: $price',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green700,
              ),
            ),
          ],

          if (address.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Address: $address',
              style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
            ),
          ],

          if (description.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(description, style: pw.TextStyle(fontSize: 12)),
          ],
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMMM dd, yyyy (EEEE)').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  pw.Widget _buildDayItinerary(Map<String, dynamic>? day, int dayNumber) {
    final activities = day?['activities'] as List<dynamic>? ?? [];
    final theme = day?['theme'] as String? ?? '';
    final dateStr = day?['date'] as String? ?? '';

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Day $dayNumber',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
          ),
          if (dateStr.isNotEmpty)
            pw.Text(
              'Date: ${_formatDate(dateStr)}',
              style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
            ),
          if (theme.isNotEmpty)
            pw.Text(
              'Theme: $theme',
              style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
            ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Activities:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          for (var activity in activities)
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 10, top: 5),
              child: pw.Text(
                '• ${activity['name'] ?? 'Activity'} ${activity['time'] != null ? '(${activity['time']})' : ''}',
              ),
            ),
        ],
      ),
    );
  }

  void _debugPrintActivityStructure(List<dynamic> activities) {
    print('=== ACTIVITY STRUCTURE DEBUG ===');
    for (int i = 0; i < activities.length; i++) {
      final activity = activities[i];
      print('Activity $i: ${activity.runtimeType}');
      if (activity is Map<String, dynamic>) {
        print('  Keys: ${activity.keys.toList()}');
        activity.forEach((key, value) {
          print('  $key: $value (${value.runtimeType})');
        });
      } else {
        print('  Value: $activity');
      }
      print('---');
    }
    print('=== END DEBUG ===');
  }

  // New method to download trip plan as PDF
  Future<void> _downloadTripPlan(BuildContext context) async {
    try {
      // Request appropriate permissions based on Android version
      PermissionStatus status;

      if (Platform.isAndroid) {
        // For Android 10+ (API 29+), we can use scoped storage
        // Try to get the downloads directory first
        final Directory? downloadsDir = await getDownloadsDirectory();
        if (downloadsDir != null) {
          // We can use the downloads directory without special permissions
          status = PermissionStatus.granted;
        } else {
          // Fallback to storage permission
          status = await Permission.storage.request();
        }
      } else if (Platform.isIOS) {
        // For iOS, request photos permission (for saving to files)
        status = await Permission.photos.request();
      } else {
        status = await Permission.storage.request();
      }

      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Storage permission is required to download')),
        );
        return;
      }

      // Use the Downloads directory which doesn't require special permissions
      final Directory? downloadsDir = await getDownloadsDirectory();
      if (downloadsDir == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not access downloads directory')),
        );
        return;
      }

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Generating PDF...'),
            ],
          ),
        ),
      );

      // Generate PDF
      final pdf = await _generatePdf();

      // Create a directory for the app within Downloads
      final String tripPlansDirPath = '${downloadsDir.path}/TripPlans';
      final Directory tripPlansDir = Directory(tripPlansDirPath);

      if (!await tripPlansDir.exists()) {
        await tripPlansDir.create(recursive: true);
      }

      // Generate a filename
      final String destination = tripData['destination']?.toString() ?? 'trip';
      final String fileName =
          '${destination.replaceAll(' ', '_')}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
      final String filePath = '${tripPlansDir.path}/$fileName';

      // Save PDF file
      final File file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      // Save a reference to the offline trips
      await _saveOfflineTripReference(fileName, destination);

      // Hide loading indicator
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Trip plan downloaded as PDF'),
          backgroundColor: Colors.green,
        ),
      );

      // Offer to share or view the file
      _showDownloadSuccessDialog(context, filePath, destination);
    } catch (e) {
      // Hide loading indicator if still showing
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveOfflineTripReference(
    String fileName,
    String destination,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .set({
              'fileName': fileName,
              'destination': destination,
              'downloadedAt': Timestamp.now(),
              'tripId': tripId,
              'fileType': 'pdf',
            });
      } catch (e) {
        print('Error saving offline reference: $e');
        // Continue even if Firebase fails - we still have the local file
      }
    }
  }

  void _showDownloadSuccessDialog(
    BuildContext context,
    String filePath,
    String destination,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Download Complete'),
        content: Text(
          'Your trip plan for "$destination" has been saved as PDF.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _shareTripPlan(context, filePath, destination);
            },
            child: Text('Share PDF'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _viewPdf(context, filePath);
            },
            child: Text('View PDF'),
          ),
        ],
      ),
    );
  }

  Future<void> _viewPdf(BuildContext context, String filePath) async {
    try {
      final File file = File(filePath);
      if (await file.exists()) {
        // Use the printing package to view PDF
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async {
            return await file.readAsBytes();
          },
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('PDF file not found')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open PDF: ${e.toString()}')),
      );

      // Fallback: try to open with platform default app
      try {
        final File file = File(filePath);
        if (await file.exists()) {
          // This will open the PDF with the default PDF viewer
          Share.shareXFiles([XFile(filePath)]);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please install a PDF viewer app')),
        );
      }
    }
  }

  Future<void> _shareTripPlan(
    BuildContext context,
    String filePath,
    String destination,
  ) async {
    try {
      final File file = File(filePath);
      if (await file.exists()) {
        // Use Share.shareXFiles for PDF files
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Check out my trip plan for $destination!',
          subject: 'Trip Plan for $destination',
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('PDF file not found')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not share file: ${e.toString()}')),
      );
    }
  }

  // Method to check if trip is available offline
  Future<bool> _isTripAvailableOffline() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .get();

        return doc.exists;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Method to check if offline PDF exists (no need to load content for PDF)
  Future<bool> _doesOfflinePdfExist() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .get();

        if (doc.exists) {
          final String fileName = doc['fileName'];
          final Directory? downloadsDir = await getDownloadsDirectory();
          if (downloadsDir != null) {
            final String filePath = '${downloadsDir.path}/TripPlans/$fileName';
            final File file = File(filePath);
            return await file.exists();
          }
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> _loadOfflineTripData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .get();

        if (doc.exists) {
          final String fileName = doc['fileName'];
          final Directory? downloadsDir = await getDownloadsDirectory();
          if (downloadsDir != null) {
            final String filePath = '${downloadsDir.path}/TripPlans/$fileName';
            final File file = File(filePath);
            if (await file.exists()) {
              // For PDF files, we don't need to decode the content
              // Return basic file info instead
              return {
                'fileName': fileName,
                'filePath': filePath,
                'destination': doc['destination'],
                'fileType': 'pdf',
                'exists': true,
              };
            }
          }
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final itineraryData =
        tripData['itineraryData'] as Map<String, dynamic>? ?? {};
    final itinerary = itineraryData['itinerary'] as List<dynamic>? ?? [];
    final hotels = itineraryData['hotels'] as List<dynamic>? ?? [];
    final String imageUrl = hotels.isNotEmpty
        ? (hotels[0]['imageUrl'] as String? ?? '')
        : '';
    final totalEstimatedCost =
        itineraryData['totalEstimatedCost'] as String? ?? '';
    final summary = itineraryData['summary'] as String? ?? '';
    final budgetType = itineraryData['budget'] as String? ?? 'moderate';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    child: Container(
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
                                size: 60,
                                color: Colors.grey[400],
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.5),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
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
                        end: Alignment.center,
                        colors: [
                          Colors.black.withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              title: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tripData['destination']?.toString() ?? 'Destination',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              centerTitle: true,
              titlePadding: EdgeInsets.only(bottom: 16),
            ),
            leading: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            // Add download and delete buttons to app bar
            actions: [
              // Download button
              FutureBuilder<bool>(
                future: _isTripAvailableOffline(),
                builder: (context, snapshot) {
                  final isOffline = snapshot.data ?? false;
                  return IconButton(
                    icon: Icon(
                      isOffline ? Icons.offline_bolt : Icons.download,
                      color: isOffline ? Colors.green : Colors.white,
                    ),
                    onPressed: () => isOffline
                        ? _showOfflineOptions(context)
                        : _downloadTripPlan(context),
                  );
                },
              ),
              // Delete button
              IconButton(
                icon: Icon(Icons.delete, color: Colors.white),
                onPressed: () => _deleteTrip(context),
              ),
            ],
            backgroundColor: AppColors.primaryColor,
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(65),
                bottomRight: Radius.circular(65),
              ),
            ),
          ),

          // Rest of your existing code remains the same...
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16),

                  // Trip info chips
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildInfoChip(
                        Icons.calendar_today,
                        '${itineraryData['duration']?.toString() ?? 'N/A'} days',
                      ),
                      _buildInfoChip(
                        Icons.attach_money,
                        itineraryData['budgetType']?.toString() ?? 'moderate',
                      ),
                      _buildInfoChip(
                        Icons.people,
                        itineraryData['travelerType']?.toString() ?? 'family',
                      ),
                      if (totalEstimatedCost.isNotEmpty)
                        _buildInfoChip(
                          Icons.account_balance_wallet,
                          totalEstimatedCost,
                        ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Recommended Hotel Section
                  if (hotels.isNotEmpty) ...[
                    Text(
                      'Recommended Hotel',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(height: 12),
                    // Wrap the hotel card with GestureDetector to make it clickable
                    GestureDetector(
                      onTap: () {
                        // Navigate to HotelDetailPage when the hotel card is tapped
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HotelDetailPage(
                              hotel: hotels[0],
                              hotelId: hotels[0]['id']?.toString() ?? '',
                            ),
                          ),
                        );
                      },
                      child: _buildHotelCard(hotels[0], budgetType),
                    ),
                    SizedBox(height: 24),
                  ],

                  // Trip summary
                  if (summary.isNotEmpty) ...[
                    Text(
                      'About This Trip',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryColor.withOpacity(0.1),
                        ),
                      ),
                      child: Text(
                        summary,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                  ],

                  // Itinerary header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Itinerary',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      Text(
                        '${itinerary.length} days',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Days list
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final day = itinerary[index] as Map<String, dynamic>? ?? {};
              final activities = day['activities'] as List<dynamic>? ?? [];
              return _buildDayCard(context, day, index + 1, activities);
            }, childCount: itinerary.length),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  void _showOfflineOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.offline_bolt, color: Colors.green),
              title: Text('Available Offline'),
              subtitle: Text('This trip plan can be accessed without internet'),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.picture_as_pdf),
              title: Text('View PDF'),
              onTap: () async {
                Navigator.pop(context);
                await _viewOfflinePdf(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.share),
              title: Text('Share PDF'),
              onTap: () async {
                Navigator.pop(context);
                await _shareOfflineTrip(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Remove Offline Copy'),
              onTap: () {
                Navigator.pop(context);
                _confirmRemoveOfflineCopy(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _viewOfflinePdf(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .get();

        if (doc.exists) {
          final String fileName = doc['fileName'];
          final Directory? downloadsDir = await getDownloadsDirectory();
          if (downloadsDir != null) {
            final String filePath = '${downloadsDir.path}/TripPlans/$fileName';
            final File file = File(filePath);

            if (await file.exists()) {
              await Printing.layoutPdf(
                onLayout: (PdfPageFormat format) async {
                  return await file.readAsBytes();
                },
              );
            } else {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('PDF file not found')));
            }
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open PDF: ${e.toString()}')),
      );
    }
  }

  Future<void> _shareOfflineTrip(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .get();

        if (doc.exists) {
          final String fileName = doc['fileName'];
          final String destination = doc['destination'] ?? 'trip';
          final Directory? downloadsDir = await getDownloadsDirectory();

          if (downloadsDir != null) {
            final String filePath = '${downloadsDir.path}/TripPlans/$fileName';
            final File file = File(filePath);

            if (await file.exists()) {
              // Share the PDF file directly - no need to convert to JSON
              await Share.shareXFiles(
                [XFile(filePath)],
                text: 'Check out my trip plan for $destination!',
                subject: 'Trip Plan for $destination',
              );
            } else {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('PDF file not found')));
            }
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not share trip plan: ${e.toString()}')),
      );
    }
  }

  void _confirmRemoveOfflineCopy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Offline Copy'),
        content: Text(
          'Are you sure you want to remove the offline copy of this trip plan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _removeOfflineCopy(context);
            },
            child: Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _removeOfflineCopy(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Get the filename before deleting the reference
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('offline_trips')
            .doc(tripId)
            .get();

        if (doc.exists) {
          final String fileName = doc['fileName'];

          // Delete the reference from Firebase
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('offline_trips')
              .doc(tripId)
              .delete();

          // Delete the actual file
          final Directory? downloadsDir = await getDownloadsDirectory();
          if (downloadsDir != null) {
            final String filePath = '${downloadsDir.path}/TripPlans/$fileName';
            final File file = File(filePath);

            if (await file.exists()) {
              await file.delete();
            }
          }

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Offline copy removed')));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to remove offline copy: ${e.toString()}'),
        ),
      );
    }
  }

  Widget _buildHotelCard(Map<String, dynamic> hotel, String budgetType) {
    final name = hotel['name'] as String? ?? 'Hotel';
    final imageUrl = hotel['imageUrl'] as String? ?? '';
    final price = hotel['price'] as String? ?? '';
    final rating = hotel['rating'] as dynamic;
    final address = hotel['address'] as String? ?? '';
    final description = hotel['description'] as String? ?? '';

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hotel Image
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: Container(
              height: 150,
              width: double.infinity,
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
                        Icons.hotel,
                        size: 40,
                        color: Colors.grey[400],
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          // Hotel Details
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (rating != null)
                      Row(
                        children: [
                          Icon(Icons.star, size: 16, color: Colors.amber),
                          SizedBox(width: 4),
                          Text(
                            rating.toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                SizedBox(height: 8),

                // Budget tag
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getBudgetColor(budgetType),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    StringExtension(budgetType).capitalize(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: 8),

                // Price
                if (price.isNotEmpty)
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                SizedBox(height: 8),

                // Address
                if (address.isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 8),

                // Description
                if (description.isNotEmpty)
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getBudgetColor(String budgetType) {
    switch (budgetType.toLowerCase()) {
      case 'luxury':
        return Colors.deepPurple;
      case 'moderate':
        return AppColors.secondaryColor;
      case 'budget':
        return Colors.green;
      default:
        return AppColors.primaryColor;
    }
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryColor),
          SizedBox(width: 6),
          Text(
            StringExtension(text).capitalize(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(
    BuildContext context,
    Map<String, dynamic> day,
    int dayNumber,
    List<dynamic> activities,
  ) {
    final dateStr = day['date'] as String? ?? '';
    final theme = day['theme'] as String? ?? '';
    DateTime? date;

    if (dateStr.isNotEmpty) {
      try {
        date = DateTime.parse(dateStr);
      } catch (e) {
        // Handle parsing error
      }
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DayPlanPage(
                  dayData: day,
                  dayNumber: dayNumber,
                  tripData: tripData,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Day $dayNumber',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    if (date != null)
                      Text(
                        DateFormat('MMM dd').format(date),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                if (theme.isNotEmpty) ...[
                  Text(
                    theme,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                    SizedBox(width: 6),
                    Text(
                      '${activities.length} activities',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DayPlanPage(
                            dayData: day,
                            dayNumber: dayNumber,
                            tripData: tripData,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'View Day Plan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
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

// Extension for string capitalization
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
