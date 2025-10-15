import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constant/color.dart';
import '../../core/localization/chengelocal.dart';
import '../../homePage/controller/homepage_controller.dart';
import '../../profile/view/profile_screen.dart';
import 'change_password_screen.dart';
import '../../core/controller/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalController controller = Get.put(LocalController());
  final ThemeController themeController = Get.put(ThemeController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Column(children: [
          Text(
            'الإعدادات العامة',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          // ListTile(
          //   title: const Text('الوضع الداكن'),
          //   trailing: Obx(() {
          //     return Switch(
          //       value: themeController.isDarkMode.value,
          //       onChanged: (value) {
          //         themeController.toggleTheme();
          //       },
          //     );
          //   }),
          // ),
          const Divider(),
          ListTile(
            title: const Text('تغيير اللغة'),
            trailing: DropdownButton<String>(
              value: Get.locale?.languageCode ?? 'ar', // اللغة الافتراضية
              items: <String>['ar', 'en'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value == 'ar' ? 'العربية' : 'English'),
                );
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  controller.changeLang(newValue);
                  // Get.offAll(
                  //     () => LanguageScreen()); // الانتقال إلى شاشة اللغة
                }
              },
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('تغيير كلمة المرور'),
            onTap: () {
              Get.to(() => const ChangePasswordScreen());
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('الملف الشخصي'),
            onTap: () {
              Get.to(() => ProfileScreen());
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('تسجيل الخروج'),
            onTap: () async {
              await HomepageController().logout();
            },
          ),
        ]),
      ),
    );
  }
}
