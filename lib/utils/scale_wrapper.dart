import 'package:flutter/material.dart';
import 'responsive_utils.dart';

/// A wrapper widget that automatically scales its child for overflow prevention
class ScaleWrapper extends StatelessWidget {
  final Widget child;
  final double? customScaleFactor;
  
  const ScaleWrapper({
    super.key,
    required this.child,
    this.customScaleFactor,
  });

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    
    // Use custom scale factor if provided, otherwise use adaptive scaling
    final scale = customScaleFactor ?? ResponsiveUtils.scaleFactor;
    
    // Apply additional reduction for very small screens
    final finalScale = ResponsiveUtils.screenWidth < 360 ? scale * 0.85 : scale;
    
    return Transform.scale(
      scale: finalScale,
      child: child,
    );
  }
}

/// Extension to make it easier to wrap any widget with scaling
extension ScaleableWidget on Widget {
  Widget scaled([double? customScale]) => ScaleWrapper(
    customScaleFactor: customScale,
    child: this,
  );
}

/// Automatically scaled SizedBox
class ScaledSizedBox extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  
  const ScaledSizedBox({
    super.key,
    this.width,
    this.height,
    this.child,
  });
  
  const ScaledSizedBox.height(this.height, {super.key}) 
    : width = null, child = null;
    
  const ScaledSizedBox.width(this.width, {super.key}) 
    : height = null, child = null;

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    return SizedBox(
      width: width != null ? ResponsiveUtils.scale(width!) : null,
      height: height != null ? ResponsiveUtils.scale(height!) : null,
      child: child,
    );
  }
}

/// Automatically scaled Padding
class ScaledPadding extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;
  
  const ScaledPadding({
    super.key,
    required this.padding,
    required this.child,
  });
  
  ScaledPadding.all(double value, {super.key, required this.child})
    : padding = EdgeInsets.all(value);
    
  ScaledPadding.symmetric({
    super.key,
    required this.child,
    double horizontal = 0,
    double vertical = 0,
  }) : padding = EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    
    EdgeInsetsGeometry scaledPadding;
    if (padding is EdgeInsets) {
      final edgeInsets = padding as EdgeInsets;
      scaledPadding = EdgeInsets.only(
        top: ResponsiveUtils.scale(edgeInsets.top),
        right: ResponsiveUtils.scale(edgeInsets.right),
        bottom: ResponsiveUtils.scale(edgeInsets.bottom),
        left: ResponsiveUtils.scale(edgeInsets.left),
      );
    } else {
      scaledPadding = padding; // Fallback for complex padding types
    }
    
    return Padding(
      padding: scaledPadding,
      child: child,
    );
  }
}
