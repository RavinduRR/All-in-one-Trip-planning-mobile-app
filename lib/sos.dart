import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui'; // Import for ImageFilter.blur

class SOSPage extends StatefulWidget {
  const SOSPage({super.key});

  @override
  State<SOSPage> createState() => _SOSPageState();
}

class _SOSPageState extends State<SOSPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _allEmergencyContacts = [];
  List<Map<String, dynamic>> _filteredContacts = [];
  String _selectedFilter = 'All';
  String _selectedDistrict = "";

  // List of districts for search suggestions
  final List<String> _districts = [
    "Colombo",
    "Gampaha",
    "Kalutara",
    "Kandy",
    "Matale",
    "Nuwara Eliya",
    "Galle",
    "Matara",
    "Hambantota",
    "Jaffna",
    "Kilinochchi",
    "Mannar",
    "Vavuniya",
    "Mullaitivu",
    "Batticaloa",
    "Ampara",
    "Trincomalee",
    "Kurunegala",
    "Puttalam",
    "Anuradhapura",
    "Polonnaruwa",
    "Badulla",
    "Monaragala",
    "Ratnapura",
    "Kegalle",
  ];

  @override
  void initState() {
    super.initState();
    _loadEmergencyContacts();
  }

  Future<void> _loadEmergencyContacts() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('emergency_contacts')
          .get();

      List<Map<String, dynamic>> contacts = [];
      for (var doc in snapshot.docs) {
        contacts.add({'id': doc.id, ...doc.data() as Map<String, dynamic>});
      }

      setState(() {
        _allEmergencyContacts = contacts;
        _filteredContacts = contacts;
      });
    } catch (e) {
      print('Error loading emergency contacts: $e');
    }
  }

  void _filterContacts(String query) {
    setState(() {
      if (query.isEmpty && _selectedDistrict.isEmpty) {
        _filteredContacts = _allEmergencyContacts;
      } else {
        _filteredContacts = _allEmergencyContacts.where((contact) {
          final district = contact['district']?.toString().toLowerCase() ?? '';
          final name = contact['name']?.toString().toLowerCase() ?? '';
          final type = contact['type']?.toString().toLowerCase() ?? '';

          // Also check if any phone number matches
          final phones = contact['phone'] is List
              ? (contact['phone'] as List).join(' ').toLowerCase()
              : '';

          // Apply district filter if selected
          final districtMatch =
              _selectedDistrict.isEmpty ||
              district.contains(_selectedDistrict.toLowerCase());

          // Apply search query filter
          final queryMatch =
              query.isEmpty ||
              district.contains(query.toLowerCase()) ||
              name.contains(query.toLowerCase()) ||
              type.contains(query.toLowerCase()) ||
              phones.contains(query.toLowerCase());

          return districtMatch && queryMatch;
        }).toList();
      }
    });
  }

  void _filterByType(String type) {
    setState(() {
      _selectedFilter = type;
      if (type == 'All') {
        _filteredContacts = _allEmergencyContacts;
      } else {
        _filteredContacts = _allEmergencyContacts
            .where((contact) => contact['type'] == type)
            .toList();
      }
    });
  }

  // Function to make a phone call
  Future<void> _makeCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      // Show error if the device can't make calls
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot make calls on this device'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Function to show emergency number selection
  void _showEmergencyNumberSelection() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Emergency Call',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select an emergency number to call:'),
              SizedBox(height: 16),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  // NEW: Function to show emergency number selection with call buttons
  void _showEmergencyNumberSelectionWithCall() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Emergency Call',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select an emergency number to call:'),
                const SizedBox(height: 16),
                // Emergency number 119 with call button
                Card(
                  color: const Color(0xFFFFEBEE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.emergency, color: Colors.red),
                    title: const Text(
                      '119',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    subtitle: const Text('General Emergency'),
                    trailing: IconButton(
                      icon: const Icon(Icons.call, color: Colors.green),
                      onPressed: () {
                        Navigator.pop(context);
                        _makeCall('119');
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Emergency number 118 with call button
                Card(
                  color: const Color(0xFFFFEBEE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.emergency, color: Colors.red),
                    title: const Text(
                      '118',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    subtitle: const Text('Tourist Emergency'),
                    trailing: IconButton(
                      icon: const Icon(Icons.call, color: Colors.green),
                      onPressed: () {
                        Navigator.pop(context);
                        _makeCall('118');
                      },
                    ),
                  ),
                ),
                //110
                Card(
                  color: const Color(0xFFFFEBEE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.emergency, color: Colors.red),
                    title: const Text(
                      '110',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    subtitle: const Text('Ambulance / Fire & Rescue'),
                    trailing: IconButton(
                      icon: const Icon(Icons.call, color: Colors.green),
                      onPressed: () {
                        Navigator.pop(context);
                        _makeCall('118');
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.8,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Custom App Bar for the dialog
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Text(
                          'Emergency Contacts',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),

                  // District Dropdown Search (like hotel page)
                  Padding(
                    padding: const EdgeInsets.all(26.0),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedDistrict.isNotEmpty
                            ? _selectedDistrict
                            : null,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Select district",
                          icon: Icon(
                            Icons.location_on,
                            color: Colors.grey[600],
                          ),
                        ),
                        dropdownColor: Colors.white.withOpacity(0.95),
                        items: [
                          DropdownMenuItem<String>(
                            value: "",
                            child: Text(
                              "All districts",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          ..._districts.map((district) {
                            return DropdownMenuItem<String>(
                              value: district,
                              child: Text(district),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedDistrict = value ?? "";
                            _filterContacts(_searchController.text);
                          });
                        },
                      ),
                    ),
                  ),

                  // Type Filter Chips
                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        const SizedBox(width: 16),
                        _buildFilterChip('All'),
                        _buildFilterChip('Police'),
                        _buildFilterChip('Hospital'),
                        _buildFilterChip('Fire'),
                        _buildFilterChip('Ambulance'),
                        _buildFilterChip('Tourist Police'),
                        const SizedBox(width: 16),
                      ],
                    ),
                  ),

                  Expanded(
                    child: _filteredContacts.isEmpty
                        ? const Center(
                            child: Text('No emergency contacts found'),
                          )
                        : ListView.builder(
                            itemCount: _filteredContacts.length,
                            itemBuilder: (context, index) {
                              final contact = _filteredContacts[index];
                              return _buildContactCard(contact);
                            },
                          ),
                  ),
                ],
              ),
            ),

            // Floating Emergency Dial Button in bottom right corner
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                onPressed:
                    _showEmergencyNumberSelectionWithCall, // Updated to use the new function
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                child: const Icon(Icons.emergency, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        label: Text(label),
        selected: _selectedFilter == label,
        onSelected: (selected) {
          _filterByType(selected ? label : 'All');
        },
        backgroundColor: Colors.grey[300],
        selectedColor: Colors.red[300],
        labelStyle: TextStyle(
          color: _selectedFilter == label ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _buildContactCard(Map<String, dynamic> contact) {
    // Handle both single phone number and multiple phone numbers
    final phoneNumbers = contact['phone'] is List
        ? (contact['phone'] as List).whereType<String>().toList()
        : [contact['phone']?.toString() ?? ''];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red,
          child: Icon(_getIconForType(contact['type']), color: Colors.white),
        ),
        title: Text(
          contact['name'] ?? 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contact['district'] != null)
              Text('District: ${contact['district']}'),
            if (contact['description'] != null &&
                contact['description'].toString().isNotEmpty)
              Text('Description: ${contact['description']}'),
            // Show all phone numbers
            ...phoneNumbers.where((phone) => phone.isNotEmpty).map((phone) {
              return Text('Phone: $phone');
            }),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (phoneNumbers.isNotEmpty && phoneNumbers.first.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.call, color: Colors.green),
                onPressed: () =>
                    _showCallConfirmation(phoneNumbers.first, contact['name']),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(String? type) {
    switch (type?.toLowerCase()) {
      case 'police':
        return Icons.local_police;
      case 'hospital':
        return Icons.local_hospital;
      case 'fire':
        return Icons.fire_extinguisher;
      case 'ambulance':
        return Icons.medical_services;
      case 'tourist police':
        return Icons.tour;
      default:
        return Icons.emergency;
    }
  }

  void _showCallConfirmation(String phoneNumber, String? contactName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Call'),
        content: Text('Call ${contactName ?? 'this contact'} at $phoneNumber?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _makeCall(phoneNumber);
            },
            child: const Text('Call', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
