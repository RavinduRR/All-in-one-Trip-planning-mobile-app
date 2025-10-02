import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddRentalVehicleForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;

  const AddRentalVehicleForm({required this.onSubmit, super.key});

  @override
  State<AddRentalVehicleForm> createState() => _AddRentalVehicleFormState();
}

class _AddRentalVehicleFormState extends State<AddRentalVehicleForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _ownerPhoneController = TextEditingController();
  final TextEditingController _ownerEmailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  String? _selectedCity;
  String? _selectedGearType;
  String? _selectedFuelType;
  bool _isLoading = false;

  // Lists for multiple image URLs
  final List<String> _imageUrls = [];

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Lists for dropdown options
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

  final List<String> _gearTypes = ["Manual", "Automatic"];
  final List<String> _fuelTypes = ["Petrol", "Diesel", "Electric", "Hybrid"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Rental Vehicle'),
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
                    // Vehicle Brand
                    TextFormField(
                      controller: _brandController,
                      decoration: InputDecoration(
                        labelText: 'Vehicle Brand *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.directions_car),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter vehicle brand';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Vehicle Model
                    TextFormField(
                      controller: _modelController,
                      decoration: InputDecoration(
                        labelText: 'Vehicle Model *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.model_training),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter vehicle model';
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

                    // Price per day
                    TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'Price per Day (LKR) *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price per day';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Gear Type Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedGearType,
                      decoration: InputDecoration(
                        labelText: 'Gear Type *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.settings),
                      ),
                      items: _gearTypes.map((String type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedGearType = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select gear type';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Fuel Type Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedFuelType,
                      decoration: InputDecoration(
                        labelText: 'Fuel Type *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_gas_station),
                      ),
                      items: _fuelTypes.map((String type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedFuelType = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select fuel type';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Person Capacity
                    TextFormField(
                      controller: _capacityController,
                      decoration: InputDecoration(
                        labelText: 'Passenger Capacity *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter passenger capacity';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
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
                            if (_imageUrls.isEmpty) {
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

                    // Owner Name
                    TextFormField(
                      controller: _ownerNameController,
                      decoration: InputDecoration(
                        labelText: 'Owner Name *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter owner name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Owner Phone Number
                    TextFormField(
                      controller: _ownerPhoneController,
                      decoration: InputDecoration(
                        labelText: 'Owner Phone Number *',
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

                    // Owner Email
                    TextFormField(
                      controller: _ownerEmailController,
                      decoration: InputDecoration(
                        labelText: 'Owner Email Address *',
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

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Vehicle Description *',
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
                          'Add Rental Vehicle',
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

      setState(() {
        _isLoading = true;
      });

      try {
        // Create vehicle data map
        final vehicleData = {
          'brand': _brandController.text,
          'model': _modelController.text,
          'city': _selectedCity,
          'pricePerDay': double.parse(_priceController.text),
          'gearType': _selectedGearType,
          'fuelType': _selectedFuelType,
          'passengerCapacity': int.parse(_capacityController.text),
          'imageUrls': _imageUrls,
          'ownerName': _ownerNameController.text,
          'ownerPhone': _ownerPhoneController.text,
          'ownerEmail': _ownerEmailController.text,
          'description': _descriptionController.text,
          'geoCoord': {'lat': 0, 'lng': 0}, // Default coordinates
          'createdBy': _auth.currentUser?.uid ?? 'anonymous',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'isAvailable': true,
        };

        // Save to Firebase Firestore
        await _firestore.collection('rental_vehicles').add(vehicleData);

        // Call the onSubmit callback
        widget.onSubmit(vehicleData);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rental vehicle added successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back
        Navigator.pop(context);
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding rental vehicle: $e'),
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
    _brandController.dispose();
    _modelController.dispose();
    _priceController.dispose();
    _capacityController.dispose();
    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    _ownerEmailController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }
}
