import 'package:flutter/material.dart';

/// Displays a stay image safely with an icon fallback if the asset path is
/// empty or cannot be loaded.
Widget buildStayImage(
  String imagePath, {
  double width = 100,
  double height = 100,
  BorderRadius? borderRadius,
}) {
  Widget fallback() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(
        Icons.home_work_outlined,
        size: width * 0.45,
        color: Colors.grey.shade500,
      ),
    );
  }

  final Widget content = imagePath.trim().isEmpty
      ? fallback()
      : Image.asset(
          imagePath.trim(),
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback(),
        );

  if (borderRadius != null) {
    return ClipRRect(borderRadius: borderRadius, child: content);
  }
  return content;
}
