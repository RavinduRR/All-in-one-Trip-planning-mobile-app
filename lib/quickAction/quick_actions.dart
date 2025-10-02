// components/quick_actions.dart
import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:provider/provider.dart';

class QuickActions extends StatelessWidget {
  final Function(String) onActionSelected;

  const QuickActions({super.key, required this.onActionSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 255, 255, 255),
            ),
          ),
          const SizedBox(height: 12),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Column(
                children: [
                  // First row with 2 items
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionButtonWithImage(
                        themeProvider, // Pass themeProvider instead of context
                        'Hotels',
                        'assets/QuickAction/hotel.gif',
                        () {
                          onActionSelected('Hotels');
                        },
                      ),
                      _buildActionButtonWithImage(
                        themeProvider, // Pass themeProvider instead of context
                        'Activities',
                        'assets/QuickAction/sailboat.gif',
                        () {
                          onActionSelected('Activities');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Second row with 2 items
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionButtonWithImage(
                        themeProvider, // Pass themeProvider instead of context
                        'Transport',
                        'assets/QuickAction/taxi.gif',
                        () {
                          onActionSelected('Transport');
                        },
                      ),
                      _buildActionButtonWithImage(
                        themeProvider, // Pass themeProvider instead of context
                        'Restaurants',
                        'assets/QuickAction/wine.gif',
                        () {
                          onActionSelected('Restaurants');
                        },
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtonWithImage(
    ThemeProvider themeProvider, // Accept themeProvider directly
    String label,
    String imagePath,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: themeProvider.useTransparentMode
              ? AppColors.transparent
              : AppColors.solidWhite,
          borderRadius: BorderRadius.circular(12),
          elevation: 2,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Image instead of Icon
                  Image.asset(
                    imagePath,
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback to icon if image fails to load
                      return _getFallbackIcon(label);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color.fromARGB(255, 0, 0, 0),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _getFallbackIcon(String label) {
    // Fallback icons in case images don't load
    switch (label.toLowerCase()) {
      case 'hotels':
        return Icon(Icons.hotel, size: 60, color: AppColors.primaryColor);
      case 'activities':
        return Icon(Icons.attractions, size: 60, color: AppColors.primaryColor);
      case 'transport':
        return Icon(
          Icons.directions_car,
          size: 60,
          color: AppColors.primaryColor,
        );
      case 'restaurants':
        return Icon(Icons.restaurant, size: 60, color: AppColors.primaryColor);
      default:
        return Icon(Icons.category, size: 60, color: AppColors.primaryColor);
    }
  }
}
