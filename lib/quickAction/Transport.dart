import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:allinone/quickAction/VehicalDetails.dart';
import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

class RentalVehiclesPage extends StatefulWidget {
  const RentalVehiclesPage({super.key});

  @override
  State<RentalVehiclesPage> createState() => _RentalVehiclesPageState();
}

class _RentalVehiclesPageState extends State<RentalVehiclesPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _searchQuery = "";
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
                        "Rental Vehicles in Sri Lanka",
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
                      //           builder: (context) => AddRentalVehicleForm(
                      //             onSubmit: (vehicleData) {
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

                  // City Dropdown
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50.0),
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

            // Vehicle List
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
                  stream: _getVehiclesStream(),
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
                          "No rental vehicles available",
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    final vehicles = snapshot.data!.docs;

                    // Client-side filtering for combined search
                    List<QueryDocumentSnapshot> filteredVehicles = vehicles;

                    if (_searchQuery.isNotEmpty && _selectedCity.isNotEmpty) {
                      filteredVehicles = vehicles.where((vehicle) {
                        final vehicleData =
                            vehicle.data() as Map<String, dynamic>;
                        final brand = (vehicleData['brand'] ?? '')
                            .toString()
                            .toLowerCase();
                        final model = (vehicleData['model'] ?? '')
                            .toString()
                            .toLowerCase();
                        final city = (vehicleData['city'] ?? '').toString();

                        return (brand.contains(_searchQuery) ||
                                model.contains(_searchQuery)) &&
                            city == _selectedCity;
                      }).toList();
                    } else if (_searchQuery.isNotEmpty) {
                      filteredVehicles = vehicles.where((vehicle) {
                        final vehicleData =
                            vehicle.data() as Map<String, dynamic>;
                        final brand = (vehicleData['brand'] ?? '')
                            .toString()
                            .toLowerCase();
                        final model = (vehicleData['model'] ?? '')
                            .toString()
                            .toLowerCase();

                        return brand.contains(_searchQuery) ||
                            model.contains(_searchQuery);
                      }).toList();
                    } else if (_selectedCity.isNotEmpty) {
                      filteredVehicles = vehicles.where((vehicle) {
                        final vehicleData =
                            vehicle.data() as Map<String, dynamic>;
                        final city = (vehicleData['city'] ?? '').toString();
                        return city == _selectedCity;
                      }).toList();
                    }

                    if (filteredVehicles.isEmpty) {
                      return Center(
                        child: Text(
                          "No vehicles found matching your search",
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredVehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle =
                            filteredVehicles[index].data()
                                as Map<String, dynamic>;
                        final vehicleId = filteredVehicles[index].id;
                        return RentalVehicleCard(
                          vehicle: vehicle,
                          vehicleId: vehicleId,
                          onVehicleUpdated: () {},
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
  Stream<QuerySnapshot> _getVehiclesStream() {
    if (_searchQuery.isEmpty && _selectedCity.isEmpty) {
      // No filters - return all vehicles
      return _firestore.collection('rental_vehicles').snapshots();
    } else if (_searchQuery.isNotEmpty && _selectedCity.isEmpty) {
      // Only search filter
      return _firestore
          .collection('rental_vehicles')
          .where('brand', isGreaterThanOrEqualTo: _searchQuery)
          .where('brand', isLessThan: '${_searchQuery}z')
          .snapshots();
    } else if (_searchQuery.isEmpty && _selectedCity.isNotEmpty) {
      // Only city filter
      return _firestore
          .collection('rental_vehicles')
          .where('city', isEqualTo: _selectedCity)
          .snapshots();
    } else {
      // Return all vehicles for client-side filtering of both fields
      return _firestore.collection('rental_vehicles').snapshots();
    }
  }
}

// ================= RENTAL VEHICLE CARD ==================
class RentalVehicleCard extends StatelessWidget {
  final Map<String, dynamic> vehicle;
  final String vehicleId;
  final VoidCallback onVehicleUpdated;

  const RentalVehicleCard({
    required this.vehicle,
    required this.vehicleId,
    required this.onVehicleUpdated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrls = vehicle['imageUrls'] is List
        ? List<String>.from(vehicle['imageUrls'] as List)
        : [];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                RentalVehicleDetailPage(vehicle: vehicle, vehicleId: vehicleId),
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
                const Color.fromARGB(147, 245, 234, 133),
                Colors.grey[50]!,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Vehicle Image
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(120),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrls.isNotEmpty
                      ? imageUrls.first
                      : "https://images.unsplash.com/photo-1549399542-7e821f5e3b6d?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80",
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
                    child: Icon(Icons.directions_car),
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
                      // Vehicle brand and model
                      Text(
                        '${vehicle['brand'] ?? 'Unknown'} ${vehicle['model'] ?? ''}',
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
                        vehicle['city'] ?? 'City not specified',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),

                      SizedBox(height: 4),

                      // Gear and Fuel type
                      Text(
                        '${vehicle['gearType'] ?? 'Manual'} • ${vehicle['fuelType'] ?? 'Petrol'}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),

                      SizedBox(height: 4),

                      // Passenger capacity
                      Text(
                        '${vehicle['passengerCapacity'] ?? '4'} passengers',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),

                      SizedBox(height: 8),

                      // Price per day
                      Text(
                        vehicle['pricePerDay'] != null
                            ? 'LKR ${vehicle['pricePerDay']}/day'
                            : 'Price not available',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Availability & Contact
              Padding(
                padding: const EdgeInsets.only(right: 12.0, top: 12),
                child: Column(
                  children: [
                    // Availability status
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (vehicle['isAvailable'] ?? true)
                            ? Colors.green
                            : Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (vehicle['isAvailable'] ?? true)
                            ? 'Available'
                            : 'Booked',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    SizedBox(height: 8),

                    // // Contact owner
                    // GestureDetector(
                    //   onTap: () {
                    //     // Implement contact functionality
                    //   },
                    //   child: Icon(Icons.phone, color: Colors.blue, size: 24),
                    // ),

                    // SizedBox(height: 4),

                    // Text(
                    //   "Contact",
                    //   style: TextStyle(fontSize: 12, color: Colors.blue),
                    // ),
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
