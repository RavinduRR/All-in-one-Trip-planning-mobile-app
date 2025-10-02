import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:allinone/Colors/Colors.dart';

class AddEventForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;

  const AddEventForm({required this.onSubmit, super.key});

  @override
  _AddEventFormState createState() => _AddEventFormState();
}

class _AddEventFormState extends State<AddEventForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedDifficulty;
  final List<String> _selectedEventTypes = [];
  final List<String> _imageUrls = [];
  bool _isLoading = false;

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Event types dropdown options
  final List<String> _eventTypes = [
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

  // Difficulty levels
  final List<String> _difficultyLevels = [
    'Easy',
    'Moderate',
    'Challenging',
    'Expert',
  ];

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

  void _toggleEventType(String eventType) {
    setState(() {
      if (_selectedEventTypes.contains(eventType)) {
        _selectedEventTypes.remove(eventType);
      } else {
        _selectedEventTypes.add(eventType);
      }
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

      if (_selectedEventTypes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select at least one event type'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        // Create event data map
        final eventData = {
          'name': _nameController.text,
          'description': _descriptionController.text,
          'location': _locationController.text,
          'duration': _durationController.text,
          'difficulty': _selectedDifficulty,
          'eventTypes': _selectedEventTypes,
          'pricePerPerson': double.tryParse(_priceController.text) ?? 0.0,
          'imageUrls': _imageUrls,
          'contactEmail': _emailController.text,
          'contactPhone': _phoneController.text,
          'createdBy': _auth.currentUser?.uid ?? 'anonymous',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'status': 'active',
          'participants': 0,
          'rating': 0.0,
          'totalRatings': 0,
        };

        // Save to Firebase Firestore in 'events' collection
        await _firestore.collection('events').add(eventData);

        // Call the onSubmit callback
        widget.onSubmit(eventData);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Event added successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back
        Navigator.pop(context);
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding event: $e'),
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Event'),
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
                    // Event Name
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Event Name *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.event),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter event name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Event Description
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
                    SizedBox(height: 16),

                    // Location
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Location *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter location';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Duration
                    TextFormField(
                      controller: _durationController,
                      decoration: InputDecoration(
                        labelText: 'Duration (e.g., 2 hours, 1 day) *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.access_time),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter duration';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Difficulty Level
                    DropdownButtonFormField<String>(
                      initialValue: _selectedDifficulty,
                      decoration: InputDecoration(
                        labelText: 'Difficulty Level *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag),
                      ),
                      items: _difficultyLevels.map((String level) {
                        return DropdownMenuItem<String>(
                          value: level,
                          child: Text(level),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedDifficulty = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select difficulty level';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Event Types (Multiple Selection)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Event Types *',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Select one or more event types:',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _eventTypes.map((type) {
                            final isSelected = _selectedEventTypes.contains(
                              type,
                            );
                            return FilterChip(
                              label: Text(type),
                              selected: isSelected,
                              onSelected: (selected) => _toggleEventType(type),
                              selectedColor: AppColors.primaryColor,
                              checkmarkColor: Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            );
                          }).toList(),
                        ),
                        if (_selectedEventTypes.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 12),
                              Text(
                                'Selected Types:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: _selectedEventTypes.map((type) {
                                  return Chip(
                                    label: Text(type),
                                    backgroundColor: AppColors.primaryColor
                                        .withOpacity(0.2),
                                    deleteIcon: Icon(Icons.close, size: 16),
                                    onDeleted: () => _toggleEventType(type),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        if (_selectedEventTypes.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'Please select at least one event type',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Price per person
                    TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'Price per Person (LKR) *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Contact Email
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Contact Email *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter contact email';
                        }
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Contact Phone Number
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Contact Phone Number *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter contact phone number';
                        }
                        // Basic phone number validation (at least 10 digits)
                        if (!RegExp(
                          r'^[0-9]{10,}$',
                        ).hasMatch(value.replaceAll(RegExp(r'[^0-9]'), ''))) {
                          return 'Please enter a valid phone number';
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
                            labelText: 'Add Image URL (press enter to add) *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.image),
                            suffixIcon: IconButton(
                              icon: Icon(Icons.add),
                              onPressed: _addImageUrl,
                            ),
                          ),
                          onFieldSubmitted: (value) => _addImageUrl(),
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
                          'Add Event',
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

  @override
  void dispose() {
    // Clean up controllers
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
