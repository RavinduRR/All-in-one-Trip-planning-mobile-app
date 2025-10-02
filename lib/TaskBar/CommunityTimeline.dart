import 'dart:convert';
import 'dart:io';
import 'dart:ui'; // Add this import for ImageFilter.blur

import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:provider/provider.dart';

// Header Widget (unchanged)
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
              const SizedBox(width: 8),
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: FutureBuilder<bool>(
                  future: _isValidImage(
                    _profileImageUrl ?? 'assets/profile/1.jpg',
                  ),
                  builder: (context, snapshot) {
                    final isValid = snapshot.data ?? false;
                    return CircleAvatar(
                      radius: 24,
                      backgroundImage: isValid
                          ? _getImageProvider(
                              _profileImageUrl ?? 'assets/profile/1.jpg',
                            )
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

// Taskbar Widget - FIXED HIGHLIGHTING
class Taskbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;

  const Taskbar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0), // Curved top-left corner
          topRight: Radius.circular(20.0), // Curved top-right corner
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTabItem(context, 0, Icons.home, 'Home'),
          _buildTabItem(
            context,
            2,
            Icons.people,
            'Community',
          ), // Community is index 2
          _buildTabItem(context, 3, Icons.person, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
  ) {
    final isSelected = currentIndex == index;
    final color = isSelected
        ? (selectedColor ?? const Color.fromARGB(255, 1, 76, 252))
        : (unselectedColor ?? Colors.grey[800]);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          onTabSelected(index);
          NavigationHelper.navigateTo(context, index);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Navigation helper class
class NavigationHelper {
  static void navigateTo(BuildContext context, int index) {
    switch (index) {
      case 0:
        // Navigate to home
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        break;
      case 1:
        // Navigate to events
        Navigator.pushNamed(context, '/events');
        break;
      case 2:
        // Navigate to community (this timeline page)
        // If already on community, do nothing
        if (ModalRoute.of(context)?.settings.name != '/community') {
          Navigator.pushNamed(context, '/community');
        }
        break;
      case 3:
        // Navigate to profile
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }
}

// Main TimelinePage with Header and Taskbar
class TimelinePage extends StatefulWidget {
  const TimelinePage({super.key});

  @override
  _TimelinePageState createState() => _TimelinePageState();
}

class _TimelinePageState extends State<TimelinePage>
    with SingleTickerProviderStateMixin {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  late TabController _tabController;
  final GlobalKey<RefreshIndicatorState> _timelineRefreshKey =
      GlobalKey<RefreshIndicatorState>();
  final GlobalKey<RefreshIndicatorState> _myPostsRefreshKey =
      GlobalKey<RefreshIndicatorState>();

  // Community tab is index 2 in the Taskbar
  final int _communityTabIndex = 2;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: Header(height: 120),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/Homebg.png"), // Background image
            fit: BoxFit.cover,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), // Blur effect
          child: Container(
            color: Colors.black.withOpacity(
              0.2,
            ), // Dark overlay for better readability
            child: Column(
              children: [
                // App Bar-like section for tabs
                Container(
                  color: themeProvider.useTransparentMode
                      ? AppColors.transparent
                      : AppColors.solidWhite, // Slightly transparent
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tabController,
                        tabs: [
                          Tab(text: 'Timeline'),
                          Tab(text: 'My Posts'),
                        ],
                        indicatorColor: Colors.blue,
                        labelColor: Colors.blue,
                        unselectedLabelColor: Colors.grey,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Timeline Tab - Others' posts
                      _buildTimelineTab(),

                      // My Posts Tab - Current user's posts
                      _buildMyPostsTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Taskbar(
        currentIndex:
            _communityTabIndex, // This will highlight the Community tab
        onTabSelected: (index) {
          // Handle tab selection - navigate to other pages
          if (index != _communityTabIndex) {
            NavigationHelper.navigateTo(context, index);
          }
        },
      ),
    );
  }

  Widget _buildTimelineTab() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return RefreshIndicator(
      key: _timelineRefreshKey,
      onRefresh: _refreshTimeline,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // Filter to show only OTHER users' posts
          final filteredDocs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['userId'] != currentUserId;
          }).toList();

          if (filteredDocs.isEmpty) {
            return SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 100),
                    Icon(Icons.feed, size: 64, color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'No posts from other users yet',
                      style: TextStyle(
                        fontSize: 18,
                        color: themeProvider.useTransparentMode
                            ? AppColors.transparent
                            : AppColors.solidWhite,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Be the first to create a post or ask friends to join!',
                      style: TextStyle(color: Colors.white.withOpacity(0.8)),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 100),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.only(left: 30, right: 26, top: 8, bottom: 8),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              final post = filteredDocs[index];
              final data = post.data() as Map<String, dynamic>;

              return PostCard(
                postId: post.id,
                data: data,
                onLike: () => _likePost(post.id),
                onComment: () => _navigateToComments(post.id),
                onShare: () => _sharePost(post.id),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMyPostsTab() {
    return RefreshIndicator(
      key: _myPostsRefreshKey,
      onRefresh: _refreshMyPosts,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // Filter to show only CURRENT user's posts
          final myPosts = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['userId'] == currentUserId;
          }).toList();

          if (myPosts.isEmpty) {
            return SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 100),
                    Icon(Icons.create, size: 64, color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'You haven\'t created any posts yet',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Create your first post to share with others!',
                      style: TextStyle(color: Colors.white.withOpacity(0.8)),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to create post screen
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.9),
                      ),
                      child: Text(
                        'Create Post',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                    SizedBox(height: 100),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.only(left: 30, right: 26, top: 8, bottom: 8),
            itemCount: myPosts.length,
            itemBuilder: (context, index) {
              final post = myPosts[index];
              final data = post.data() as Map<String, dynamic>;

              return PostCard(
                postId: post.id,
                data: data,
                onLike: () => _likePost(post.id),
                onComment: () => _navigateToComments(post.id),
                onShare: () => _sharePost(post.id),
                isMyPost: true,
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _refreshTimeline() async {
    setState(() {});
    await Future.delayed(Duration(milliseconds: 500));
  }

  Future<void> _refreshMyPosts() async {
    setState(() {});
    await Future.delayed(Duration(milliseconds: 500));
  }

  void _likePost(String postId) async {
    try {
      final likeDoc = await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('likes')
          .doc(currentUserId)
          .get();

      if (likeDoc.exists) {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(postId)
            .collection('likes')
            .doc(currentUserId)
            .delete();

        await FirebaseFirestore.instance.collection('posts').doc(postId).update(
          {'likes': FieldValue.increment(-1)},
        );
      } else {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(postId)
            .collection('likes')
            .doc(currentUserId)
            .set({
              'userId': currentUserId,
              'timestamp': FieldValue.serverTimestamp(),
            });

        await FirebaseFirestore.instance.collection('posts').doc(postId).update(
          {'likes': FieldValue.increment(1)},
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to like post: $e')));
    }
  }

  void _navigateToComments(String postId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CommentsPage(postId: postId)),
    );
  }

  void _sharePost(String postId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Share functionality would go here')),
    );
  }
}

// ... rest of your PostCard, CommentsPage, CommentItem, CommentInput classes remain the same

// PostCard class (unchanged from your previous code)
class PostCard extends StatefulWidget {
  final String postId;
  final Map<String, dynamic> data;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final bool isMyPost;

  const PostCard({
    super.key,
    required this.postId,
    required this.data,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    this.isMyPost = false,
  });

  @override
  _PostCardState createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _isLiked = false;
  int _likeCount = 0;
  int _commentCount = 0;

  @override
  void initState() {
    super.initState();
    _likeCount = widget.data['likes'] ?? 0;
    _commentCount = widget.data['comments'] ?? 0;
    _checkIfLiked();
  }

  Future<void> _checkIfLiked() async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final likeDoc = await FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('likes')
        .doc(currentUserId)
        .get();

    if (mounted) {
      setState(() {
        _isLiked = likeDoc.exists;
      });
    }
  }

  Future<bool> _isValidImage(String imagePath) async {
    try {
      if (imagePath.startsWith('data:image/')) {
        return true;
      } else if (imagePath.startsWith('http')) {
        return true;
      } else if (imagePath.startsWith('assets/')) {
        return true;
      } else {
        final file = File(imagePath);
        return await file.exists();
      }
    } catch (e) {
      print('Error checking image validity: $e');
      return false;
    }
  }

  ImageProvider _getImageProvider(String imagePath) {
    try {
      if (imagePath.startsWith('data:image/')) {
        final base64String = imagePath.split(',').last;
        final bytes = base64.decode(base64String);
        return MemoryImage(bytes);
      } else if (imagePath.startsWith('http')) {
        return CachedNetworkImageProvider(imagePath);
      } else if (imagePath.startsWith('assets/')) {
        return AssetImage(imagePath);
      } else {
        final file = File(imagePath);
        if (file.existsSync()) {
          return FileImage(file);
        } else {
          if (imagePath.contains('.') &&
              (imagePath.endsWith('.jpg') ||
                  imagePath.endsWith('.jpeg') ||
                  imagePath.endsWith('.png') ||
                  imagePath.endsWith('.gif'))) {
            return CachedNetworkImageProvider(imagePath);
          } else {
            return AssetImage('assets/profile/1.jpg');
          }
        }
      }
    } catch (e) {
      print('Error creating image provider for $imagePath: $e');
      return AssetImage('assets/profile/1.jpg');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final username = widget.data['username'] ?? 'User';
    final profileImage = widget.data['profileImage'] ?? 'assets/profile/1.jpg';
    final caption = widget.data['caption'] ?? '';
    final imageUrls = List<String>.from(widget.data['imageUrls'] ?? []);
    final feeling = widget.data['feeling'];
    final activity = widget.data['activity'];
    final location = widget.data['location'];
    final timestamp = widget.data['createdAt'] != null
        ? (widget.data['createdAt'] as Timestamp).toDate()
        : DateTime.now();

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      color: themeProvider.useTransparentMode
          ? AppColors.transparent
          : AppColors.solidWhite,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info with ownership badge
            Row(
              children: [
                FutureBuilder<bool>(
                  future: _isValidImage(profileImage),
                  builder: (context, snapshot) {
                    final isValid = snapshot.data ?? false;
                    return Stack(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: isValid
                              ? _getImageProvider(profileImage)
                              : null,
                          child: !isValid ? Icon(Icons.person, size: 20) : null,
                        ),
                        if (widget.isMyPost)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            username,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (widget.isMyPost)
                            Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text(
                                '(You)',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (feeling != null || activity != null) ...[
                        SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (feeling != null)
                              Text(
                                feeling,
                                style: TextStyle(
                                  color: Colors.grey[800],
                                  fontSize: 12,
                                ),
                              ),
                            if (activity != null)
                              Text(
                                activity,
                                style: TextStyle(
                                  color: Colors.grey[800],
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.more_horiz),
                  onPressed: () {
                    if (widget.isMyPost) {
                      _showMyPostOptions(context);
                    } else {
                      _showOtherPostOptions(context);
                    }
                  },
                ),
              ],
            ),
            SizedBox(height: 12),

            // Caption
            if (caption.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(caption),
              ),

            // Images
            if (imageUrls.isNotEmpty)
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: imageUrls.length,
                  itemBuilder: (context, index) {
                    return FutureBuilder<bool>(
                      future: _isValidImage(imageUrls[index]),
                      builder: (context, snapshot) {
                        final isValid = snapshot.data ?? false;
                        return Container(
                          width: 200,
                          margin: EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey[800],
                          ),
                          child: isValid
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image(
                                    image: _getImageProvider(imageUrls[index]),
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                          if (loadingProgress == null) {
                                            return child;
                                          }
                                          return Center(
                                            child: CircularProgressIndicator(
                                              value:
                                                  loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                            .cumulativeBytesLoaded /
                                                        loadingProgress
                                                            .expectedTotalBytes!
                                                  : null,
                                            ),
                                          );
                                        },
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildImageErrorPlaceholder();
                                    },
                                  ),
                                )
                              : _buildImageErrorPlaceholder(),
                        );
                      },
                    );
                  },
                ),
              ),

            // Location and timestamp
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (location != null)
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey[800],
                        ),
                        SizedBox(width: 4),
                        Text(
                          location,
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  Text(
                    DateFormat('MMM d, y • h:mm a').format(timestamp),
                    style: TextStyle(color: Colors.grey[800], fontSize: 12),
                  ),
                ],
              ),
            ),

            // Like, comment, share buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                  label: '$_likeCount',
                  color: _isLiked ? Colors.red : null,
                  onTap: widget.onLike,
                ),
                _buildActionButton(
                  icon: Icons.comment,
                  label: '$_commentCount',
                  onTap: widget.onComment,
                ),
                _buildActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  onTap: widget.onShare,
                ),
                // if (widget.isMyPost)
                //   _buildActionButton(
                //     icon: Icons.delete,
                //     label: 'Delete',
                //     onTap: () => _deletePost(widget.postId),
                //   ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showMyPostOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.edit),
              title: Text('Edit Post'),
              onTap: () {
                Navigator.pop(context);
                // Implement edit functionality
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Delete Post', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deletePost(widget.postId);
              },
            ),
          ],
        );
      },
    );
  }

  void _showOtherPostOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.report),
              title: Text('Report Post'),
              onTap: () {
                Navigator.pop(context);
                // Implement report functionality
              },
            ),
          ],
        );
      },
    );
  }

  void _deletePost(String postId) async {
    try {
      await FirebaseFirestore.instance.collection('posts').doc(postId).delete();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Post deleted successfully')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete post: $e')));
    }
  }

  Widget _buildImageErrorPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.grey[600], size: 32),
          SizedBox(height: 4),
          Text(
            'Image not available',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    Color? color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: color ?? Colors.grey[700]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Icon(icon, size: 20), SizedBox(width: 4), Text(label)],
        ),
      ),
    );
  }
}

class CommentsPage extends StatelessWidget {
  final String postId;

  const CommentsPage({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Comments')),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/bg.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            color: Colors.black.withOpacity(0.2),
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .doc(postId)
                        .collection('comments')
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      return ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          final comment = snapshot.data!.docs[index];
                          final data = comment.data() as Map<String, dynamic>;

                          return CommentItem(data: data);
                        },
                      );
                    },
                  ),
                ),
                CommentInput(postId: postId),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CommentItem extends StatelessWidget {
  final Map<String, dynamic> data;

  const CommentItem({super.key, required this.data});

  // Helper method to determine image provider with proper error handling
  ImageProvider _getImageProvider(String imagePath) {
    try {
      if (imagePath.startsWith('http')) {
        return CachedNetworkImageProvider(imagePath);
      } else if (imagePath.startsWith('assets/')) {
        return AssetImage(imagePath);
      } else {
        final file = File(imagePath);
        if (file.existsSync()) {
          return FileImage(file);
        } else {
          return AssetImage('assets/profile/1.jpg');
        }
      }
    } catch (e) {
      print('Error creating image provider: $e');
      return AssetImage('assets/profile/1.jpg');
    }
  }

  // Check if image is valid
  Future<bool> _isValidImage(String imagePath) async {
    try {
      if (imagePath.startsWith('http')) {
        return true; // Assume network images are valid
      } else if (imagePath.startsWith('assets/')) {
        return true; // Assume assets are valid
      } else {
        final file = File(imagePath);
        return await file.exists();
      }
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = data['username'] ?? 'User';
    final profileImage = data['profileImage'] ?? 'assets/profile/1.jpg';
    final text = data['text'] ?? '';
    final timestamp = data['timestamp'] != null
        ? (data['timestamp'] as Timestamp).toDate()
        : DateTime.now();

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<bool>(
            future: _isValidImage(profileImage),
            builder: (context, snapshot) {
              final isValid = snapshot.data ?? false;
              return CircleAvatar(
                radius: 16,
                backgroundImage: isValid
                    ? _getImageProvider(profileImage)
                    : null,
                child: !isValid ? Icon(Icons.person, size: 16) : null,
              );
            },
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(text),
                SizedBox(height: 4),
                Text(
                  DateFormat('MMM d, y • h:mm a').format(timestamp),
                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CommentInput extends StatefulWidget {
  final String postId;

  const CommentInput({super.key, required this.postId});

  @override
  _CommentInputState createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  final TextEditingController _controller = TextEditingController();
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        border: Border(top: BorderSide(color: Colors.grey[700]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Write a comment...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 8),
          _isLoading
              ? CircularProgressIndicator()
              : IconButton(icon: Icon(Icons.send), onPressed: _sendComment),
        ],
      ),
    );
  }

  Future<void> _sendComment() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Get current user data
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .get();

      final userData = userDoc.data() as Map<String, dynamic>;

      // Add comment
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .collection('comments')
          .add({
            'userId': currentUserId,
            'username': userData['username'] ?? 'User',
            'profileImage': userData['profileImage'] ?? 'assets/profile/1.jpg',
            'text': _controller.text.trim(),
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Update comment count
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .update({'comments': FieldValue.increment(1)});

      _controller.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to post comment: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
