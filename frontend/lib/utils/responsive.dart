import 'package:flutter/material.dart';

class ResponsiveHelper {
  static double getWidth(BuildContext context, double percentage) {
    return MediaQuery.of(context).size.width * (percentage / 100);
  }

  static double getHeight(BuildContext context, double percentage) {
    return MediaQuery.of(context).size.height * (percentage / 100);
  }

  static double getFontSize(BuildContext context, double baseFontSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) {
      return baseFontSize * 0.85;
    } else if (screenWidth > 600) {
      return baseFontSize * 1.15;
    }
    return baseFontSize;
  }

  static EdgeInsets getResponsivePadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final basePadding = screenWidth * 0.04; // 4% of screen width
    return EdgeInsets.all(basePadding.clamp(16.0, 32.0));
  }

  static EdgeInsets getKeyboardAwarePadding(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.06; // 6% of screen width

    return EdgeInsets.fromLTRB(
      horizontalPadding.clamp(16.0, 32.0),
      16.0,
      horizontalPadding.clamp(16.0, 32.0),
      keyboardHeight > 0 ? keyboardHeight + 16 : 32.0,
    );
  }

  static double getCardBorderRadius(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return (screenWidth * 0.04).clamp(12.0, 20.0);
  }

  static double getIconSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final responsiveSize =
        screenWidth * (baseSize / 375); // Base on iPhone X width
    return responsiveSize.clamp(baseSize * 0.8, baseSize * 1.2);
  }

  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width > 1200;
  }

  static double getButtonHeight(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return (screenHeight * 0.07).clamp(48.0, 60.0);
  }
}

class ResponsiveTextStyles {
  static TextStyle getHeadline(BuildContext context) {
    return TextStyle(
      fontFamily: 'SF Pro Display',
      fontSize: ResponsiveHelper.getFontSize(context, 32),
      fontWeight: FontWeight.w700,
      color: const Color(0xFF1A1A2E),
      letterSpacing: -0.5,
    );
  }

  static TextStyle getTitle(BuildContext context) {
    return TextStyle(
      fontFamily: 'SF Pro Display',
      fontSize: ResponsiveHelper.getFontSize(context, 24),
      fontWeight: FontWeight.w600,
      color: const Color(0xFF1A1A2E),
      letterSpacing: -0.3,
    );
  }

  static TextStyle getBody(BuildContext context) {
    return TextStyle(
      fontFamily: 'SF Pro Text',
      fontSize: ResponsiveHelper.getFontSize(context, 17),
      fontWeight: FontWeight.w400,
      color: const Color(0xFF2C2C2E),
      letterSpacing: -0.2,
    );
  }

  static TextStyle getCaption(BuildContext context) {
    return TextStyle(
      fontFamily: 'SF Pro Text',
      fontSize: ResponsiveHelper.getFontSize(context, 15),
      fontWeight: FontWeight.w400,
      color: const Color(0xFF48484A),
      letterSpacing: -0.1,
    );
  }

  static TextStyle getButton(BuildContext context) {
    return TextStyle(
      fontFamily: 'SF Pro Text',
      fontSize: ResponsiveHelper.getFontSize(context, 17),
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
    );
  }
}
