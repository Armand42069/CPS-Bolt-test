import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/constants.dart';

/// Custom SVG widget
class CustomSvgWidget extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final Color? color;
  final BoxFit fit;

  const CustomSvgWidget({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.color,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: width,
      height: height,
      colorFilter: color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
      fit: fit,
      placeholderBuilder: (context) => Container(
        width: width,
        height: height,
        color: AppConstants.surfaceColor,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

/// Network SVG widget
class NetworkSvgWidget extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final Color? color;
  final BoxFit fit;

  const NetworkSvgWidget({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.color,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.network(
      url,
      width: width,
      height: height,
      colorFilter: color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
      fit: fit,
      placeholderBuilder: (context) => Container(
        width: width,
        height: height,
        color: AppConstants.surfaceColor,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}
