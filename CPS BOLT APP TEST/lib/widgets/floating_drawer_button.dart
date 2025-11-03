import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Floating drawer button
class FloatingDrawerButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;

  const FloatingDrawerButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed ?? () => Scaffold.of(context).openDrawer(),
      backgroundColor: backgroundColor ?? AppConstants.primaryColor,
      child: Icon(
        Icons.menu,
        color: iconColor ?? Colors.white,
      ),
    );
  }
}

/// Mini floating drawer button
class MiniFloatingDrawerButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;

  const MiniFloatingDrawerButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      onPressed: onPressed ?? () => Scaffold.of(context).openDrawer(),
      backgroundColor: backgroundColor ?? AppConstants.primaryColor,
      child: Icon(
        Icons.menu,
        color: iconColor ?? Colors.white,
        size: 20,
      ),
    );
  }
}
