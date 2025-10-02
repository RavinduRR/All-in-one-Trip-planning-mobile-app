import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:provider/provider.dart';

class ManualTripCard extends StatelessWidget {
  final Map<String, dynamic> tripData;
  final VoidCallback onTap;
  final String documentId;

  const ManualTripCard({
    required this.tripData,
    required this.onTap,
    required this.documentId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final String tripName = tripData['name']?.toString() ?? 'Unnamed Trip';
    final List<dynamic> places = tripData['places'] as List<dynamic>? ?? [];
    final int placeCount = places.length;
    final String status = tripData['status']?.toString() ?? 'upcoming';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: themeProvider.useTransparentMode
            ? AppColors.transparent
            : AppColors.solidWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: themeProvider.useTransparentMode
              ? AppColors.transparent
              : AppColors.solidWhite,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trip Name and Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tripName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusBadge(status),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Place Count and Created Date
                  Row(
                    children: [
                      Icon(Icons.place, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '$placeCount ${placeCount == 1 ? 'place' : 'places'}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getFormattedDate(tripData['createdAt']),
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // First few places preview
                  if (places.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Places:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (
                              int i = 0;
                              i < (places.length > 3 ? 3 : places.length);
                              i++
                            )
                              _buildPlaceChip(
                                places[i]['name']?.toString() ??
                                    'Place ${i + 1}',
                              ),
                            if (places.length > 3)
                              Text(
                                '+${places.length - 3} more',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    String statusText;

    switch (status.toLowerCase()) {
      case 'ongoing':
        backgroundColor = const Color(0xFFFFF9C4); // Light yellow
        textColor = const Color(0xFFF57F17); // Dark yellow
        statusText = 'Ongoing';
        break;
      case 'completed':
        backgroundColor = const Color(0xFFC8E6C9); // Light green
        textColor = const Color(0xFF2E7D32); // Dark green
        statusText = 'Completed';
        break;
      case 'upcoming':
      default:
        backgroundColor = const Color(0xFFE3F2FD); // Light blue
        textColor = const Color(0xFF1565C0); // Dark blue
        statusText = 'Upcoming';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildPlaceChip(String placeName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        placeName,
        style: TextStyle(fontSize: 12, color: AppColors.primaryColor),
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
