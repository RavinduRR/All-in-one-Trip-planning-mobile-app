import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class RestaurantsMapScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? restaurants;
  final String? restaurantId;

  const RestaurantsMapScreen({super.key, this.restaurants, this.restaurantId});

  @override
  _RestaurantsMapScreenState createState() => _RestaurantsMapScreenState();
}

class _RestaurantsMapScreenState extends State<RestaurantsMapScreen> {
  LatLng? _currentLocation;
  List<Map<String, dynamic>> _restaurants = [];
  List<Map<String, dynamic>> _nearbyRestaurants = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final MapController _mapController = MapController();
  double _searchRadius = 2.0;
  Map<String, dynamic>? _selectedRestaurant;
  Polyline? _routePolyline;
  bool _showRoute = false;
  bool _isNavigating = false;
  Map<String, dynamic>? _navigatingToRestaurant;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      print('Initializing map...');
      await _checkLocationPermission();
      await _getCurrentLocation();

      // Use passed restaurants or fetch from OSM
      if (widget.restaurants != null) {
        print('Using passed restaurants: ${widget.restaurants!.length}');
        setState(() {
          _restaurants = widget.restaurants!;
        });
        _filterNearbyRestaurants();
      } else {
        await _fetchRestaurantsFromOSM();
      }

      // If a specific restaurant ID is provided, find and highlight it
      if (widget.restaurantId != null) {
        _highlightSelectedRestaurant();
      }
    } catch (e) {
      print('Error initializing map: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load map: $e';
      });
    }
  }

  void _highlightSelectedRestaurant() {
    final selected = _restaurants.firstWhere(
      (restaurant) => restaurant['id'] == widget.restaurantId,
      orElse: () => {},
    );

    if (selected.isNotEmpty) {
      setState(() {
        _selectedRestaurant = selected;
      });
      // Zoom to the selected restaurant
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

  Future<void> _fetchRestaurantsFromOSM() async {
    if (_currentLocation == null) return;

    try {
      print('Fetching restaurants from OpenStreetMap...');

      // Define search area (in meters around current location)
      final double radius = _searchRadius * 1000;

      // Build Overpass API query
      final String query =
          '''
        [out:json];
        (
          node["amenity"="restaurant"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["amenity"="cafe"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
          node["amenity"="fast_food"](around:$radius,${_currentLocation!.latitude},${_currentLocation!.longitude});
        );
        out body;
      ''';

      final String encodedQuery = Uri.encodeComponent(query);
      final String url =
          'https://overpass-api.de/api/interpreter?data=$encodedQuery';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<Map<String, dynamic>> restaurants = [];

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

            restaurants.add({
              'id': element['id'].toString(),
              'name': tags['name'] ?? 'Unnamed Restaurant',
              'position': position,
              'cuisine': tags['cuisine'],
              'address': _buildAddressFromTags(tags),
              'distance': distance,
            });
          }
        }

        // If no restaurants found from OSM, use sample data
        if (restaurants.isEmpty) {
          print('No restaurants found from OSM, using sample data');
          restaurants = _getSampleRestaurants();
        }

        setState(() {
          _restaurants = restaurants;
          _nearbyRestaurants =
              restaurants; // All are nearby since we queried by radius
          _isLoading = false;
        });

        print('Found ${restaurants.length} restaurants from OSM');
      } else {
        print('HTTP error: ${response.statusCode}');
        _useSampleRestaurants();
      }
    } catch (e) {
      print('Error fetching from OSM: $e');
      _useSampleRestaurants();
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

  void _useSampleRestaurants() {
    print('Using sample restaurants as fallback');
    List<Map<String, dynamic>> sampleRestaurants = _getSampleRestaurants();

    setState(() {
      _restaurants = sampleRestaurants;
      _nearbyRestaurants = sampleRestaurants;
      _isLoading = false;
    });
  }

  void _filterNearbyRestaurants() {
    print('Filtering nearby restaurants...');
    if (_currentLocation == null) {
      print('No current location, showing all restaurants');
      setState(() {
        _nearbyRestaurants = _restaurants;
        _isLoading = false;
      });
      return;
    }

    // Calculate distance for each restaurant and filter by radius
    List<Map<String, dynamic>> nearby = _restaurants
        .map((restaurant) {
          final restaurantPos = restaurant['position'] as LatLng;
          final distance = _calculateDistance(
            _currentLocation!.latitude,
            _currentLocation!.longitude,
            restaurantPos.latitude,
            restaurantPos.longitude,
          );

          return {...restaurant, 'distance': distance};
        })
        .where((restaurant) {
          final distance = restaurant['distance'] as double;
          print('${restaurant['name']}: ${distance.toStringAsFixed(2)} km');
          return distance <= _searchRadius;
        })
        .toList();

    // Sort by distance (nearest first)
    nearby.sort(
      (a, b) => (a['distance'] as double).compareTo(b['distance'] as double),
    );

    print('Found ${nearby.length} nearby restaurants within $_searchRadius km');

    setState(() {
      _nearbyRestaurants = nearby;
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

  void _startNavigation(Map<String, dynamic> restaurant) {
    setState(() {
      _isNavigating = true;
      _navigatingToRestaurant = restaurant;
    });
    _fetchRoute(restaurant['position'] as LatLng);
  }

  void _stopNavigation() {
    setState(() {
      _isNavigating = false;
      _navigatingToRestaurant = null;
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

  List<Map<String, dynamic>> _getSampleRestaurants() {
    return [
      {
        'name': 'Colombo Cafe',
        'cuisine': 'Sri Lankan',
        'position': LatLng(6.9271, 79.8612),
        'address': '123 Galle Road, Colombo',
        'distance': 0.0,
        'id': '1',
      },
      {
        'name': 'Seafood Paradise',
        'cuisine': 'Seafood',
        'position': LatLng(6.9200, 79.8600),
        'address': '456 Marine Drive, Colombo',
        'distance': 0.8,
        'id': '2',
      },
      {
        'name': 'Spice Garden',
        'cuisine': 'Indian',
        'position': LatLng(6.9300, 79.8500),
        'address': '789 Union Place, Colombo',
        'distance': 1.2,
        'id': '3',
      },
    ];
  }

  void _showRestaurantDetails(Map<String, dynamic> restaurant) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(restaurant['name'] ?? 'Restaurant'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (restaurant['cuisine'] != null)
                Text('Cuisine: ${restaurant['cuisine']}'),
              SizedBox(height: 8),
              Text(
                '📍 ${restaurant['distance']?.toStringAsFixed(1)} km away',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              if (restaurant['address'] != null)
                Text('${restaurant['address']}'),
              SizedBox(height: 8),
              if (_showRoute &&
                  _navigatingToRestaurant?['id'] == restaurant['id'])
                Text(
                  'Navigation active',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          if (_isNavigating &&
              _navigatingToRestaurant?['id'] == restaurant['id'])
            TextButton(
              onPressed: () {
                _stopNavigation();
                Navigator.pop(context);
              },
              child: Text('Stop Navigation'),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (_isNavigating &&
                  _navigatingToRestaurant?['id'] == restaurant['id']) {
                // Update route if already navigating to this restaurant
                _fetchRoute(restaurant['position'] as LatLng);
              } else {
                // Start new navigation
                _startNavigation(restaurant);
              }
            },
            child: Text(
              _isNavigating &&
                      _navigatingToRestaurant?['id'] == restaurant['id']
                  ? 'Update Route'
                  : 'Start Navigation',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openInOSM(Map<String, dynamic> restaurant) async {
    final LatLng position = restaurant['position'];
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
    _fetchRestaurantsFromOSM();
  }

  void _showAllRestaurants() {
    setState(() {
      _nearbyRestaurants = _restaurants;
      _searchRadius = 5.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.restaurantId != null
              ? 'Restaurant Location'
              : 'Nearby Restaurants',
        ),
        backgroundColor: const Color.fromARGB(255, 160, 183, 236),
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
          if (widget.restaurantId == null)
            IconButton(
              icon: Icon(Icons.list),
              onPressed: _showAllRestaurants,
              tooltip: 'Show all restaurants',
            ),
        ],
      ),
      body: Column(
        children: [
          // Navigation Banner
          if (_isNavigating && _navigatingToRestaurant != null)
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
                          'Navigating to ${_navigatingToRestaurant!['name']}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          '${_navigatingToRestaurant!['distance']?.toStringAsFixed(1)} km away',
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

          if (widget.restaurantId == null)
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                    '${_nearbyRestaurants.length} restaurants found nearby',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_currentLocation != null)
                    Text(
                      'Your location: ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}',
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
            initialZoom: widget.restaurantId != null ? 15.0 : 13.0,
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

            if (_nearbyRestaurants.isNotEmpty)
              MarkerLayer(
                markers: _nearbyRestaurants.map((restaurant) {
                  final position = restaurant['position'] as LatLng;
                  final isSelected =
                      _selectedRestaurant != null &&
                      _selectedRestaurant!['id'] == restaurant['id'];
                  final isNavigatingTo =
                      _isNavigating &&
                      _navigatingToRestaurant?['id'] == restaurant['id'];

                  return Marker(
                    point: position,
                    width: isNavigatingTo ? 70 : (isSelected ? 60 : 50),
                    height: isNavigatingTo ? 70 : (isSelected ? 60 : 50),
                    child: GestureDetector(
                      onTap: () => _showRestaurantDetails(restaurant),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isNavigatingTo
                              ? Colors.blue
                              : (isSelected ? Colors.green : Colors.red),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: isNavigatingTo ? 4 : (isSelected ? 3 : 2),
                          ),
                        ),
                        child: Icon(
                          isNavigatingTo ? Icons.flag : Icons.restaurant,
                          color: Colors.white,
                          size: isNavigatingTo ? 40 : (isSelected ? 35 : 30),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

            if (_currentLocation != null && widget.restaurantId == null)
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

        if (_nearbyRestaurants.isNotEmpty && widget.restaurantId == null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _nearbyRestaurants.length,
                itemBuilder: (context, index) {
                  final restaurant = _nearbyRestaurants[index];
                  final isNavigatingTo =
                      _isNavigating &&
                      _navigatingToRestaurant?['id'] == restaurant['id'];

                  return GestureDetector(
                    onTap: () => _showRestaurantDetails(restaurant),
                    child: Container(
                      width: 200,
                      margin: EdgeInsets.only(right: 12),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isNavigatingTo
                            ? Colors.blue.withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: isNavigatingTo
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            restaurant['name'] ?? 'Restaurant',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: isNavigatingTo
                                  ? Colors.blue
                                  : Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${restaurant['distance']?.toStringAsFixed(1)} km away',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          if (restaurant['cuisine'] != null)
                            Text(
                              restaurant['cuisine'],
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
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

        if (widget.restaurantId == null)
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: _fetchRestaurantsFromOSM,
              backgroundColor: const Color.fromARGB(255, 160, 183, 236),
              mini: true,
              heroTag: 'refresh_fab',
              child: Icon(Icons.refresh),
            ),
          ),
      ],
    );
  }
}
