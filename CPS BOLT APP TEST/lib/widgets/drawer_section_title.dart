import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Drawer section title widget
class DrawerSectionTitle extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry? padding;

  const DrawerSectionTitle({
    super.key,
    required this.title,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppConstants.textSecondaryColor,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
