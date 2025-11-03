import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Drawer menu item widget
class DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isSelected;
  final Widget? trailing;
  final Color? iconColor;
  final Color? textColor;

  const DrawerMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
    this.trailing,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? (iconColor ?? AppConstants.primaryColor)
            : (iconColor ?? AppConstants.textSecondaryColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? (textColor ?? AppConstants.primaryColor)
              : (textColor ?? AppConstants.textPrimaryColor),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: trailing,
      selected: isSelected,
      selectedTileColor: AppConstants.primaryColor.withOpacity(0.1),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
