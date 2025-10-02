import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:allinone/quickAction/HotelDetail.dart';
import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class HotelsPage extends StatefulWidget {
  const HotelsPage({super.key});

  @override
  State<HotelsPage> createState() => _HotelsPageState();
}

class _HotelsPageState extends State<HotelsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _districtSearchQuery = "";
  String _selectedCity = "";
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // List of Sri Lankan cities
  final List<String> _sriLankanCities = [
    "Colombo",
    "Kandy",
    "Galle",
    "Negombo",
    "Nuwara Eliya",
    "Jaffna",
    "Trincomalee",
    "Anuradhapura",
    "Polonnaruwa",
    "Bentota",
    "Hikkaduwa",
    "Ella",
    "Arugam Bay",
    "Batticaloa",
    "Matara",
    "Hambantota",
    "Kurunegala",
    "Ratnapura",
    "Kalutara",
    "Dambulla",
    "Sigiriya",
    "Mannar",
    "Kilinochchi",
    "Vavuniya",
    "Badulla",
    "Kegalle",
  ];

  DateTime? _checkInDate;
  DateTime? _checkOutDate;

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
          if (_checkOutDate != null && picked.isAfter(_checkOutDate!)) {
            _checkOutDate = picked.add(Duration(days: 1));
          }
        } else {
          _checkOutDate = picked;
        }
      });
    }
  }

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
                      foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                      title: const Text(
                        "Hotels in Sri Lanka",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 10),

                  // 🔎 City Dropdown Search
                  Padding(
                    padding: const EdgeInsets.fromLTRB(50.0, 0, 50.0, 12.0),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: themeProvider.useTransparentMode
                            ? AppColors.transparent
                            : AppColors.solidWhite,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCity.isNotEmpty
                            ? _selectedCity
                            : null,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Select city",
                          icon: Icon(
                            Icons.location_city,
                            color: Colors.grey[600],
                          ),
                        ),
                        dropdownColor: Colors.white.withOpacity(0.95),
                        items: [
                          DropdownMenuItem<String>(
                            value: "",
                            child: Text(
                              "All cities",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          ..._sriLankanCities.map((city) {
                            return DropdownMenuItem<String>(
                              value: city,
                              child: Text(city),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedCity = value ?? "";
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 🏨 Hotel List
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
                  stream: _getHotelsStream(),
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
                          "No hotels available",
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    final hotels = snapshot.data!.docs;

                    // Client-side filtering for combined search
                    List<QueryDocumentSnapshot> filteredHotels = hotels;

                    if (_districtSearchQuery.isNotEmpty &&
                        _selectedCity.isNotEmpty) {
                      filteredHotels = hotels.where((hotel) {
                        final hotelData = hotel.data() as Map<String, dynamic>;
                        final name = (hotelData['name'] ?? '')
                            .toString()
                            .toLowerCase();
                        final city = (hotelData['city'] ?? '').toString();

                        return name.contains(_districtSearchQuery) &&
                            city == _selectedCity;
                      }).toList();
                    } else if (_districtSearchQuery.isNotEmpty) {
                      filteredHotels = hotels.where((hotel) {
                        final hotelData = hotel.data() as Map<String, dynamic>;
                        final name = (hotelData['name'] ?? '')
                            .toString()
                            .toLowerCase();
                        return name.contains(_districtSearchQuery);
                      }).toList();
                    } else if (_selectedCity.isNotEmpty) {
                      filteredHotels = hotels.where((hotel) {
                        final hotelData = hotel.data() as Map<String, dynamic>;
                        final city = (hotelData['city'] ?? '').toString();
                        return city == _selectedCity;
                      }).toList();
                    }

                    if (filteredHotels.isEmpty) {
                      return Center(
                        child: Text(
                          "No hotels found matching your search",
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredHotels.length,
                      itemBuilder: (context, index) {
                        final hotel =
                            filteredHotels[index].data()
                                as Map<String, dynamic>;
                        final hotelId = filteredHotels[index].id;
                        return HotelCard(
                          hotel: hotel,
                          hotelId: hotelId,
                          onHotelUpdated: () {},
                        );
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

  // Method to get the appropriate stream based on search queries
  Stream<QuerySnapshot> _getHotelsStream() {
    if (_districtSearchQuery.isEmpty && _selectedCity.isEmpty) {
      // No filters - return all hotels
      return _firestore.collection('hotels').snapshots();
    } else if (_districtSearchQuery.isNotEmpty && _selectedCity.isEmpty) {
      // Only name search filter
      return _firestore
          .collection('hotels')
          .where('name', isGreaterThanOrEqualTo: _districtSearchQuery)
          .where('name', isLessThan: '${_districtSearchQuery}z')
          .snapshots();
    } else if (_districtSearchQuery.isEmpty && _selectedCity.isNotEmpty) {
      // Only city filter
      return _firestore
          .collection('hotels')
          .where('city', isEqualTo: _selectedCity)
          .snapshots();
    } else {
      // Return all hotels for client-side filtering of both fields
      return _firestore.collection('hotels').snapshots();
    }
  }

  String _monthName(int month) {
    const months = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month];
  }
}

// ================= HOTEL CARD ==================
class HotelCard extends StatelessWidget {
  final Map<String, dynamic> hotel;
  final String hotelId;
  final VoidCallback onHotelUpdated;

  const HotelCard({
    required this.hotel,
    required this.hotelId,
    required this.onHotelUpdated,
    super.key,
  });

  // Open Google Maps with hotel location
  Future<void> _openHotelInGoogleMaps() async {
    final hotelName = hotel['name'] ?? 'Hotel';
    final hotelCity = hotel['city'] ?? '';
    final hotelAddress = hotel['address'] ?? '';

    // Create search query - prioritize address, then city, then just hotel name
    String searchQuery;

    if (hotelAddress.isNotEmpty) {
      searchQuery = '$hotelName, $hotelAddress';
    } else if (hotelCity.isNotEmpty) {
      searchQuery = '$hotelName, $hotelCity';
    } else {
      searchQuery = hotelName;
    }

    final encodedQuery = Uri.encodeComponent(searchQuery);
    final url = 'https://www.google.com/maps/search/?api=1&query=$encodedQuery';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch Google Maps';
    }
  }

  // Show map options dialog
  void _showMapOptions(BuildContext context) {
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
                'View Hotel Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.map, color: AppColors.primaryColor),
                title: Text('Open in Google Maps'),
                subtitle: Text('View hotel location and directions'),
                onTap: () {
                  Navigator.pop(context);
                  _openHotelInGoogleMaps();
                },
              ),
              ListTile(
                leading: Icon(Icons.directions, color: AppColors.primaryColor),
                title: Text('Get Directions'),
                subtitle: Text('Navigate to this hotel'),
                onTap: () {
                  Navigator.pop(context);
                  _getDirections();
                },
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

  // Get directions to hotel
  Future<void> _getDirections() async {
    final hotelName = hotel['name'] ?? 'Hotel';
    final hotelCity = hotel['city'] ?? '';
    final hotelAddress = hotel['address'] ?? '';

    String destination;

    if (hotelAddress.isNotEmpty) {
      destination = '$hotelName, $hotelAddress';
    } else if (hotelCity.isNotEmpty) {
      destination = '$hotelName, $hotelCity';
    } else {
      destination = hotelName;
    }

    final encodedDestination = Uri.encodeComponent(destination);
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=$encodedDestination';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch Google Maps for directions';
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrls = hotel['imageUrls'] is List
        ? List<String>.from(hotel['imageUrls'] as List)
        : [];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HotelDetailPage(hotel: hotel, hotelId: hotelId),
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
                const Color.fromARGB(98, 117, 188, 247),
                Colors.grey[50]!,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Hotel Image
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(120),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrls.isNotEmpty
                      ? imageUrls.first
                      : "https://images.unsplash.com/photo-1566073771259-6a8506099945?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80",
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
                      // Hotel name
                      Text(
                        hotel['name'] ?? 'Unknown Hotel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 4),

                      // City
                      Text(
                        hotel['city'] ?? 'City not specified',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),

                      SizedBox(height: 4),

                      // Room type
                      Text(
                        hotel['roomType'] ?? 'One Person Per Night',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),

                      SizedBox(height: 8),

                      // Price
                      Text(
                        hotel['price'] != null
                            ? 'LKR ${hotel['price']}'
                            : 'Price not available',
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

              // Rating & Reviews
              Padding(
                padding: const EdgeInsets.only(right: 12.0, top: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18),
                        SizedBox(width: 2),
                        Text(
                          (hotel['rating'] ?? 4.5).toString(),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        _showMapOptions(context);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        // child: Row(
                        //   mainAxisSize: MainAxisSize.min,
                        //   children: [
                        //     Icon(Icons.map, size: 12, color: Colors.white),
                        //     SizedBox(width: 4),
                        //     Text(
                        //       "Show on map",
                        //       style: TextStyle(
                        //         fontSize: 11,
                        //         color: Colors.white,
                        //         fontWeight: FontWeight.bold,
                        //       ),
                        //     ),
                        //   ],
                        // ),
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
}
