import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageGalleryScreen extends StatelessWidget {
  final String attractionName;
  final List<String> imageUrls;

  const ImageGalleryScreen({
    super.key,
    required this.attractionName,
    required this.imageUrls,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Images of $attractionName'),
        backgroundColor: const Color.fromARGB(255, 160, 236, 183),
      ),
      body: imageUrls.isEmpty
          ? Center(
              child: Text(
                'No images available',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            )
          : GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemCount: imageUrls.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: imageUrls[index],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[200],
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[200],
                      child: Icon(Icons.error, color: Colors.red),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
