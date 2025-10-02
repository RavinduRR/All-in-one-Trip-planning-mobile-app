// Components/theme_toggle.dart
import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ThemeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return IconButton(
      icon: Icon(
        themeProvider.useTransparentMode
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        color: Colors.white,
        size: 28,
      ),
      onPressed: () {
        themeProvider.toggleTransparency();
      },
      tooltip: themeProvider.useTransparentMode
          ? 'Switch to Solid Background'
          : 'Switch to Transparent Background',
    );
  }
}
