// theme_provider.dart
import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  bool _useTransparentMode = true;

  bool get useTransparentMode => _useTransparentMode;

  void toggleTransparency() {
    _useTransparentMode = !_useTransparentMode;
    notifyListeners();
  }

  // Helper method to get the current background color
  Color getBackgroundColor() {
    return _useTransparentMode
        ? const Color.fromARGB(160, 255, 255, 255) // transparent
        : const Color.fromARGB(255, 255, 255, 255); // solidWhite
  }
}
