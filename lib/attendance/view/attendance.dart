import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../core/class/crud.dart';
import '../controller/attendance_controller.dart';
import '../data/attendance_data.dart';
import 'taps/attendance_report_tab.dart';
import 'taps/edit_student_status_tab.dart';
import 'taps/student_preparation_tab.dart';

class StudentAttendanceScreen extends StatelessWidget {
  final StudentAttendanceController controller = Get.put(
    StudentAttendanceController(AttendanceData(Crud())),
  );

  StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // عدد التبويبات
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة حضور الطلاب'),
          centerTitle: true,
          backgroundColor: AppColor.primaryColor,
          actions: [
            // أيقونة حذف تقرير اليوم
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'حذف تقرير اليوم',
              onPressed: () async {
                final date = controller.dateController.text;

                if (date.isEmpty) {
                  Get.snackbar(
                    "تحذير",
                    "يجب تحديد تاريخ أولاً",
                    backgroundColor: Colors.orange,
                    colorText: Colors.white,
                  );
                  return;
                }

                if (controller.selectSession.value.isEmpty) {
                  Get.snackbar(
                    "تحذير",
                    "يجب تحديد الحلقة أولاً",
                    backgroundColor: Colors.orange,
                    colorText: Colors.white,
                  );
                  return;
                }

                final sessionName = controller.sessions
                    .firstWhere((session) =>
                        session.sessionId == controller.selectSession.value)
                    .sessionName;

                final confirmed = await Get.defaultDialog<bool>(
                  title: "تأكيد الحذف",
                  middleText:
                      "هل أنت متأكد من حذف تقرير الحضور لحلقة $sessionName ليوم $date؟",
                  textConfirm: "نعم",
                  textCancel: "لا",
                  confirmTextColor: Colors.white,
                  cancelTextColor: AppColor.primaryColor,
                  buttonColor: AppColor.primaryColor,
                  onConfirm: () {
                    Get.back(result: true);
                  },
                  onCancel: () {
                    Get.back(result: false);
                  },
                );

                if (confirmed == true) {
                  // عرض دائرة التحميل
                  Get.dialog(
                    WillPopScope(
                      onWillPop: () async => false,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    barrierDismissible: false,
                  );

                  try {
                    bool hasSyncedRecords =
                        await controller.checkSyncedRecords(date);
                    bool deletionResult = false;

                    if (hasSyncedRecords) {
                      // إذا كانت هناك سجلات متزامنة
                      if (!controller.internetChecker.isConnected.value) {
                        Get.back();
                        Get.snackbar(
                          "ملاحظة",
                          "يجب الاتصال بالإنترنت لحذف التقارير المتزامنة",
                          backgroundColor: AppColor.primaryColor,
                          colorText: Colors.white,
                        );
                        return;
                      }

                      deletionResult =
                          await controller.deleteSyncedRecords(date);
                    } else {
                      // إذا كانت كل السجلات غير متزامنة
                      deletionResult =
                          await controller.deleteLocalRecords(date);
                    }

                    Get.back(); // إغلاق دائرة التحميل

                    if (deletionResult) {
                      Get.snackbar(
                        "نجاح",
                        "تم الحذف بنجاح",
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                      );

                      await controller.getStudents(); // تحديث البيانات
                    } else {
                      Get.snackbar(
                        "تحذير",
                        "لم يتم العثور على بيانات للحذف",
                        backgroundColor: Colors.orange,
                        colorText: Colors.white,
                      );
                    }
                  } catch (e) {
                    Get.back();
                    Get.snackbar(
                      "خطأ",
                      "حدث خطأ أثناء الحذف: ${e.toString()}",
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث',
              onPressed: () async {
                // عرض رسالة تحميل
                Get.dialog(
                  AlertDialog(
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text("جاري إرسال البيانات..."),
                      ],
                    ),
                  ),
                  barrierDismissible: false,
                );

                try {
                  // إرسال البيانات المخزنة
                  await controller.sendStoredAttendance();

                  if (1 == 1) {
                    // حذف البيانات المحلية
                    final deleteResult = await controller.sqlDB
                        .deleteData("delete from attendance");
                    print("تم حذف البيانات المحلية: $deleteResult");
                    // جلب البيانات الجديدة
                    await controller.getStudents();
                    // إغلاق رسالة التحميل
                    Get.back();
                    // عرض رسالة نجاح
                    Get.snackbar(
                      "نجاح",
                      "تم إرسال البيانات وحفظها بنجاح",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                      duration: Duration(seconds: 3),
                    );
                  } else {
                    // إغلاق رسالة التحميل
                    Get.back();

                    // عرض رسالة خطأ
                    Get.snackbar(
                      "خطأ",
                      "فشل في إرسال البيانات، يرجى المحاولة مرة أخرى",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                      duration: Duration(seconds: 3),
                    );
                  }
                } catch (e) {
                  // إغلاق رسالة التحميل في حالة حدوث خطأ
                  Get.back();

                  // عرض رسالة الخطأ
                  Get.snackbar(
                    "خطأ",
                    "حدث خطأ غير متوقع: ${e.toString()}",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                    duration: Duration(seconds: 3),
                  );

                  print("حدث خطأ: $e");
                }
              },
            ),
          ],
          bottom: const TabBar(
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorColor: Color.fromARGB(255, 87, 49, 6),
            tabs: [
              Tab(
                child: Text(
                  "تحضير الحلقات",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "تعديل حالة الطالب",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "تقرير الحضور",
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            StudentPreparationTab(),
            EditStudentStatusTab(),
            AttendanceReportTab(),
          ],
        ),
      ),
    );
  }
}
