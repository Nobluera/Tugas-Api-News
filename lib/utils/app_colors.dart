import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';

/// Semua warna dalam aplikasi akan mengikuti perubahan tema
class AppColors {
  // Ambil ThemeController
  static ThemeController get _theme => Get.find<ThemeController>();

  /// Background utama
  static Color get background =>
      _theme.isDark.value ? const Color(0xFF121212) : Colors.white;

  /// Card / Container / Surface
  static Color get surface =>
      _theme.isDark.value ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);

  /// Primary tetap sama (biru)
  static Color get primary => const Color(0xFF0080FF);

  /// Teks utama
  static Color get textPrimary =>
      _theme.isDark.value ? Colors.white : Colors.black;

  /// Teks kedua
  static Color get textSecondary =>
      _theme.isDark.value ? Colors.grey[400]! : Colors.grey[700]!;
}
