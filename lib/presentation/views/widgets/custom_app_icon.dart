// lib/presentation/views/widgets/custom_app_icon.dart

import 'package:flutter/material.dart';
import 'package:my_first_app/core/constants/constants.dart';

class CustomAppIcon extends StatelessWidget {
  final double size;
  final bool showText;
  
  const CustomAppIcon({
    super.key,
    this.size = 48.0,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kPrimaryColor,
            kPrimaryColor.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background recipe elements
          Positioned(
            top: size * 0.1,
            left: size * 0.15,
            child: _buildDroplet(size * 0.15, kCrownColor),
          ),
          Positioned(
            top: size * 0.2,
            right: size * 0.1,
            child: _buildDroplet(size * 0.12, kBlushColor),
          ),
          Positioned(
            bottom: size * 0.15,
            left: size * 0.2,
            child: _buildDroplet(size * 0.1, kGoldRushColor),
          ),
          
          // Main recipe calculator
          Center(
            child: Container(
              width: size * 0.4,
              height: size * 0.5,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(size * 0.05),
                border: Border.all(
                  color: kPrimaryColor,
                  width: size * 0.02,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Recipe level indicators
                  Container(
                    width: size * 0.25,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: kCrownColor,
                      borderRadius: BorderRadius.circular(size * 0.02),
                    ),
                  ),
                  SizedBox(height: size * 0.02),
                  Container(
                    width: size * 0.25,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: kBlushColor,
                      borderRadius: BorderRadius.circular(size * 0.02),
                    ),
                  ),
                  SizedBox(height: size * 0.02),
                  Container(
                    width: size * 0.25,
                    height: size * 0.08,
                    decoration: BoxDecoration(
                      color: kGoldRushColor,
                      borderRadius: BorderRadius.circular(size * 0.02),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // App text (optional)
          if (showText)
            Positioned(
              bottom: -size * 0.3,
              left: 0,
              right: 0,
              child: Text(
                'RecipeCalc',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kPrimaryColor,
                  fontSize: size * 0.15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDroplet(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.7),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.water_drop,
        size: size * 0.6,
        color: Colors.white,
      ),
    );
  }
}

// Alternative simpler icon
class SimpleAppIcon extends StatelessWidget {
  final double size;
  
  const SimpleAppIcon({
    super.key,
    this.size = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kPrimaryColor,
            kPrimaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.15),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.local_drink,
        size: size * 0.6,
        color: Colors.white,
      ),
    );
  }
}

