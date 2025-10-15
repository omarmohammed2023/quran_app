import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

class ColorController extends GetxController {
  MyServices myServices = Get.find();

  // الألوان الأساسية
  late Rx<Color> primaryColor;
  late Rx<Color> secondaryColor;
  
  late Rx<Color> backgroundColor;

  @override
  void onInit() {
    super.onInit();
    // تحميل الألوان المحفوظة أو استخدام القيم الافتراضية
    primaryColor = Color(_getColorFromPreferences("primaryColor", 0xFFFF5722)).obs;
    secondaryColor = Color(_getColorFromPreferences("secondaryColor", 0xFF1A68F8)).obs;
    backgroundColor = Color(_getColorFromPreferences("backgroundColor", 0xFFF8F9FD)).obs;
  }

  int _getColorFromPreferences(String key, int defaultColor) {
    return myServices.sharedPreferences.getInt(key) ?? defaultColor;
  }

  void _saveColorToPreferences(String key, Color color) {
    myServices.sharedPreferences.setInt(key, color.value);
  }

  // دوال تحديث الألوان
  void updatePrimaryColor(Color color) {
    primaryColor.value = color;
    _saveColorToPreferences("primaryColor", color);
  }

  void updateSecondaryColor(Color color) {
    secondaryColor.value = color;
    _saveColorToPreferences("secondaryColor", color);
  }

  void updateBackgroundColor(Color color) {
    backgroundColor.value = color;
    _saveColorToPreferences("backgroundColor", color);
  }

  // التدرجات اللونية
  final primaryGradient = LinearGradient(
    colors: [Color.fromARGB(255, 230, 148, 26), Color.fromARGB(255, 255, 193, 7)],
  ).obs;

  // إعدادات السمة
  final themeMode = ThemeMode.system.obs;
  final useGradient = false.obs;

  void updatePrimaryGradient(LinearGradient gradient) => primaryGradient.value = gradient;
  void toggleUseGradient(bool value) => useGradient.value = value;

  // دوال السمة
  void updateThemeMode(ThemeMode mode) => themeMode.value = mode;

  // استعادة الإعدادات الافتراضية
  void resetToDefault() {
    updatePrimaryColor(const Color(0xFFE6941A));
    updateSecondaryColor(const Color(0xFF1A68F8));
    updateBackgroundColor(const Color(0xFFF8F9FD));
    primaryGradient.value = LinearGradient(
      colors: [Color.fromARGB(255, 230, 148, 26), Color.fromARGB(255, 255, 193, 7)],
    );
    useGradient.value = false;
    themeMode.value = ThemeMode.system;
  }

  // دالة مساعدة للتحقق من التدرجات
  bool areGradientsEqual(LinearGradient a, LinearGradient b) {
    return a.colors == b.colors;
  }
}
