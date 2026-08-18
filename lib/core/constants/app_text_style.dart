import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyle {
  static TextStyle commonstyle({
    double size = 12,
    Color color = Colors.black,
    FontWeight weight = FontWeight.w500,
    double? height,
    TextDecoration decoration = TextDecoration.none,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: 0.25,
      height: height,
      decoration: decoration,
    );
  }

  static TextStyle titleStyle({
    double size = 22,
    Color color = Colors.black,
    FontWeight weight = FontWeight.w700,
    TextDecoration decoration = TextDecoration.none,
  }) {
    return GoogleFonts.redHatDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: 0.25,
      decoration: decoration,
    );
  }
}
