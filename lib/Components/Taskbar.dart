import 'package:allinone/Colors/Colors.dart';
import 'package:flutter/material.dart';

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
          _buildTabItem(context, 2, Icons.people, 'Community'),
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
        ? (selectedColor ?? const Color.fromARGB(251, 1, 76, 252))
        : (unselectedColor ?? Colors.grey[800]);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          onTabSelected(index); // Update the selected index
          NavigationHelper.navigateTo(context, index); // Navigate to the page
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
        // Navigate to home - if already on home, pop to first route
        Navigator.popUntil(context, (route) => route.isFirst);
        break;
      case 1:
        Navigator.pushNamed(context, '/events');
        break;
      case 2:
        Navigator.pushNamed(context, '/community');
        break;
      case 3:
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }
}
