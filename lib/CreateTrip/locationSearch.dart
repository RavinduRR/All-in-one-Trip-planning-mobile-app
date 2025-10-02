import 'dart:convert';
import 'dart:math';

import 'package:allinone/CreateTrip/CreateList.dart';
import 'package:allinone/CreateTrip/WebViewLocation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';

class AttractionsMapScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? attractions;
  final String? attractionId;

  const AttractionsMapScreen({super.key, this.attractions, this.attractionId});

  @override
  _AttractionsMapScreenState createState() => _AttractionsMapScreenState();
}

class _AttractionsMapScreenState extends State<AttractionsMapScreen> {
  LatLng? _currentLocation;
  List<Map<String, dynamic>> _attractions = [];
  List<Map<String, dynamic>> _nearbyAttractions = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final MapController _mapController = MapController();
  double _searchRadius = 2.0;
  Map<String, dynamic>? _selectedAttraction;
  Polyline? _routePolyline;
  bool _showRoute = false;
  bool _isNavigating = false;
  Map<String, dynamic>? _navigatingToAttraction;

  List<Map<String, dynamic>> _tripPlans = [];

  // District dropdown
  String? _selectedDistrict;
  final List<Map<String, dynamic>> _sriLankanDistricts = [
    {"name": "Colombo", "lat": 6.9271, "lng": 79.8612},
    {"name": "Kandy", "lat": 7.2906, "lng": 80.6337},
    {"name": "Galle", "lat": 6.0329, "lng": 80.2168},
    {"name": "Negombo", "lat": 7.2086, "lng": 79.8357},
    {"name": "Nuwara Eliya", "lat": 6.9497, "lng": 80.7891},
    {"name": "Jaffna", "lat": 9.6615, "lng": 80.0255},
    {"name": "Trincomalee", "lat": 8.5874, "lng": 81.2152},
    {"name": "Anuradhapura", "lat": 8.3114, "lng": 80.4037},
    {"name": "Polonnaruwa", "lat": 7.9403, "lng": 81.0189},
    {"name": "Bentota", "lat": 6.4210, "lng": 79.9988},
    {"name": "Hikkaduwa", "lat": 6.1477, "lng": 80.1006},
    {"name": "Ella", "lat": 6.8667, "lng": 81.0463},
    {"name": "Arugam Bay", "lat": 6.8510, "lng": 81.8341},
    {"name": "Batticaloa", "lat": 7.7167, "lng": 81.7000},
    {"name": "Matara", "lat": 5.9485, "lng": 80.5353},
    {"name": "Hambantota", "lat": 6.1240, "lng": 81.1185},
    {"name": "Kurunegala", "lat": 7.4863, "lng": 80.3623},
    {"name": "Ratnapura", "lat": 6.6828, "lng": 80.3992},
    {"name": "Kalutara", "lat": 6.5854, "lng": 79.9607},
    {"name": "Dambulla", "lat": 7.8567, "lng": 80.6491},
    {"name": "Sigiriya", "lat": 7.9570, "lng": 80.7603},
    {"name": "Mannar", "lat": 8.9776, "lng": 79.9090},
    {"name": "Kilinochchi", "lat": 9.4004, "lng": 80.3999},
    {"name": "Vavuniya", "lat": 8.7514, "lng": 80.4971},
    {"name": "Badulla", "lat": 6.9934, "lng": 81.0550},
    {"name": "Kegalle", "lat": 7.2513, "lng": 80.3464},
  ];

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      print('Initializing attractions map...');
      await _checkLocationPermission();
      await _getCurrentLocation();

      // Use passed attractions or fetch from OSM
      if (widget.attractions != null) {
        print('Using passed attractions: ${widget.attractions!.length}');
        setState(() {
          _attractions = widget.attractions!;
        });
        _filterNearbyAttractions();
      } else {
        await _fetchAttractionsFromOSM();
      }

      // If a specific attraction ID is provided, find and highlight it
      if (widget.attractionId != null) {
        _highlightSelectedAttraction();
      }
    } catch (e) {
      print('Error initializing map: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load map: $e';
      });
    }
  }

  void _onDistrictSelected(String? districtName) {
    if (districtName != null) {
      final district = _sriLankanDistricts.firstWhere(
        (d) => d['name'] == districtName,
        orElse: () => {},
      );

      if (district.isNotEmpty) {
        setState(() {
          _selectedDistrict = districtName;
          _currentLocation = LatLng(
            district['lat'] as double,
            district['lng'] as double,
          );
          _isLoading = true;
        });

        // Fetch attractions for the selected district
        _fetchAttractionsFromOSM();
      }
    }
  }

  void _highlightSelectedAttraction() {
    final selected = _attractions.firstWhere(
      (attraction) => attraction['id'] == widget.attractionId,
      orElse: () => {},
    );

    if (selected.isNotEmpty) {
      setState(() {
        _selectedAttraction = selected;
      });
      // Zoom to the selected attraction
      final position = selected['position'] as LatLng;
      _mapController.move(position, 15.0);
    }
  }

  Future<void> _checkLocationPermission() async {
    print('Checking location permission...');
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('Location services are disabled');
      setState(() {
        _errorMessage =
            'Location services are disabled. Using default location.';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('Location permissions are denied');
        setState(() {
          _errorMessage =
              'Location permissions are denied. Using default location.';
        });
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permissions are permanently denied');
      setState(() {
        _errorMessage =
            'Location permissions are permanently denied. Using default location.';
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      print('Getting current location...');
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      print('Current location: ${position.latitude}, ${position.longitude}');
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      print('Error getting location: $e');
      // Default to Colombo if location fails
      setState(() {
        _currentLocation = LatLng(6.9271, 79.8612);
        print('Using default location: Colombo');
      });
    }
  }

  Future<void> _fetchAttractionsFromOSM() async {
    if (_currentLocation == null) return;

    try {
      print(
        'Fetching attractions from OpenStreetMap for location: $_currentLocation',
      );

      // Define search area (in meters around selected location)
      final double radius = _searchRadius * 1000;

      // Build Overpass API query for attractions
      final String query =
          '''
        [out:json];
        (
          node["historic"="monument"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["tourism"="museum"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["tourism"="viewpoint"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["leisure"="park"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["natural"="beach"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["amenity"="place_of_worship"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
        );
        out body;
      ''';

      final String encodedQuery = Uri.encodeComponent(query);
      final String url =
          'https://overpass-api.de/api/interpreter?data=$encodedQuery';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<Map<String, dynamic>> attractions = [];

        for (var element in data['elements']) {
          if (element['type'] == 'node' && element['tags'] != null) {
            final tags = element['tags'];
            final LatLng position = LatLng(element['lat'], element['lon']);

            // Calculate distance from current location
            final distance = _calculateDistance(
              _currentLocation!.latitude,
              _currentLocation!.longitude,
              position.latitude,
              position.longitude,
            );

            // Determine the type of attraction
            String type = 'Attraction';
            if (tags['tourism'] == 'museum')
              type = 'Museum';
            else if (tags['historic'] == 'monument')
              type = 'Monument';
            else if (tags['tourism'] == 'viewpoint')
              type = 'Viewpoint';
            else if (tags['leisure'] == 'park')
              type = 'Park';
            else if (tags['natural'] == 'beach')
              type = 'Beach';
            else if (tags['amenity'] == 'place_of_worship')
              type = 'Place of Worship';

            // Try to get image from Wikimedia Commons based on the attraction name
            String imageUrl = await _getAttractionImage(tags['name'] ?? '');

            attractions.add({
              'id': element['id'].toString(),
              'name': tags['name'] ?? 'Unnamed Attraction',
              'position': position,
              'type': type,
              'address': _buildAddressFromTags(tags),
              'distance': distance,
              'imageUrl': imageUrl,
            });
          }
        }

        setState(() {
          _attractions = attractions;
          _nearbyAttractions = attractions;
          _isLoading = false;
        });

        print('Found ${attractions.length} attractions from OSM');
      }
    } catch (e) {
      print('Error fetching from OSM: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<String> _getAttractionImage(String attractionName) async {
    if (attractionName.isEmpty) return '';

    try {
      // This is a simplified example - in a real app, you'd want to use a proper API
      // like Wikimedia Commons API to search for images
      final List<String> sampleImages = [];

      // Return a random image for demo purposes
      final random = Random();
      return sampleImages[random.nextInt(sampleImages.length)];
    } catch (e) {
      print('Error getting attraction image: $e');
      return '';
    }
  }

  String _buildAddressFromTags(Map<String, dynamic> tags) {
    List<String> addressParts = [];
    if (tags['addr:housenumber'] != null) {
      addressParts.add(tags['addr:housenumber']);
    }
    if (tags['addr:street'] != null) addressParts.add(tags['addr:street']);
    if (tags['addr:city'] != null) addressParts.add(tags['addr:city']);

    return addressParts.isNotEmpty
        ? addressParts.join(', ')
        : 'Address not available';
  }

  void _filterNearbyAttractions() {
    print('Filtering nearby attractions...');
    if (_currentLocation == null) {
      print('No current location, showing all attractions');
      setState(() {
        _nearbyAttractions = _attractions;
        _isLoading = false;
      });
      return;
    }

    // Calculate distance for each attraction and filter by radius
    List<Map<String, dynamic>> nearby = _attractions
        .map((attraction) {
          final attractionPos = attraction['position'] as LatLng;
          final distance = _calculateDistance(
            _currentLocation!.latitude,
            _currentLocation!.longitude,
            attractionPos.latitude,
            attractionPos.longitude,
          );

          return {...attraction, 'distance': distance};
        })
        .where((attraction) {
          final distance = attraction['distance'] as double;
          print('${attraction['name']}: ${distance.toStringAsFixed(2)} km');
          return distance <= _searchRadius;
        })
        .toList();

    // Sort by distance (nearest first)
    nearby.sort(
      (a, b) => (a['distance'] as double).compareTo(b['distance'] as double),
    );

    print('Found ${nearby.length} nearby attractions within $_searchRadius km');

    setState(() {
      _nearbyAttractions = nearby;
      _isLoading = false;
    });
  }

  Future<void> _fetchRoute(LatLng destination) async {
    if (_currentLocation == null) return;

    try {
      print('Fetching route from OSRM...');

      // Use OSRM (Open Source Routing Machine) API
      final String url =
          'https://router.project-osrm.org/route/v1/driving/'
          '${_currentLocation!.longitude},${_currentLocation!.latitude};'
          '${destination.longitude},${destination.latitude}'
          '?overview=full&geometries=geojson';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == 'Ok') {
          final geometry = data['routes'][0]['geometry'];
          final coordinates = geometry['coordinates'] as List;

          // Convert coordinates to LatLng points
          List<LatLng> points = coordinates.map((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble());
          }).toList();

          setState(() {
            _routePolyline = Polyline(
              points: points,
              strokeWidth: 4,
              color: Colors.blue.withOpacity(0.7),
            );
            _showRoute = true;
          });

          // Zoom to fit both current location and destination
          _zoomToFitRoute(points);
        }
      } else {
        print('Failed to fetch route: ${response.statusCode}');
        _showSimpleRoute(destination);
      }
    } catch (e) {
      print('Error fetching route: $e');
      _showSimpleRoute(destination);
    }
  }

  void _showSimpleRoute(LatLng destination) {
    // Fallback: create a simple straight line route
    if (_currentLocation != null) {
      setState(() {
        _routePolyline = Polyline(
          points: [_currentLocation!, destination],
          strokeWidth: 4,
          color: Colors.blue.withOpacity(0.7),
        );
        _showRoute = true;
      });
    }
  }

  void _zoomToFitRoute(List<LatLng> points) {
    if (points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = min(minLat, point.latitude);
      maxLat = max(maxLat, point.latitude);
      minLng = min(minLng, point.longitude);
      maxLng = max(maxLng, point.longitude);
    }

    // Add some padding
    final center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);

    // Calculate zoom level based on bounding box
    final latDelta = maxLat - minLat;
    final lngDelta = maxLng - minLng;
    final zoom = 11 - max(log(latDelta) / ln10, log(lngDelta) / ln10);

    _mapController.move(center, zoom.toDouble());
  }

  void _startNavigation(Map<String, dynamic> attraction) {
    setState(() {
      _isNavigating = true;
      _navigatingToAttraction = attraction;
    });
    _fetchRoute(attraction['position'] as LatLng);
  }

  void _stopNavigation() {
    setState(() {
      _isNavigating = false;
      _navigatingToAttraction = null;
      _routePolyline = null;
      _showRoute = false;
    });
  }

  void _clearRoute() {
    setState(() {
      _routePolyline = null;
      _showRoute = false;
    });
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371;

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  void _showAttractionDetails(Map<String, dynamic> attraction) {
    // Check if already in trip plan
    final isInTripPlan = _tripPlans.any(
      (plan) => plan['id'] == attraction['id'],
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Attraction Image
              if (attraction['imageUrl'] != null &&
                  attraction['imageUrl'].isNotEmpty)
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(attraction['imageUrl']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              SizedBox(height: 16),

              // Attraction Name
              Text(
                attraction['name'] ?? 'Attraction',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),

              // Attraction Type
              if (attraction['type'] != null)
                Text(
                  'Type: ${attraction['type']}',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              SizedBox(height: 8),

              // Distance
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.blue),
                  SizedBox(width: 4),
                  Text(
                    '${attraction['distance']?.toStringAsFixed(1)} km away',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: 8),

              // Address
              if (attraction['address'] != null)
                Text(
                  '📍 ${attraction['address']}',
                  style: TextStyle(fontSize: 16),
                ),
              SizedBox(height: 16),

              // Navigation Status
              if (_showRoute &&
                  _navigatingToAttraction?['id'] == attraction['id'])
                Text(
                  'Navigation active',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              SizedBox(height: 16),

              // Add to Trip Plan Button - NEW
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (isInTripPlan) {
                      _removeFromTripPlan(attraction);
                    } else {
                      _addToTripPlan(attraction);
                    }
                    Navigator.pop(context);
                  },
                  icon: Icon(isInTripPlan ? Icons.check : Icons.add, size: 20),
                  label: Text(
                    isInTripPlan ? 'Added to Trip Plan' : 'Add to Trip Plan',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isInTripPlan
                        ? Colors.green
                        : Colors.purple,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              SizedBox(height: 12),

              // Web Search Button Row
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _openGoogleImagesSearch(attraction);
                      },
                      icon: Icon(Icons.image_search, size: 20),
                      label: Text('Search Images'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _openGoogleSearch(attraction);
                      },
                      icon: Icon(Icons.search, size: 20),
                      label: Text('Web Search'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close Button
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Close'),
                  ),

                  // Stop Navigation Button (if navigating to this attraction)
                  if (_isNavigating &&
                      _navigatingToAttraction?['id'] == attraction['id'])
                    TextButton(
                      onPressed: () {
                        _stopNavigation();
                        Navigator.pop(context);
                      },
                      child: Text('Stop Navigation'),
                    ),

                  // Navigation Button
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_isNavigating &&
                          _navigatingToAttraction?['id'] == attraction['id']) {
                        // Update route if already navigating to this attraction
                        _fetchRoute(attraction['position'] as LatLng);
                      } else {
                        // Start new navigation
                        _startNavigation(attraction);
                      }
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.navigation),
                    label: Text(
                      _isNavigating &&
                              _navigatingToAttraction?['id'] == attraction['id']
                          ? 'Update Route'
                          : 'Start Navigation',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Open Google Images search
  Future<void> _openGoogleImagesSearch(Map<String, dynamic> attraction) async {
    final attractionName = attraction['name'] ?? 'Attraction';
    final encodedName = Uri.encodeComponent(
      '$attractionName tourist attraction',
    );
    final searchUrl = 'https://www.google.com/search?q=$encodedName&tbm=isch';

    try {
      if (await canLaunchUrl(Uri.parse(searchUrl))) {
        await launchUrl(
          Uri.parse(searchUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showBrowserError();
      }
    } catch (e) {
      _showBrowserError();
    }
  }

  // Open regular Google search
  Future<void> _openGoogleSearch(Map<String, dynamic> attraction) async {
    final attractionName = attraction['name'] ?? 'Attraction';
    final encodedName = Uri.encodeComponent(
      '$attractionName tourist attraction',
    );
    final searchUrl = 'https://www.google.com/search?q=$encodedName';

    try {
      if (await canLaunchUrl(Uri.parse(searchUrl))) {
        await launchUrl(
          Uri.parse(searchUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showBrowserError();
      }
    } catch (e) {
      _showBrowserError();
    }
  }

  // Show error message if browser can't be opened
  void _showBrowserError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('No web browser available'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  // NEW METHOD: Open web search for the attraction in external browser
  Future<void> _openWebSearch(Map<String, dynamic> attraction) async {
    final attractionName = attraction['name'] ?? 'Attraction';
    final encodedName = Uri.encodeComponent(attractionName);

    // Create a Google Images search URL
    final searchUrl = 'https://www.google.com/search?q=$encodedName&tbm=isch';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            WebViewScreen(url: searchUrl, title: 'Images of $attractionName'),
      ),
    );

    if (await canLaunchUrl(Uri.parse(searchUrl))) {
      await launchUrl(
        Uri.parse(searchUrl),
        mode: LaunchMode.externalApplication, // Opens in external browser
      );
    } else {
      throw 'Could not launch $searchUrl';
    }
  }

  Future<void> _openInOSM(Map<String, dynamic> attraction) async {
    final LatLng position = attraction['position'];
    final String url =
        'https://www.openstreetmap.org/?mlat=${position.latitude}&mlon=${position.longitude}#map=17/${position.latitude}/${position.longitude}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  void _zoomToLocation(LatLng location) {
    _mapController.move(location, 15.0);
  }

  void _updateSearchRadius(double radius) {
    setState(() {
      _searchRadius = radius;
    });
    _fetchAttractionsFromOSM();
  }

  void _showAllAttractions() {
    setState(() {
      _nearbyAttractions = _attractions;
      _searchRadius = 5.0;
    });
  }

  // Add to trip plan
  void _addToTripPlan(Map<String, dynamic> attraction) {
    setState(() {
      _tripPlans.add({...attraction});
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${attraction['name']} to trip plan'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Remove from trip plan
  void _removeFromTripPlan(Map<String, dynamic> attraction) {
    setState(() {
      _tripPlans.removeWhere((plan) => plan['id'] == attraction['id']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${attraction['name']} from trip plan'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.attractionId != null
              ? 'Attraction Location'
              : 'Nearby Attractions',
        ),
        backgroundColor: const Color.fromARGB(255, 160, 236, 183),
        actions: [
          if (_isNavigating)
            IconButton(
              icon: Icon(Icons.stop),
              onPressed: _stopNavigation,
              tooltip: 'Stop Navigation',
            ),
          IconButton(
            icon: Icon(Icons.my_location),
            onPressed: () {
              if (_currentLocation != null) {
                _zoomToLocation(_currentLocation!);
              }
            },
          ),
          if (_tripPlans.isNotEmpty)
            IconButton(
              icon: Stack(
                children: [
                  Icon(Icons.list),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        _tripPlans.length.toString(),
                        style: TextStyle(color: Colors.white, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CreateListScreen(tripPlans: _tripPlans),
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Navigation Banner
          if (_isNavigating && _navigatingToAttraction != null)
            Container(
              padding: EdgeInsets.all(12),
              color: Colors.blue.withOpacity(0.1),
              child: Row(
                children: [
                  Icon(Icons.navigation, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Navigating to ${_navigatingToAttraction!['name']}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          '${_navigatingToAttraction!['distance']?.toStringAsFixed(1)} km away',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: _stopNavigation,
                    iconSize: 20,
                  ),
                ],
              ),
            ),

          if (widget.attractionId == null)
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // District Dropdown
                  Text(
                    'Select District:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDistrict,
                        isExpanded: true,
                        hint: Text('Select a district'),
                        items: _sriLankanDistricts
                            .map<DropdownMenuItem<String>>((district) {
                              return DropdownMenuItem<String>(
                                value: district['name'] as String,
                                child: Text(district['name'] as String),
                              );
                            })
                            .toList(),
                        onChanged: _onDistrictSelected,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  Text(
                    'Search Radius: ${_searchRadius.toStringAsFixed(1)} km',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _searchRadius,
                    min: 0.5,
                    max: 50.0,
                    divisions: 9,
                    label: '${_searchRadius.toStringAsFixed(1)} km',
                    onChanged: _updateSearchRadius,
                  ),
                  Text(
                    '${_nearbyAttractions.length} attractions found nearby',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_currentLocation != null)
                    Text(
                      _selectedDistrict != null
                          ? 'Selected location: ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)} ($_selectedDistrict)'
                          : 'Your location: ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),
          Expanded(child: _buildMapBody()),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_isNavigating)
            FloatingActionButton(
              onPressed: _stopNavigation,
              backgroundColor: Colors.red,
              heroTag: 'stop_navigation',
              child: Icon(Icons.stop),
            ),
          SizedBox(height: 16),
          FloatingActionButton(
            onPressed: () {
              if (_currentLocation != null) {
                _zoomToLocation(_currentLocation!);
              }
            },
            backgroundColor: Colors.blue,
            heroTag: 'location_fab',
            child: Icon(Icons.my_location),
          ),
        ],
      ),
    );
  }

  Widget _buildMapBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning, size: 50, color: Colors.orange),
              SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeMap,
                child: Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final initialLocation = _currentLocation ?? LatLng(6.9271, 79.8612);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: initialLocation,
            initialZoom: widget.attractionId != null ? 15.0 : 13.0,
            onTap: (tapPosition, point) {
              // Clear selection when tapping on empty map area
              setState(() {
                _selectedAttraction = null;
              });
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.allinone',
            ),

            // Route polyline
            if (_routePolyline != null)
              PolylineLayer(polylines: [_routePolyline!]),

            if (_currentLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentLocation!,
                    width: 50,
                    height: 50,
                    child: Icon(
                      Icons.location_on,
                      color: Colors.blue,
                      size: 40,
                    ),
                  ),
                ],
              ),

            // ATTRACTION MARKERS - SIMPLIFIED VERSION
            if (_nearbyAttractions.isNotEmpty)
              MarkerLayer(
                markers: _nearbyAttractions.map((attraction) {
                  final position = attraction['position'] as LatLng;
                  final isSelected =
                      _selectedAttraction != null &&
                      _selectedAttraction!['id'] == attraction['id'];
                  final isNavigatingTo =
                      _isNavigating &&
                      _navigatingToAttraction?['id'] == attraction['id'];

                  // Choose different icons based on attraction type
                  IconData iconData = Icons.place;
                  Color color = Colors.purple;

                  if (attraction['type'] == 'Museum') {
                    iconData = Icons.museum;
                    color = Colors.brown;
                  } else if (attraction['type'] == 'Park') {
                    iconData = Icons.park;
                    color = Colors.green;
                  } else if (attraction['type'] == 'Beach') {
                    iconData = Icons.beach_access;
                    color = Colors.blue;
                  } else if (attraction['type'] == 'Monument') {
                    iconData = Icons.account_balance;
                    color = Colors.orange;
                  } else if (attraction['type'] == 'Temple' ||
                      attraction['type'] == 'Place of Worship') {
                    iconData = Icons.temple_buddhist;
                    color = Colors.red;
                  } else if (attraction['type'] == 'Viewpoint') {
                    iconData = Icons.visibility;
                    color = Colors.teal;
                  }

                  return Marker(
                    point: position,
                    width: isNavigatingTo ? 70 : (isSelected ? 60 : 50),
                    height: isNavigatingTo ? 70 : (isSelected ? 60 : 50),
                    child: InkWell(
                      onTap: () {
                        print('Marker tapped: ${attraction['name']}');
                        setState(() {
                          _selectedAttraction = attraction;
                        });
                        _showAttractionDetails(attraction);
                        _zoomToLocation(position);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isNavigatingTo
                              ? Colors.blue
                              : (isSelected ? Colors.green : color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: isNavigatingTo ? 4 : (isSelected ? 3 : 2),
                          ),
                        ),
                        child: Icon(
                          isNavigatingTo ? Icons.flag : iconData,
                          color: Colors.white,
                          size: isNavigatingTo ? 40 : (isSelected ? 35 : 30),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

            if (_currentLocation != null && widget.attractionId == null)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _currentLocation!,
                    color: Colors.blue.withOpacity(0.1),
                    borderColor: Colors.blue,
                    borderStrokeWidth: 2,
                    useRadiusInMeter: true,
                    radius: _searchRadius * 1000,
                  ),
                ],
              ),
          ],
        ),

        if (_nearbyAttractions.isNotEmpty && widget.attractionId == null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _nearbyAttractions.length,
                itemBuilder: (context, index) {
                  final attraction = _nearbyAttractions[index];
                  final isNavigatingTo =
                      _isNavigating &&
                      _navigatingToAttraction?['id'] == attraction['id'];
                  final isSelected =
                      _selectedAttraction != null &&
                      _selectedAttraction!['id'] == attraction['id'];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAttraction = attraction;
                      });
                      _showAttractionDetails(attraction);
                      // Zoom to the selected attraction
                      _zoomToLocation(attraction['position'] as LatLng);
                    },
                    child: Container(
                      width: 220,
                      margin: EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blue.withOpacity(0.1)
                            : isNavigatingTo
                            ? Colors.blue.withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(color: Colors.blue, width: 2)
                            : isNavigatingTo
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Attraction Image
                          if (attraction['imageUrl'] != null &&
                              attraction['imageUrl'].isNotEmpty)
                            Container(
                              width: 80,
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomLeft: Radius.circular(12),
                                ),
                                image: DecorationImage(
                                  image: CachedNetworkImageProvider(
                                    attraction['imageUrl'],
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),

                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    attraction['name'] ?? 'Attraction',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: isSelected
                                          ? Colors.blue
                                          : isNavigatingTo
                                          ? Colors.blue
                                          : Colors.black,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '${attraction['distance']?.toStringAsFixed(1)} km away',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  if (attraction['type'] != null)
                                    Text(
                                      attraction['type'],
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  if (isNavigatingTo)
                                    Text(
                                      'Navigating...',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  SizedBox(height: 4),
                                  ElevatedButton(
                                    onPressed: () =>
                                        _startNavigation(attraction),
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size(0, 0),
                                    ),
                                    child: Text(
                                      'Navigate',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

        if (widget.attractionId == null)
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: _fetchAttractionsFromOSM,
              backgroundColor: const Color.fromARGB(255, 160, 236, 183),
              mini: true,
              heroTag: 'refresh_fab',
              child: Icon(Icons.refresh),
            ),
          ),
      ],
    );
  }
}
