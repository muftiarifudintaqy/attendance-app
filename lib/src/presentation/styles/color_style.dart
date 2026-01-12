import 'package:flutter/material.dart';

class ColorStyle {

  ColorStyle._();

  static const transparent = Colors.transparent;
  static const white = Colors.white;
  static const black = Colors.black;
  static const tealGreen = Color(0xFF00796B);
  static const tealGreenDark = Color(0xFF004D40);
  static const tealLight = Color(0xFF80CBC4);
  static const darkGrey = Color(0xFF969696);
  static const lightGrey = Color(0xFFF1F1F9);
  static const pinkyRed = Color(0xFFF46A7B);
  static const limeGreen = Color(0xFF3DD42F);
  static const screaminGreen = Color(0xFF75F169);
  static const lemonLime = Color(0xFFE8FF1C);
  static const gold = Color(0xFFFFD500);
  static const offRed = Color(0xFFEF0E0E);

  static const MaterialColor tealGreenSwatches = MaterialColor(
    _tealGreenPrimaryValue,
    <int, Color>{
      50: Color(0xFFE0F2F1),
      100: Color(0xFFB2DFDB),
      200: Color(0xFF80CBC4),
      300: Color(0xFF4DB6AC),
      400: Color(0xFF26A69A),
      500: Color(_tealGreenPrimaryValue),
      600: Color(0xFF00897B),
      700: Color(0xFF00796B),
      800: Color(0xFF00695C),
      900: Color(0xFF004D40),
    },
  );
  static const int _tealGreenPrimaryValue = 0xFF00796B;
}