import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/homePage/controller/homepage_controller.dart';
import '../../core/service/services.dart';
import '../../linkapi.dart';
import '../../setting/view/change_password_screen.dart';

class ProfileScreen extends StatelessWidget {
  final MyServices myServices = Get.find();

  ProfileScreen({super.key});
  final HomepageController homepageController = Get.put(HomepageController());

  @override
  Widget build(BuildContext context) {
    String username =
        myServices.sharedPreferences.getString("username") ?? "غير معروف";
    String email =
        myServices.sharedPreferences.getString("email") ?? "غير معروف";
    String role = myServices.sharedPreferences.getString("role") ?? "غير معروف";
    String schoolNameAr =
        myServices.sharedPreferences.getString("schoolNameAr") ?? "غير معروف";
    String schoolNameEn =
        myServices.sharedPreferences.getString("schoolName") ?? "غير معروف";
    String subscriptionEndDate =
        myServices.sharedPreferences.getString("subscriptionEndDate") ??
            "غير معروف";
    String userType =
        homepageController.myServices.sharedPreferences.getString("role") ??
            "parent";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text('الملف الشخصي'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white,
              backgroundImage: userType == "teacher" &&
                      homepageController.myServices.sharedPreferences
                              .getString("teacherImage") !=
                          null &&
                      homepageController.myServices.sharedPreferences
                          .getString("teacherImage")!
                          .isNotEmpty
                  ? CachedNetworkImageProvider(
                      "${AppLink.apiImageRoute}${homepageController.myServices.sharedPreferences.getString("schoolName")}/${homepageController.myServices.sharedPreferences.getString("teacherImage")!}",
                    )
                  : homepageController.myServices.sharedPreferences
                                  .getString("schoolImage") !=
                              null &&
                          homepageController.myServices.sharedPreferences
                              .getString("schoolImage")!
                              .isNotEmpty
                      ? CachedNetworkImageProvider(
                          "${AppLink.apiImageRoute}images_school/${homepageController.myServices.sharedPreferences.getString("schoolImage")!}",
                        )
                      : const AssetImage("assets/images/logo.png")
                          as ImageProvider,
            ),
            const SizedBox(height: 20),
            Text(
              username,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'الإيميل: $email',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              'الصلاحية: $role',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              'اسم المدرسة (عربي): $schoolNameAr',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              'اسم المدرسة (إنجليزي): $schoolNameEn',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              'تاريخ انتهاء الاشتراك: $subscriptionEndDate',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            const SizedBox(height: 10),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: const Icon(Icons.lock, color: Colors.orange),
                title: const Text('تغيير كلمة المرور'),
                onTap: () {
                  Get.to(() => const ChangePasswordScreen());
                },
              ),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('تسجيل الخروج'),
                onTap: () async {
                  await HomepageController().logout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
