import 'package:flutter/material.dart';

class AppColors {
  // Premium Royal Palette (Deep Emerald & Gold)
  static const Color primary = Color(0xFF0D4D4D); // Deep Royal Emerald
  static const Color primaryLight = Color(0xFFF1F6F6);
  static const Color secondary = Color(0xFFC5A059); // Premium Gold
  static const Color secondaryLight = Color(0xFFF9F5EF);
  
  // Backgrounds (Ivory & Clean)
  static const Color background = Color(0xFFFCFDFD); 
  static const Color surface = Colors.white;
  
  // Typography (Rich & High Contrast)
  static const Color textPrimary = Color(0xFF141E1E);
  static const Color textSecondary = Color(0xFF5A6B6B);
  
  // Accents
  static const Color error = Color(0xFFB91C1C);
  static const Color success = Color(0xFF047857);

  // Gradients
  static const List<Color> royalGradient = [
    Color(0xFF0D4D4D),
    Color(0xFF166363),
  ];
  
  static const List<Color> goldGradient = [
    Color(0xFFC5A059),
    Color(0xFFD4AF37),
  ];
}
