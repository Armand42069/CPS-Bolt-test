import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Drawer toggle button
class DrawerButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? color;
  final double? size;

  const DrawerButton({
    super.key,
    this.onPressed,
    this.color,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.menu,
        color: color ?? AppConstants.textPrimaryColor,
        size: size ?? 24,
      ),
      onPressed: onPressed ?? () => Scaffold.of(context).openDrawer(),
      tooltip: 'Open menu',
    );
  }
}

/// Global drawer button that can be used anywhere
class GlobalDrawerButton extends StatelessWidget {
  final Color? color;
  final double? size;

  const GlobalDrawerButton({
    super.key,
    this.color,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => IconButton(
        icon: Icon(
          Icons.menu,
          color: color ?? AppConstants.textPrimaryColor,
          size: size ?? 24,
        ),
        onPressed: () {
          final scaffoldState = Scaffold.maybeOf(context);
          if (scaffoldState != null && scaffoldState.hasDrawer) {
            scaffoldState.openDrawer();
          }
        },
        tooltip: 'Open menu',
      ),
    );
  }
}
