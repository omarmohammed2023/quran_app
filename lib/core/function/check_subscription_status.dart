import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/core/constant/routes.dart';
import '../../subscriptions/controller/sub_controller.dart';
import '../class/statusrequest.dart';
import '../service/services.dart';

MyServices myServices = Get.find();
String? dateNow = myServices.sharedPreferences.getString("subscriptionEndDate") ?? "";
void checkSubscriptionStatus() {
  MyServices myServices = Get.find();

  Future.delayed(Duration.zero, () async {
    await _checkAccountAndSchool(myServices);

    String? subscriptionEndDate = myServices.sharedPreferences.getString("subscriptionEndDate");
    if (subscriptionEndDate == null || subscriptionEndDate.isEmpty) {
      return;
    }

    DateTime endDate = DateTime.tryParse(subscriptionEndDate) ?? DateTime.now();
    DateTime today = DateTime.now();

    try {
      if (today.isAfter(endDate)) {
        _showSubscriptionExpiredDialog();
        return;
      }
    } catch (e) {
      print('حدث خطأ في عرض الحوار: $e');
    }
    Duration difference = endDate.difference(today);
    if (difference.inDays <= 3) {
      String? lastShownStr = myServices.sharedPreferences.getString("lastSubscriptionWarning");
      DateTime now = DateTime.now();

      if (lastShownStr != null) {
        DateTime lastShown = DateTime.tryParse(lastShownStr) ?? DateTime(2000);
        if (now.difference(lastShown).inMinutes < 3) {
          // لم تمر 3 دقائق، لا تعرض التحذير
          return;
        }
      }

      // مرّت 3 دقائق أو لم يُعرض من قبل
      _showSubscriptionWarning(difference.inDays);

      // نحفظ الوقت الحالي كآخر وقت عرضنا فيه التحذير
      myServices.sharedPreferences.setString(
        "lastSubscriptionWarning",
        now.toIso8601String(),
      );
    }
  });
}

Future<void> _checkAccountAndSchool(MyServices myServices) async {
  String? role = myServices.sharedPreferences.getString("role");
  String? schoolId = myServices.sharedPreferences.getString("schoolId");

  if (role != "manager" && role != "teacher" && role != "parent") {
    if (schoolId == null || schoolId.isEmpty) {
      await _showSchoolSelectionDialog();
    }
  }
}

Future<void> _showSchoolSelectionDialog() async {
  await Get.defaultDialog(
    title: "ملاحظة",
    middleText: "يجب اختيار المدرسة أولاً قبل المتابعة",
    textConfirm: "اختيار المدرسة",
    confirmTextColor: Colors.white,
    buttonColor: Colors.blue,
    onConfirm: () {
      Get.back();
      Get.toNamed(AppRoutes.adminDashboard);
    },
    barrierDismissible: false,
  );
}

void _showSubscriptionExpiredDialog() {
  Get.dialog(WillPopScope(
    onWillPop: () async {
      Get.offAllNamed(AppRoutes.home);
      return false;
    },
    child: Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.fastEaseInToSlowEaseOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.grey[50]!,
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // أيقونة متحركة مع تأثير النبض
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        size: 70,
                        color: Colors.red,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // العنوان مع تأثير الظهور
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: AlwaysStoppedAnimation(1.0),
                  curve: Curves.easeIn,
                ),
                child: const Text(
                  "⚠️ انتهى الاشتراك",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 5),

              // النص مع تأثير الظهور التدريجي
              FadeTransition(
                opacity: AlwaysStoppedAnimation(1.0),
                child: Text(
                  "تجاوزت تاريخ انتهاء الاشتراك : $dateNow.يرجى التجديد للمتابعة.",
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 7),

              // نص إضافي
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  "لتحديث بيانات الاشتراك، يرجى الضغط على الزر أدناه",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 10),

              // زر تحديث البيانات
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.7, end: 1.0),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        String? schoolId = Get.find<MyServices>().sharedPreferences.getString("schoolId");
                        SubscriptionController subscriptionController = Get.put(SubscriptionController());
                        Get.dialog(
                          Dialog(
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(color: Colors.green),
                                  const SizedBox(height: 15),
                                  const Text("جاري التحديث..."),
                                  const SizedBox(height: 10),
                                  Text(
                                    "دقائق الإنتظار اجعلها استغفار",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          barrierDismissible: false,
                        );

                        // استدعاء الدالة
                        await subscriptionController.getDataSub(
                          schoolId!,
                          Get.find<MyServices>().sharedPreferences,
                        );

                        // اغلاق اللودينغ
                        Get.back();

                        // التفاعل مع النتيجة
                        if (subscriptionController.statusRequest == StatusRequest.success) {
                          Get.back(); // إغلاق الحوار الحالي
                          Get.back(); // إغلاق الحوار الحالي
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("تم تجديد بيانات الاشتراك بنجاح"),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 3),
                            ),
                          );
                        } else {
                          Get.snackbar(
                            "❌ خطأ",
                            "فشل في تحديث بيانات الاشتراك",
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                            duration: const Duration(seconds: 3),
                            icon: const Icon(Icons.error, color: Colors.white),
                            borderRadius: 15,
                            margin: const EdgeInsets.all(15),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                        shadowColor: Colors.green.withOpacity(0.5),
                      ),
                      icon: const Icon(Icons.refresh, size: 22),
                      label: const Text(
                        "تحديث تاريخ الاشتراك",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // الأزرار
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // زر التجديد
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.back();
                          Get.offAndToNamed(AppRoutes.renewSubscriptionScreen);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                          shadowColor: Colors.green.withOpacity(0.5),
                        ),
                        icon: const Icon(Icons.autorenew, size: 20),
                        label: const Text(
                          "تجديد",
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),

                  // زر تسجيل الخروج
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: ElevatedButton.icon(
                        onPressed: () => Get.offAllNamed(AppRoutes.login),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 254, 34, 34),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                          shadowColor: Colors.grey.withOpacity(0.5),
                        ),
                        icon: const Icon(Icons.logout, size: 20),
                        label: const Text(
                          "تسجيل الخروج",
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      // يمنع الإغلاق بالنقر بالخارج
    ),
  ));
}

void _showSubscriptionWarning(int remainingDays) {
  if (Get.overlayContext != null) {
    Get.snackbar(
      "⚠️ تنبيه هام",
      "تبقّى فقط $remainingDays ${remainingDays == 1 ? "يوم" : "أيام"} على انتهاء اشتراكك.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColor.primaryColor,
      colorText: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
      borderRadius: 16,
      duration: const Duration(seconds: 10),
      shouldIconPulse: true,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      messageText: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            " يرجى تجديد الاشتراك لتجنب انقطاع الخدمة.تبقّى فقط $remainingDays ${remainingDays == 1 ? "يوم" : "أيام"} على انتهاء اشتراكك.",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "إذا كنت قد جددت، يرجى تسجيل الخروج ثم الدخول مجددًا.",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
            ),
          ),
        ],
      ),
      mainButton: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: AppColor.primaryColor2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () => Get.toNamed(AppRoutes.renewSubscriptionScreen),
        icon: const Icon(Icons.refresh),
        label: const Text(
          "تجديد الآن",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  } else {
    print("⚠ لا يمكن عرض Snackbar لأن السياق غير جاهز");
  }
}
