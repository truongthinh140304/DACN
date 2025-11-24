import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ChildColorHelper {
  // Danh sách màu sắc mặc định khi chưa có màu tuỳ chỉnh
  static final List<Color> _childColors = [
    AppColors.primaryBlue,
    AppColors.secondaryOrange,
    AppColors.accentPurple,
    AppColors.accentGreen,
    AppColors.accentPink,
    Colors.teal,
    Colors.amber,
    Colors.indigo,
    Colors.cyan,
    Colors.deepOrange,
  ];

  static List<Color> get availableColors => List.unmodifiable(_childColors);

  static Color getColorForChild(int childId, {String? colorHex}) {
    final parsedColor = colorFromHex(colorHex);
    if (parsedColor != null) return parsedColor;
    return getFallbackColor(childId);
  }

  static Color getFallbackColor(int childId) {
    final index = childId % _childColors.length;
    return _childColors[index.abs()];
  }

  static LinearGradient getGradientForChild(int childId, {String? colorHex}) {
    final color = getColorForChild(childId, colorHex: colorHex);
    return LinearGradient(
      colors: [
        color.withOpacity(0.95),
        color.withOpacity(0.7),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static Color? colorFromHex(String? hex) {
    final normalized = normalizeHex(hex);
    if (normalized == null) return null;
    final value = int.tryParse(normalized.substring(1), radix: 16);
    if (value == null) return null;
    return Color(int.parse('0xFF${normalized.substring(1)}'));
  }

  static String colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  static String? normalizeHex(String? hex) {
    if (hex == null) return null;
    var value = hex.trim();
    if (value.isEmpty) return null;
    if (value.startsWith('#')) {
      value = value.substring(1);
    }
    if (value.length == 8) {
      // Bỏ alpha nếu có (#AARRGGBB -> RRGGBB)
      value = value.substring(2);
    } else if (value.length != 6) {
      return null;
    }
    return '#${value.toUpperCase()}';
  }
}

