import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddHotelForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;

  const AddHotelForm({required this.onSubmit, super.key});

  @override
  State<AddHotelForm> createState() => _AddHotelFormState();
}

class _AddHotelFormState extends State<AddHotelForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _facilitiesController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  String? _selectedCity;
  double _rating = 0.0;
  bool _isLoading = false;

  // List to store multiple image URLs
  final List<String> _imageUrls = [];
  // List to store facilities as array
  final List<String> _facilitiesList = [];

  // Firebase Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // List of Sri Lankan cities
  final List<String> _cities = [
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Hotel'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hotel Name
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Hotel Name *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.hotel),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter hotel name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // City Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCity,
                      decoration: InputDecoration(
                        labelText: 'City *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      items: _cities.map((String city) {
                        return DropdownMenuItem<String>(
                          value: city,
                          child: Text(city),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCity = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a city';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Location/Address
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Full Address *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      maxLines: 2,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter hotel address';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Price
                    TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'Price Range (e.g., \$50-\$100 per night) *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price range';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Facilities
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _facilitiesController,
                          decoration: InputDecoration(
                            labelText: 'Add Facility (press enter to add)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.room_service),
                            suffixIcon: IconButton(
                              icon: Icon(Icons.add),
                              onPressed: _addFacility,
                            ),
                          ),
                          onFieldSubmitted: (value) => _addFacility(),
                        ),
                        SizedBox(height: 8),
                        if (_facilitiesList.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Facilities:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: _facilitiesList.map((facility) {
                                  return Chip(
                                    label: Text(facility),
                                    onDeleted: () => _removeFacility(facility),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Image URLs
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _imageUrlController,
                          decoration: InputDecoration(
                            labelText: 'Add Image URL (press enter to add)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.image),
                            suffixIcon: IconButton(
                              icon: Icon(Icons.add),
                              onPressed: _addImageUrl,
                            ),
                          ),
                          onFieldSubmitted: (value) => _addImageUrl(),
                          validator: (value) {
                            if (_imageUrls.isEmpty &&
                                (value == null || value.isEmpty)) {
                              return 'Please add at least one image URL';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 8),
                        if (_imageUrls.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Image URLs:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: _imageUrls.map((url) {
                                  return Chip(
                                    label: SizedBox(
                                      width: 100,
                                      child: Text(
                                        url.length > 20
                                            ? '${url.substring(0, 20)}...'
                                            : url,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    onDeleted: () => _removeImageUrl(url),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Phone Number
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Email
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email Address *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter email address';
                        }
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Rating
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rating *',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Slider(
                                value: _rating,
                                min: 0,
                                max: 5,
                                divisions: 10,
                                label: _rating.toStringAsFixed(1),
                                onChanged: (double value) {
                                  setState(() {
                                    _rating = value;
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: 16),
                            Text(
                              _rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return Icon(
                              index < _rating.floor()
                                  ? Icons.star
                                  : (index < _rating.ceil()
                                        ? Icons.star_half
                                        : Icons.star_border),
                              color: Colors.amber,
                              size: 24,
                            );
                          }),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description *',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter description';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Add Hotel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _addFacility() {
    final facility = _facilitiesController.text.trim();
    if (facility.isNotEmpty && !_facilitiesList.contains(facility)) {
      setState(() {
        _facilitiesList.add(facility);
        _facilitiesController.clear();
      });
    }
  }

  void _removeFacility(String facility) {
    setState(() {
      _facilitiesList.remove(facility);
    });
  }

  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty &&
        Uri.parse(url).isAbsolute &&
        !_imageUrls.contains(url)) {
      setState(() {
        _imageUrls.add(url);
        _imageUrlController.clear();
      });
    } else if (url.isNotEmpty && !Uri.parse(url).isAbsolute) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid URL'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImageUrl(String url) {
    setState(() {
      _imageUrls.remove(url);
    });
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_imageUrls.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please add at least one image URL'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_facilitiesList.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please add at least one facility'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        // Create hotel data map
        final hotelData = {
          'name': _nameController.text,
          'city': _selectedCity,
          'address': _locationController.text,
          'price': _priceController.text,
          'facilities': _facilitiesList, // Now using the facilities list
          'imageUrls': _imageUrls, // Now using the image URLs list
          'phone': _phoneController.text,
          'email': _emailController.text,
          'description': _descriptionController.text,
          'rating': _rating,
          'geoCoord': {'lat': 0, 'lng': 0}, // Default coordinates
          'createdBy': _auth.currentUser?.uid ?? 'anonymous',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        // Save to Firebase Firestore
        await _firestore.collection('hotels').add(hotelData);

        // Call the onSubmit callback
        widget.onSubmit(hotelData);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hotel added successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back
        Navigator.pop(context);
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding hotel: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    // Clean up controllers
    _nameController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _facilitiesController.dispose();
    _imageUrlController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
