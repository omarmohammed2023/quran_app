import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

class ThemeController extends GetxController {
  MyServices myServices = Get.find();
  late RxBool isDarkMode;

  @override
  void onInit() {
    super.onInit();
    isDarkMode =
        (myServices.sharedPreferences.getBool("isDarkMode") ?? false).obs;
  }

  ThemeMode get theme => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    myServices.sharedPreferences.setBool("isDarkMode", isDarkMode.value);
    Get.changeThemeMode(theme);
  }
}
