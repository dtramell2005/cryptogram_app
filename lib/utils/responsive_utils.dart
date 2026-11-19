import 'package:flutter/material.dart';

class ResponsiveUtils {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late double safeAreaHorizontal;
  static late double safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;

    safeAreaHorizontal = _mediaQueryData.padding.left + _mediaQueryData.padding.right;
    safeAreaVertical = _mediaQueryData.padding.top + _mediaQueryData.padding.bottom;
    safeBlockHorizontal = (screenWidth - safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - safeAreaVertical) / 100;
  }

  // Scale down sizes moderately to fix overflow while keeping good readability
  static const double scaleFactor = 0.85; // Increased from 0.65 to 0.85 for better readability

  // Font sizes - scaled down by 25%
  static double get fontSize12 => 12 * scaleFactor;
  static double get fontSize14 => 14 * scaleFactor;
  static double get fontSize16 => 16 * scaleFactor;
  static double get fontSize18 => 18 * scaleFactor;
  static double get fontSize20 => 20 * scaleFactor;
  static double get fontSize24 => 24 * scaleFactor;
  static double get fontSize28 => 28 * scaleFactor;
  static double get fontSize32 => 32 * scaleFactor;

  // Padding and margins - scaled down by 25%
  static double get padding4 => 4 * scaleFactor;
  static double get padding8 => 8 * scaleFactor;
  static double get padding12 => 12 * scaleFactor;
  static double get padding16 => 16 * scaleFactor;
  static double get padding20 => 20 * scaleFactor;
  static double get padding24 => 24 * scaleFactor;

  // Spacing - scaled down by 25%
  static double get spacing2 => 2 * scaleFactor;
  static double get spacing4 => 4 * scaleFactor;
  static double get spacing8 => 8 * scaleFactor;
  static double get spacing12 => 12 * scaleFactor;
  static double get spacing16 => 16 * scaleFactor;
  static double get spacing20 => 20 * scaleFactor;
  static double get spacing24 => 24 * scaleFactor;
  static double get spacing32 => 32 * scaleFactor;
  static double get spacing40 => 40 * scaleFactor;

  // Icon sizes - scaled down by 25%
  static double get iconSize16 => 16 * scaleFactor;
  static double get iconSize20 => 20 * scaleFactor;
  static double get iconSize24 => 24 * scaleFactor;
  static double get iconSize28 => 28 * scaleFactor;
  static double get iconSize32 => 32 * scaleFactor;

  // Container sizes - scaled down by 25%
  static double get containerHeight56 => 56 * scaleFactor;
  static double get containerHeight100 => 100 * scaleFactor;
  static double get containerWidth56 => 56 * scaleFactor;

  // Border radius - scaled down by 25%
  static double get borderRadius8 => 8 * scaleFactor;
  static double get borderRadius12 => 12 * scaleFactor;
  static double get borderRadius16 => 16 * scaleFactor;
  static double get borderRadius20 => 20 * scaleFactor;

  // Helper methods for responsive design
  static double widthPercent(double percent) {
    return screenWidth * (percent / 100);
  }

  static double heightPercent(double percent) {
    return screenHeight * (percent / 100);
  }

  // Check if device is small screen
  static bool get isSmallScreen => screenWidth < 600;
  
  // Check if device is tablet
  static bool get isTablet => screenWidth >= 600;

  // Adaptive sizing based on screen size
  static double adaptiveSize(double baseSize) {
    double adaptedSize = baseSize * scaleFactor;
    
    // Moderate reduction for very small screens to maintain readability
    if (screenWidth < 360) {
      adaptedSize *= 0.9; // Less aggressive reduction for tiny screens
    } else if (screenWidth < 400) {
      adaptedSize *= 0.95; // Very small reduction for small screens
    }
    
    return adaptedSize;
  }

  // Automatic scaling for any hardcoded value - use this for all sizes!
  static double scale(double value) => adaptiveSize(value);

  // Scale EdgeInsets
  static EdgeInsets scaleEdgeInsets(EdgeInsets insets) {
    return EdgeInsets.only(
      top: scale(insets.top),
      right: scale(insets.right),
      bottom: scale(insets.bottom),
      left: scale(insets.left),
    );
  }

  // Common scaled EdgeInsets
  static EdgeInsets get paddingAll8 => EdgeInsets.all(scale(8));
  static EdgeInsets get paddingAll12 => EdgeInsets.all(scale(12));
  static EdgeInsets get paddingAll16 => EdgeInsets.all(scale(16));
  static EdgeInsets get paddingAll20 => EdgeInsets.all(scale(20));
  static EdgeInsets get paddingAll24 => EdgeInsets.all(scale(24));
  
  static EdgeInsets paddingSymmetric({double horizontal = 0, double vertical = 0}) {
    return EdgeInsets.symmetric(
      horizontal: scale(horizontal),
      vertical: scale(vertical),
    );
  }

  // Text styles with consistent scaling
  static TextStyle titleStyle({Color? color}) {
    return TextStyle(
      fontSize: fontSize24,
      fontWeight: FontWeight.bold,
      color: color,
    );
  }

  static TextStyle subtitleStyle({Color? color}) {
    return TextStyle(
      fontSize: fontSize18,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle bodyStyle({Color? color}) {
    return TextStyle(
      fontSize: fontSize16,
      color: color,
    );
  }

  static TextStyle captionStyle({Color? color}) {
    return TextStyle(
      fontSize: fontSize14,
      color: color,
    );
  }

  static TextStyle smallStyle({Color? color}) {
    return TextStyle(
      fontSize: fontSize12,
      color: color,
    );
  }
}
