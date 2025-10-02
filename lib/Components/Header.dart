import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

class Header extends StatefulWidget implements PreferredSizeWidget {
  final double height;

  const Header({super.key, this.height = 60.0});

  @override
  State<Header> createState() => _HeaderState();

  @override
  Size get preferredSize => Size.fromHeight(height);
}

class _HeaderState extends State<Header> {
  String? _profileImageUrl;
  String? _username;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          setState(() {
            _profileImageUrl =
                userData['profileImage'] ?? 'assets/profile/1.jpg';
            _username = userData['username'] ?? 'User';
          });
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  ImageProvider _getImageProvider(String imagePath) {
    try {
      if (imagePath.startsWith('http')) {
        return CachedNetworkImageProvider(imagePath);
      } else if (imagePath.startsWith('assets/')) {
        return AssetImage(imagePath);
      } else {
        return AssetImage('assets/profile/1.jpg');
      }
    } catch (e) {
      print('Error creating image provider: $e');
      return AssetImage('assets/profile/1.jpg');
    }
  }

  Future<bool> _isValidImage(String imagePath) async {
    try {
      if (imagePath.startsWith('http')) {
        return true;
      } else if (imagePath.startsWith('assets/')) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 214, 214, 214),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20.0),
          bottomRight: Radius.circular(20.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              const SizedBox(height: 40),
              Image.asset('assets/logo-icon.png', height: 40),
              const SizedBox(width: 4),
              Text(
                'GoPlanner',
                style: TextStyle(fontSize: 18, fontFamily: 'ZenDots'),
              ),
            ],
          ),

          Row(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: FutureBuilder<bool>(
                  future: _isValidImage(_profileImageUrl ?? ''),
                  builder: (context, snapshot) {
                    final isValid = snapshot.data ?? false;
                    return CircleAvatar(
                      radius: 26,
                      backgroundImage: isValid
                          ? _getImageProvider(_profileImageUrl ?? '')
                          : null,
                      child: !isValid ? Icon(Icons.person, size: 24) : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
