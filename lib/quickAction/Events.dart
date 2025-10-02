import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:allinone/quickAction/EventDetail.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:provider/provider.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _searchQuery = "";
  String _selectedEventType = "";
  final TextEditingController _searchController = TextEditingController();

  // Event types for dropdown
  final List<String> _eventTypes = [
    'All Events',
    'Abseiling',
    'Water Activities',
    'River Cruises',
    'Hiking & Trekking',
    'Camping',
    'Cycling & Mountain Biking',
    'Kayaking',
    'Diving & Snorkeling',
    'Courses',
    'Sky Adventures',
    'Safari',
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/Homebg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.1),
              BlendMode.darken,
            ),
          ),
        ),
        child: Column(
          children: [
            // Custom AppBar with curved bottom corners
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: themeProvider.useTransparentMode
                    ? AppColors.transparent
                    : AppColors.solidWhite,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(80),
                  bottomRight: Radius.circular(80),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 100,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // AppBar with title and add button
                  Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: AppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      foregroundColor: const Color.fromARGB(255, 2, 2, 2),
                      title: const Text(
                        "Activities in Sri Lanka",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      // actions: [
                      //   IconButton(
                      //     icon: Icon(Icons.add, color: Colors.white, size: 28),
                      //     onPressed: () {
                      //       Navigator.push(
                      //         context,
                      //         MaterialPageRoute(
                      //           builder: (context) => AddEventForm(
                      //             onSubmit: (eventData) {
                      //               setState(() {});
                      //             },
                      //           ),
                      //         ),
                      //       );
                      //     },
                      //   ),
                      // ],
                    ),
                  ),

                  SizedBox(height: 10),

                  // 🎯 Event Type Dropdown
                  Padding(
                    padding: const EdgeInsets.fromLTRB(50.0, 0, 50.0, 12.0),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: themeProvider.useTransparentMode
                            ? AppColors.transparent
                            : AppColors.solidWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedEventType.isEmpty
                            ? 'All Events'
                            : _selectedEventType,
                        isExpanded: true,
                        underline: SizedBox(),
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: Colors.grey[600],
                        ),
                        items: _eventTypes.map((String type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            _selectedEventType = value == 'All Events'
                                ? ''
                                : value!;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 🎪 Event List
            Expanded(
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('events').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Text(
                          "No events available",
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    final events = snapshot.data!.docs;

                    // Client-side filtering
                    List<QueryDocumentSnapshot> filteredEvents = events.where((
                      event,
                    ) {
                      final eventData = event.data() as Map<String, dynamic>;
                      final name = (eventData['name'] ?? '')
                          .toString()
                          .toLowerCase();
                      final eventTypes = List<String>.from(
                        eventData['eventTypes'] ?? [],
                      );

                      // Search query filter
                      final matchesSearch =
                          _searchQuery.isEmpty ||
                          name.contains(_searchQuery) ||
                          eventTypes.any(
                            (type) => type.toLowerCase().contains(_searchQuery),
                          );

                      // Event type filter
                      final matchesType =
                          _selectedEventType.isEmpty ||
                          eventTypes.contains(_selectedEventType);

                      return matchesSearch && matchesType;
                    }).toList();

                    if (filteredEvents.isEmpty) {
                      return Center(
                        child: Text(
                          "No events found matching your search",
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredEvents.length,
                      itemBuilder: (context, index) {
                        final event =
                            filteredEvents[index].data()
                                as Map<String, dynamic>;
                        final eventId = filteredEvents[index].id;
                        return EventCard(event: event, eventId: eventId);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= EVENT CARD ==================
class EventCard extends StatelessWidget {
  final Map<String, dynamic> event;
  final String eventId;

  const EventCard({required this.event, required this.eventId, super.key});

  @override
  Widget build(BuildContext context) {
    final imageUrls = event['imageUrls'] is List
        ? List<String>.from(event['imageUrls'] as List)
        : [];
    final eventTypes = List<String>.from(event['eventTypes'] ?? []);
    final price = event['pricePerPerson'] ?? 0.0;
    final rating = event['rating'] ?? 0.0;

    return GestureDetector(
      onTap: () {
        //Navigate to event detail page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                EventDetailPage(event: event, eventId: eventId),
          ),
        );
      },
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 9,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color.fromARGB(76, 119, 238, 135),
                Colors.grey[50]!,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Event Image
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(120),
                  bottomLeft: Radius.circular(12),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrls.isNotEmpty
                      ? imageUrls.first
                      : "https://images.unsplash.com/photo-1505373877841-8d25f7d46678?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80",
                  height: 140,
                  width: 120,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 140,
                    width: 120,
                    color: Colors.grey[200],
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 140,
                    width: 120,
                    color: Colors.grey[200],
                    child: Icon(Icons.error),
                  ),
                ),
              ),

              // Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Event name
                      Text(
                        event['name'] ?? 'Unknown Event',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 4),

                      // Location
                      Text(
                        event['location'] ?? 'Location not specified',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),

                      SizedBox(height: 4),

                      // // Event types
                      // Wrap(
                      //   spacing: 4,
                      //   runSpacing: 2,
                      //   children: eventTypes.take(3).map((type) {
                      //     return Chip(
                      //       label: Text(type, style: TextStyle(fontSize: 10)),
                      //       backgroundColor: AppColors.primaryColor.withOpacity(
                      //         0.2,
                      //       ),
                      //       materialTapTargetSize:
                      //           MaterialTapTargetSize.shrinkWrap,
                      //       visualDensity: VisualDensity.compact,
                      //     );
                      //   }).toList(),
                      // ),
                      SizedBox(height: 8),

                      // Price
                      Text(
                        'LKR ${price.toStringAsFixed(2)} per person',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 4),
                    ],
                  ),
                ),
              ),

              // Rating & Difficulty
              Padding(
                padding: const EdgeInsets.only(right: 12.0, top: 12),
                child: Column(
                  children: [
                    // Rating
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18),
                        SizedBox(width: 2),
                        Text(
                          rating.toStringAsFixed(1),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),

                    // Difficulty
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getDifficultyColor(event['difficulty']),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        event['difficulty'] ?? 'Easy',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
}

// Placeholder for AddEventForm (you already have this)
class AddEventForm extends StatelessWidget {
  final Function(Map<String, dynamic>) onSubmit;

  const AddEventForm({required this.onSubmit, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Event')),
      body: Center(child: Text('Add Event Form')),
    );
  }
}
