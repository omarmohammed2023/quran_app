import '../../core/constant/apptheme.dart';
import '../../core/service/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocalController extends GetxController {
  Locale? language;
  MyServices myServices = Get.find();

  ThemeData appTheme = ThemeEnglish;

  changeLang(String langcode) {
    Locale locale = Locale(langcode);
    myServices.sharedPreferences.setString("lang", langcode);
    appTheme = langcode == "ar" ? themeArabic : ThemeEnglish;
    Get.changeTheme(appTheme);
    Get.updateLocale(locale);
  }

  @override
  void onInit() {
    String? sharedPrefLang = myServices.sharedPreferences.getString("lang");
    if (sharedPrefLang == "ar") {
      language = const Locale("ar");
      appTheme = themeArabic;
    } else if (sharedPrefLang == "en") {
      language = const Locale("en");
      appTheme = ThemeEnglish;
    } else {
      var deviceLocale = Get.deviceLocale;
      language = deviceLocale != null
          ? Locale(deviceLocale.languageCode)
          : Locale('en');
      appTheme = ThemeEnglish;
    }
    super.onInit();
  }
}
