// ملف: lib/core/constant/color.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/change_color/change_con.dart';

class AppColor {
  static var pri;

  static Color get grey => const Color.fromARGB(255, 105, 105, 105);
  static Color get black => const Color(0xff000000);

  static Color get primaryColor =>
      Get.find<ColorController>().primaryColor.value;
  static Color get primaryColor2 =>
      Get.find<ColorController>().secondaryColor.value;
  static Color get background =>
      Get.find<ColorController>().backgroundColor.value;
}
