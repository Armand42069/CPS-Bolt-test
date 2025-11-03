import 'package:flutter/material.dart';

/// Custom drawer divider widget
class CustomDrawerDivider extends StatelessWidget {
  final double? height;
  final double? thickness;
  final double? indent;
  final double? endIndent;
  final Color? color;

  const CustomDrawerDivider({
    super.key,
    this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height ?? 1,
      thickness: thickness ?? 1,
      indent: indent ?? 16,
      endIndent: endIndent ?? 16,
      color: color ?? Colors.grey.shade800,
    );
  }
}
