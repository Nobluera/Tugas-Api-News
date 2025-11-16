import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/app_colors.dart';

class ThemeController extends GetxController {
  // status dark mode
  RxBool isDark = false.obs;

  // toggle tema
  void toggleTheme() {
    isDark.value = !isDark.value;

    // langsung ubah theme global sesuai AppColors reactive
    Get.changeTheme(
      ThemeData(
        brightness: isDark.value ? Brightness.dark : Brightness.light,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.surface,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textPrimary),
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardColor: AppColors.surface,
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: AppColors.textPrimary),
          bodyMedium: TextStyle(color: AppColors.textPrimary),
          bodySmall: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}