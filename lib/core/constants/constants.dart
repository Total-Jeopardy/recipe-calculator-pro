// lib/utils/constants.dart
import 'package:flutter/material.dart';

// === APP COLORS ===
const kPrimaryColor = Color(0xFFF4C025); // Main accent yellow from your mockups
const kGreenSuccess = Color(0xFF4CAF50); // "Save Batch" & "Standard" tag
const kRedError = Color(0xFFE53935); // "Blush" flavor & deviation text

// === LIGHT MODE COLORS ===
const kLightBackgroundColor = Color(0xFFFFFFFF); // Card/Modal backgrounds
const kLightScaffoldBackgroundColor = Color(
  0xFFF7F7F7,
); // App's main background
const kLightTextColor = Color(0xFF333333); // Primary text
const kLightSecondaryTextColor = Color(0xFF757575); // Subtitles, hints
const kLightButtonRecalculate = Color(0xFFE3F2FD); // "Recalculate" button bg - better visibility

// === DARK MODE COLORS ===
const kDarkBackgroundColor = Color(0xFF2C2C2E); // Card/Modal backgrounds
const kDarkScaffoldBackgroundColor = Color(0xFF1C1C1E); // App's main background
const kDarkTextColor = Color(0xFFE0E0E0); // Primary text
const kDarkSecondaryTextColor = Color(0xFFBDBDBD); // Subtitles, hints
const kDarkButtonRecalculate = Color(0xFF1E3A8A); // "Recalculate" button bg - better visibility

// === FLAVOR COLORS ===
const kCrownColor = Color(0xFFF4C025); // Yellow
const kBlushColor = Color(0xFFE53935); // Red
const kGoldRushColor = Color(0xFFE65100); // Orange

// === LAYOUT VALUES ===
const kDefaultRadius = 12.0;
const kDefaultPadding = 16.0;

const IconData kCrownIcon =
    Icons.military_tech; // A good Material Icon for a crown/award
const IconData kBlushIcon = Icons.local_florist; // A leaf/flower icon
const IconData kGoldRushIcon = Icons.wine_bar;
const Color kCrownGradientStart = Color(0xFFF9A825); // Yellowish
const Color kCrownGradientEnd = Color(0xFFFDD835); // Lighter yellowish

// BLUSH
const Color kBlushGradientStart = Color(0xFFE53935); // Reddish
const Color kBlushGradientEnd = Color(0xFFEF5350); // Lighter reddish

// GOLD RUSH
const Color kGoldRushGradientStart = Color(0xFFFB8C00); // Orangish
const Color kGoldRushGradientEnd = Color(0xFFFFB300);
