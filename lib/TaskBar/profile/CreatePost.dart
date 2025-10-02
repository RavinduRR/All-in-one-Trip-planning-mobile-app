// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';

// class CreatePostDialog extends StatefulWidget {
//   final String userId;
//   final Map<String, dynamic> userData;

//   const CreatePostDialog({
//     super.key,
//     required this.userId,
//     required this.userData,
//   });

//   @override
//   _CreatePostDialogState createState() => _CreatePostDialogState();
// }

// class _CreatePostDialogState extends State<CreatePostDialog> {
//   final TextEditingController _captionController = TextEditingController();
//   final TextEditingController _locationController = TextEditingController();
//   final TextEditingController _imageUrlController = TextEditingController();
//   final List<String> _imageUrls = [];
//   final List<File> _selectedImages = [];
//   String? _selectedFeeling;
//   String? _selectedActivity;
//   bool _isLoading = false;

//   final List<String> _feelings = [
//     '😊Happy',
//     '😍Loved',
//     '😜Crazy',
//     '🤗Wonderful',
//     '🥲Sad',
//     '😯Excited',
//     '🫡Proud',
//   ];

//   final List<String> _activities = [
//     '🎮Playing',
//     '🚶Travelling',
//     '💁Supporting',
//     '👷Working',
//     '🛒Shopping',
//     '🤠Relaxing',
//     '🥂Celebrating',
//   ];

//   final ImagePicker _imagePicker = ImagePicker();

//   @override
//   Widget build(BuildContext context) {
//     final user = widget.userData;
//     final profileImage = user['profileImage'] ?? 'assets/profile/1.jpg';
//     final username = user['username'] ?? 'User';

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.75,
//       padding: EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Create Post',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               IconButton(
//                 icon: Icon(Icons.close),
//                 onPressed: () => Navigator.pop(context),
//               ),
//             ],
//           ),
//           Divider(),

//           Expanded(
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // User Profile and Name
//                   Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 20,
//                         backgroundImage: AssetImage(profileImage),
//                       ),
//                       SizedBox(width: 12),
//                       Text(
//                         username,
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 16),

//                   // Caption
//                   TextField(
//                     controller: _captionController,
//                     decoration: InputDecoration(
//                       hintText: "What's on your mind?",
//                       border: InputBorder.none,
//                     ),
//                     maxLines: 4,
//                   ),
//                   SizedBox(height: 16),

//                   // Image URLs
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Add Image URL:',
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextField(
//                               controller: _imageUrlController,
//                               decoration: InputDecoration(
//                                 hintText: 'Enter image URL',
//                                 border: OutlineInputBorder(),
//                               ),
//                             ),
//                           ),
//                           IconButton(
//                             icon: Icon(Icons.add),
//                             onPressed: _addImageUrl,
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 8),
//                     ],
//                   ),

//                   // Upload from device
//                   ElevatedButton.icon(
//                     onPressed: _pickImageFromGallery,
//                     icon: Icon(Icons.photo_library),
//                     label: Text('Add from Gallery'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue[50],
//                       foregroundColor: Colors.blue,
//                     ),
//                   ),
//                   SizedBox(height: 8),

//                   // Selected Images Preview
//                   if (_imageUrls.isNotEmpty || _selectedImages.isNotEmpty)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Images:',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                         SizedBox(height: 8),
//                         Wrap(
//                           spacing: 8,
//                           runSpacing: 8,
//                           children: [
//                             ..._imageUrls.map(
//                               (url) => _buildImageChip(url, true),
//                             ),
//                             ..._selectedImages.map(
//                               (file) => _buildImageChip(file.path, false),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 16),
//                       ],
//                     ),

//                   // Feelings Dropdown
//                   DropdownButtonFormField<String>(
//                     initialValue: _selectedFeeling,
//                     decoration: InputDecoration(
//                       labelText: 'How are you feeling?',
//                       border: OutlineInputBorder(),
//                     ),
//                     items: _feelings.map((String feeling) {
//                       return DropdownMenuItem<String>(
//                         value: feeling,
//                         child: Text(feeling),
//                       );
//                     }).toList(),
//                     onChanged: (String? value) {
//                       setState(() {
//                         _selectedFeeling = value;
//                       });
//                     },
//                   ),
//                   SizedBox(height: 16),

//                   // Activities Dropdown
//                   DropdownButtonFormField<String>(
//                     initialValue: _selectedActivity,
//                     decoration: InputDecoration(
//                       labelText: 'What are you doing?',
//                       border: OutlineInputBorder(),
//                     ),
//                     items: _activities.map((String activity) {
//                       return DropdownMenuItem<String>(
//                         value: activity,
//                         child: Text(activity),
//                       );
//                     }).toList(),
//                     onChanged: (String? value) {
//                       setState(() {
//                         _selectedActivity = value;
//                       });
//                     },
//                   ),
//                   SizedBox(height: 16),

//                   // Location
//                   TextField(
//                     controller: _locationController,
//                     decoration: InputDecoration(
//                       labelText: 'Location',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.location_on),
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.search),
//                         onPressed: _searchLocation,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 24),
//                 ],
//               ),
//             ),
//           ),

//           // Save Button
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton(
//               onPressed: _isLoading ? null : _savePost,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue,
//                 foregroundColor: Colors.white,
//                 padding: EdgeInsets.symmetric(vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               child: _isLoading
//                   ? CircularProgressIndicator(color: Colors.white)
//                   : Text('Post'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageChip(String source, bool isUrl) {
//     return Chip(
//       label: SizedBox(
//         width: 60,
//         child: Text(
//           isUrl ? 'URL Image' : 'Gallery Image',
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(fontSize: 12),
//         ),
//       ),
//       avatar: isUrl ? Icon(Icons.link, size: 16) : Icon(Icons.photo, size: 16),
//       deleteIcon: Icon(Icons.close, size: 16),
//       onDeleted: () => _removeImage(source, isUrl),
//     );
//   }

//   void _addImageUrl() {
//     final url = _imageUrlController.text.trim();
//     if (url.isNotEmpty && !_imageUrls.contains(url)) {
//       setState(() {
//         _imageUrls.add(url);
//         _imageUrlController.clear();
//       });
//     }
//   }

//   Future<void> _pickImageFromGallery() async {
//     try {
//       final XFile? image = await _imagePicker.pickImage(
//         source: ImageSource.gallery,
//       );
//       if (image != null) {
//         setState(() {
//           _selectedImages.add(File(image.path));
//         });
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
//     }
//   }

//   void _removeImage(String source, bool isUrl) {
//     setState(() {
//       if (isUrl) {
//         _imageUrls.remove(source);
//       } else {
//         _selectedImages.removeWhere((file) => file.path == source);
//       }
//     });
//   }

//   void _searchLocation() {
//     // Implement location search functionality
//     // You can use Google Places API or any other location service
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Location search functionality would go here')),
//     );
//   }

//   Future<void> _savePost() async {
//     if (_captionController.text.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Please add a caption')));
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // Upload images to Firebase Storage (you'll need to implement this)
//       final List<String> uploadedImageUrls = await _uploadImages();

//       // Combine URL images and uploaded images
//       final allImageUrls = [..._imageUrls, ...uploadedImageUrls];

//       // Create post data
//       final postData = {
//         'userId': widget.userId,
//         'username': widget.userData['username'] ?? 'User',
//         'profileImage':
//             widget.userData['profileImage'] ?? 'assets/profile/1.jpg',
//         'caption': _captionController.text,
//         'imageUrls': allImageUrls,
//         'feeling': _selectedFeeling,
//         'activity': _selectedActivity,
//         'location': _locationController.text,
//         'createdAt': FieldValue.serverTimestamp(),
//         'updatedAt': FieldValue.serverTimestamp(),
//         'likes': 0,
//         'comments': 0,
//         'shares': 0,
//       };

//       // Save to Firebase
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(widget.userId)
//           .collection('posts')
//           .add(postData);

//       // Also save to main posts collection for global feed
//       await FirebaseFirestore.instance.collection('posts').add({
//         ...postData,
//         'userRef': FirebaseFirestore.instance
//             .collection('users')
//             .doc(widget.userId),
//       });

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Post created successfully!')));

//       Navigator.pop(context);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Failed to create post: $e')));
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<List<String>> _uploadImages() async {
//     // Implement image upload to Firebase Storage
//     // This is a placeholder - you'll need to add Firebase Storage integration
//     List<String> uploadedUrls = [];

//     for (final file in _selectedImages) {
//       // Upload each file to Firebase Storage and get download URL
//       // uploadedUrls.add(downloadUrl);
//     }

//     return uploadedUrls;
//   }

//   @override
//   void dispose() {
//     _captionController.dispose();
//     _locationController.dispose();
//     _imageUrlController.dispose();
//     super.dispose();
//   }
// }

// final String _cloudName = 'do6izlxtd';
//   final String _uploadPreset =
//       'social_media_uploads';

import 'package:allinone/Colors/Colors.dart';
import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

class CreatePostDialog extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const CreatePostDialog({
    super.key,
    required this.userId,
    required this.userData,
  });

  @override
  _CreatePostDialogState createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<CreatePostDialog> {
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final List<String> _imageUrls = [];
  final List<File> _selectedImages = [];
  String? _selectedFeeling;
  String? _selectedActivity;
  bool _isLoading = false;

  final List<String> _feelings = [
    '😊Happy',
    '😍Loved',
    '😜Crazy',
    '🤗Wonderful',
    '🥲Sad',
    '😯Excited',
    '🫡Proud',
  ];

  final List<String> _activities = [
    '🎮Playing',
    '🚶Travelling',
    '💁Supporting',
    '👷Working',
    '🛒Shopping',
    '🤠Relaxing',
    '🥂Celebrating',
  ];

  final ImagePicker _imagePicker = ImagePicker();

  // Cloudinary configuration - replace with your credentials
  final String _cloudName =
      'do6izlxtd'; // Your cloud name from Cloudinary dashboard
  final String _uploadPreset =
      'social_media_uploads'; // Created in Cloudinary settings

  @override
  Widget build(BuildContext context) {
    final user = widget.userData;
    final profileImage = user['profileImage'] ?? 'assets/profile/1.jpg';
    final username = user['username'] ?? 'User';
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Dialog(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Create Post',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Divider(),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Profile and Name
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: AssetImage(profileImage),
                        ),
                        SizedBox(width: 12),
                        Text(
                          username,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Caption
                    TextField(
                      controller: _captionController,
                      decoration: InputDecoration(
                        hintText: "What's on your mind?",
                        border: InputBorder.none,
                      ),
                      maxLines: 4,
                    ),
                    SizedBox(height: 16),

                    // Image URLs
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Image URL:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _imageUrlController,
                                decoration: InputDecoration(
                                  hintText: 'Enter image URL',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.add),
                              onPressed: _addImageUrl,
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                      ],
                    ),

                    // Upload from device
                    ElevatedButton.icon(
                      onPressed: _pickImageFromGallery,
                      icon: Icon(Icons.photo_library),
                      label: Text('Add from Gallery'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[50],
                        foregroundColor: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),

                    // Selected Images Preview
                    if (_imageUrls.isNotEmpty || _selectedImages.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Images:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ..._imageUrls.map(
                                (url) => _buildImageChip(url, true),
                              ),
                              ..._selectedImages.map(
                                (file) => _buildImageChip(file.path, false),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                        ],
                      ),

                    // Feelings Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedFeeling,
                      decoration: InputDecoration(
                        labelText: 'How are you feeling?',
                        border: OutlineInputBorder(),
                      ),
                      items: _feelings.map((String feeling) {
                        return DropdownMenuItem<String>(
                          value: feeling,
                          child: Text(feeling),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _selectedFeeling = value;
                        });
                      },
                    ),
                    SizedBox(height: 16),

                    // Activities Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedActivity,
                      decoration: InputDecoration(
                        labelText: 'What are you doing?',
                        border: OutlineInputBorder(),
                      ),
                      items: _activities.map((String activity) {
                        return DropdownMenuItem<String>(
                          value: activity,
                          child: Text(activity),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          _selectedActivity = value;
                        });
                      },
                    ),
                    SizedBox(height: 16),

                    // Location
                    TextField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Location',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.search),
                          onPressed: _searchLocation,
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Post'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageChip(String source, bool isUrl) {
    return Chip(
      label: SizedBox(
        width: 60,
        child: Text(
          isUrl ? 'URL Image' : 'Gallery Image',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12),
        ),
      ),
      avatar: isUrl ? Icon(Icons.link, size: 16) : Icon(Icons.photo, size: 16),
      deleteIcon: Icon(Icons.close, size: 16),
      onDeleted: () => _removeImage(source, isUrl),
    );
  }

  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty && !_imageUrls.contains(url)) {
      setState(() {
        _imageUrls.add(url);
        _imageUrlController.clear();
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        setState(() {
          _selectedImages.add(File(image.path));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
    }
  }

  void _removeImage(String source, bool isUrl) {
    setState(() {
      if (isUrl) {
        _imageUrls.remove(source);
      } else {
        _selectedImages.removeWhere((file) => file.path == source);
      }
    });
  }

  void _searchLocation() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Location search functionality would go here')),
    );
  }

  Future<void> _savePost() async {
    if (_captionController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please add a caption')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Upload images to Cloudinary
      final List<String> uploadedImageUrls = await _uploadImagesToCloudinary();

      // Combine URL images and uploaded images
      final allImageUrls = [..._imageUrls, ...uploadedImageUrls];

      // Create post data
      final postData = {
        'userId': widget.userId,
        'username': widget.userData['username'] ?? 'User',
        'profileImage':
            widget.userData['profileImage'] ?? 'assets/profile/1.jpg',
        'caption': _captionController.text,
        'imageUrls': allImageUrls,
        'feeling': _selectedFeeling,
        'activity': _selectedActivity,
        'location': _locationController.text,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'comments': 0,
        'shares': 0,
      };

      // Save to Firebase
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('posts')
          .add(postData);

      // Also save to main posts collection for global feed
      await FirebaseFirestore.instance.collection('posts').add({
        ...postData,
        'userRef': FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId),
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Post created successfully!')));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create post: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<List<String>> _uploadImagesToCloudinary() async {
    List<String> uploadedUrls = [];

    for (final file in _selectedImages) {
      try {
        // Create a multipart request
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('https://api.cloudinary.com/v1_1/do6izlxtd/image/upload'),
        );

        // Add file to request
        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            file.path,
            filename: path.basename(file.path),
          ),
        );

        // Add upload preset parameter (no API key needed for unsigned uploads)
        request.fields['upload_preset'] = _uploadPreset;

        // Send the request
        var response = await request.send();

        if (response.statusCode == 200) {
          // Parse the response
          var responseData = await response.stream.toBytes();
          var responseString = String.fromCharCodes(responseData);
          var jsonResponse = json.decode(responseString);

          uploadedUrls.add(jsonResponse['secure_url']);
        } else {
          print('Upload failed with status: ${response.statusCode}');
          // You might want to show an error message to the user
        }
      } catch (e) {
        print('Error uploading to Cloudinary: $e');
        // You might want to show an error message to the user
      }
    }

    return uploadedUrls;
  }

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }
}
