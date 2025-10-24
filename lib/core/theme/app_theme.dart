// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first_app/core/constants/constants.dart';

class AppTheme {
  AppTheme._();

  // --- LIGHT THEME ---
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: kPrimaryColor,
    scaffoldBackgroundColor: kLightScaffoldBackgroundColor,
    textTheme: GoogleFonts.interTextTheme(
      ThemeData.light().textTheme,
    ).apply(bodyColor: kLightTextColor, displayColor: kLightTextColor),
    appBarTheme: const AppBarTheme(
      backgroundColor: kLightScaffoldBackgroundColor,
      elevation: 0,
      iconTheme: IconThemeData(color: kLightTextColor),
      titleTextStyle: TextStyle(
        color: kLightTextColor,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      // Changed to CardThemeData for consistency
      color: kLightBackgroundColor,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.black,
        backgroundColor: kPrimaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultRadius),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: kDefaultPadding,
          horizontal: kDefaultPadding * 2,
        ),
      ),
    ),

    // --- THIS IS THE NEW SECTION FOR LIGHT MODE ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kLightBackgroundColor, // Use the card background color
      hintStyle: TextStyle(color: kLightSecondaryTextColor),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: kDefaultPadding,
        vertical: kDefaultPadding,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        borderSide: BorderSide.none, // No border, as in your design
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        // Highlight with primary color on focus
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
    ),

    // --- END OF NEW SECTION ---
    colorScheme: ColorScheme.light().copyWith(
      primary: kPrimaryColor,
      onPrimary: Colors.black, // Added this line
      surface: kLightBackgroundColor, // For Cards
      onSurface: kLightTextColor,
      error: kRedError,
      onError: Colors.white,
    ),
  );

  // --- DARK THEME ---
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: kPrimaryColor,
    scaffoldBackgroundColor: kDarkScaffoldBackgroundColor,
    textTheme: GoogleFonts.interTextTheme(
      ThemeData.dark().textTheme,
    ).apply(bodyColor: kDarkTextColor, displayColor: kDarkTextColor),
    appBarTheme: const AppBarTheme(
      backgroundColor: kDarkScaffoldBackgroundColor,
      elevation: 0,
      iconTheme: IconThemeData(color: kDarkTextColor),
      titleTextStyle: TextStyle(
        color: kDarkTextColor,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      // Changed to CardThemeData for consistency
      color: kDarkBackgroundColor,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.black,
        backgroundColor: kPrimaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kDefaultRadius),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: kDefaultPadding,
          horizontal: kDefaultPadding * 2,
        ),
      ),
    ),

    // --- THIS IS THE NEW SECTION FOR DARK MODE ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kDarkBackgroundColor, // Use the card background color
      hintStyle: TextStyle(color: kDarkSecondaryTextColor),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: kDefaultPadding,
        vertical: kDefaultPadding,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        borderSide: BorderSide.none, // No border, as in your design
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultRadius),
        // Highlight with primary color on focus
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
    ),

    // --- END OF NEW SECTION ---
    colorScheme: ColorScheme.dark().copyWith(
      primary: kPrimaryColor,
      onPrimary: Colors.black, // Added this line
      surface: kDarkBackgroundColor,
      onSurface: kDarkTextColor,
      error: kRedError,
      onError: Colors.white,
    ),
  );
}
