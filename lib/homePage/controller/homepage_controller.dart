import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/imageasset.dart';
import 'package:system_quran/core/constant/routes.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/plans/controller/plans_controller.dart';
import 'package:system_quran/plans/data/plans_data.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';
import 'package:sqflite/sqflite.dart';
import '../../attendance/controller/attendance_controller.dart';
import '../../attendance/data/attendance_data.dart';
import '../../core/class/crud.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/save_token.dart';
import '../../core/function/update_checker.dart';
import '../../core/service/image_storage_service.dart';
import '../../daily_report/controller/dailt_report_controller.dart';
import '../../daily_report/data/daily_report_data.dart';
import '../../slider_images/controller/slider_image_controller.dart';

class HomepageController extends GetxController {
  MyServices myServices = Get.find();
  RxString imageName = "".obs;
  final InternetChecker internetChecker = Get.find<InternetChecker>();
  final SliderController sliderController = Get.put(SliderController());
  UpdateChecker updateChecker = UpdateChecker();
  @override
  Future<void> onInit() async {
    Future.delayed(Duration.zero, () {
      updateChecker.checkForUpdate(Get.context!);
    });
    imageName.value = myServices.sharedPreferences.getString("schoolImage") ?? AppImageAsset.login;
    await StudentAttendanceController(AttendanceData(Crud())).sendStoredAttendance();
    await StudentDailyReportController(ReportData(Crud())).sendStoredReports();
    super.onInit();

    sliderController.fetchSliderHomePage();
    internetChecker.registerCallback(_handleInternetChange);
    await loadSchoolImage();
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة الرئيسية .");
      await StudentAttendanceController(AttendanceData(Crud())).sendStoredAttendance();
      await StudentDailyReportController(ReportData(Crud())).sendStoredReports();
      await PlanController(PlanData(Crud())).sendStoredPlans();
      sliderController.fetchSliderHomePage();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة الرئيسية.");
    }
  }

  Future<int> getUnsyncedCount(String tableName) async {
    try {
      final SqlDB sqlDB = SqlDB();
      Database? db = await sqlDB.db;
      List<Map<String, dynamic>> result =
          await db!.rawQuery("SELECT COUNT(*) as count FROM $tableName WHERE is_synced = 1");
      int count = result.first["count"];
      await db.close();
      return count;
    } catch (e) {
      print("خطأ أثناء التحقق من البيانات غير المرسلة في $tableName: $e");
      return 0;
    }
  }

  Future<void> logout() async {
    // if (!internetChecker.isConnected.value || !(await checkInternet())) {
    //   await Get.defaultDialog(
    //     title: "⚠️ لا يوجد إنترنت",
    //     middleText: "يجب الاتصال بالإنترنت لتسجيل الخروج.",
    //     textConfirm: "حسناً",
    //     confirmTextColor: Colors.white,
    //     onConfirm: () => Get.back(),
    //   );
    //   return;
    // }
    Map<String, String> tables = {
      "daily_report": "التقارير اليومية",
      "attendance": "تقارير حضور الطلاب",
      "teacher_attendance": "تقارير حضور المدرسين"
    };

    for (var entry in tables.entries) {
      int count = await getUnsyncedCount(entry.key);
      if (count > 0) {
        bool confirm = await showWarningDialog(
            "${entry.value} عددها $count غير مرسلة!\nسيتم فقدانها في حال عدم توفر الإنترنت.\nهل تريد المتابعة؟");
        if (!confirm) return;
      }
    }

    _showLoading();

    try {
      await proceedLogout();
    } catch (e) {
      if (e.toString().contains("Connection failed")) {
        Get.back();
        Get.snackbar("خطا", "لا يوجد اتصال بالانترنت");
        return;
      }
      print("خطأ أثناء تسجيل الخروج: $e");

      Get.back();
      Get.snackbar("Error", "An error occurred during logout.");
    } finally {
      Get.back();
    }
  }

  void _showLoading() {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
  }

  Future<bool> showWarningDialog(String message) async {
    return await Get.defaultDialog(
          title: "تحذير",
          middleText: message,
          textConfirm: "متابعة",
          textCancel: "إلغاء",
          confirmTextColor: Colors.white,
          onConfirm: () => Get.back(result: true),
          onCancel: () => Get.back(result: false),
        ) ??
        false;
  }

  Future<void> proceedLogout() async {
    String? role = myServices.sharedPreferences.getString("role") ?? "";
    String? userId;
    switch (role) {
      case "manager":
        userId = myServices.sharedPreferences.getString("managerId");
        break;
      case "teacher":
        userId = myServices.sharedPreferences.getString("teacherId");
        break;
      case "Admin":
        userId = myServices.sharedPreferences.getString("adminId");
        break;
      case "parent":
        userId = myServices.sharedPreferences.getString("parentId");
        break;
      default:
        Get.snackbar("Error", "Invalid role");
    }

    await deleteFcmToken(userId!, role);
    // نحفظ بيانات البصمة لكن نعطل العرض التلقائي لها عند تسجيل الخروج
    String biometricUsername = myServices.sharedPreferences.getString("biometric_username") ?? "";
    String biometricPassword = myServices.sharedPreferences.getString("biometric_password") ?? "";
    bool isBiometricSaved = (biometricUsername.isNotEmpty && biometricPassword.isNotEmpty);

    await myServices.sharedPreferences.clear();

    // إذا كانت بيانات البصمة محفوظة، نحتفظ بها لكن لا نعرض مربع الحوار تلقائيًا
    if (isBiometricSaved) {
      myServices.sharedPreferences.setBool("show_biometric_prompt_on_start", true);
      myServices.sharedPreferences.setString("biometric_username", biometricUsername);
      myServices.sharedPreferences.setString("biometric_password", biometricPassword);
    }
    myServices.sharedPreferences.setString("step", "1");
    Get.offAllNamed(AppRoutes.login);
  }
}
