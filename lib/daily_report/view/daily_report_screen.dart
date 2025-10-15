import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/constant/color.dart';
import '../controller/dailt_report_controller.dart';

import '../data/daily_report_data.dart';
import 'taps/student_report.dart';
import 'taps/student_report_entry.dart';

class StudentDailyReportScreen extends StatelessWidget {
  final StudentDailyReportController controller = Get.put(
    StudentDailyReportController(ReportData(Crud())),
  );

  StudentDailyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (controller.tempReports.isNotEmpty) {
          final bool? shouldPop = await showDialog<bool>(
            context: context,
            builder: (context) => Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0), // حواف مدورة
              ),
              elevation: 10, // إضافة ظل
              child: Container(
                width: double.infinity - 30,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade50, Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "تنبيه",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "هناك تقارير غير محفوظة. هل تريد حفظها قبل الخروج؟",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueGrey.shade800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            controller.addReport().then((_) {
                              Navigator.of(context).pop(true); // تأكيد الخروج
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "حفظ والخروج",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(true); // تأكيد الخروج
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade600,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "خروج دون حفظ",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          return shouldPop ?? false;
        }
        return true;
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('إدارة تقرير الطلاب', style: TextStyle(fontSize: 18)),
            centerTitle: true,
            backgroundColor: AppColor.primaryColor,
            actions: [
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: 'حذف تقرير اليوم',
                onPressed: () async {
                  // 🔹 كود الحذف اللي عندك
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'تحديث',
                onPressed: () async {
                  // 🔹 كود التحديث اللي عندك
                },
              ),

              /// 🔹 هنا منيو الإعدادات
              PopupMenuButton<String>(
                icon: const Icon(Icons.settings),
                tooltip: "إعدادات",
                onSelected: (value) {
                  if (value == "toggleList") {
                    controller.toggleDropdownType();
                  } else if (value == "toggleSort") {
                    controller.toggleSort();
                  } else if (value == "toggleEvaluation") {
                    controller.toggleEvaluationType();
                  }
                },
                itemBuilder: (BuildContext context) => [
                  // 🔹 خيار التبديل بين القوائم
                  PopupMenuItem(
                    value: "toggleList",
                    child: Obx(() {
                      return Row(
                        children: [
                          Icon(
                            controller.useSearchableDropdown.value ? Icons.list : Icons.search,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.useSearchableDropdown.value
                                ? "استخدام القوائم العادية"
                                : "استخدام القوائم القابلة للبحث",
                          ),
                        ],
                      );
                    }),
                  ),
                  const PopupMenuDivider(),

                  // 🔹 خيار ترتيب السور
                  PopupMenuItem(
                    value: "toggleSort",
                    child: Obx(() {
                      return Row(
                        children: [
                          Icon(
                            !controller.sortFromBaqara.value ? Icons.arrow_downward : Icons.arrow_upward,
                            color: Colors.brown,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            !controller.sortFromBaqara.value ? "ترتيب: البقرة → الناس" : "ترتيب: الناس → البقرة",
                          ),
                        ],
                      );
                    }),
                  ),
                  const PopupMenuDivider(),

                  // 🔹 خيار عرض التقييم
                  PopupMenuItem(
                    value: "toggleEvaluation",
                    child: Obx(() {
                      return Row(
                        children: [
                          Icon(
                            !controller.useChipEvaluation.value ? Icons.grid_view : Icons.arrow_drop_down_circle,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.useChipEvaluation.value ? "عرض التقييم كقائمة" : "عرض التقييم كخانات",
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ],
            bottom: const TabBar(
              indicatorWeight: 2,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorColor: Color.fromARGB(255, 87, 49, 6),
              tabs: [
                Tab(
                  child: Text(
                    "إدخال تقرير",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontFamily: "Schyler",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Tab(
                //   child: Text(
                //     "تعديل التقرير",
                //     style: TextStyle(
                //       fontSize: 12,
                //       color: Colors.white,
                //       fontFamily: "Schyler",
                //       fontWeight: FontWeight.bold,
                //     ),
                //   ),
                // ),
                Tab(
                  child: Text(
                    "ملخص التقارير",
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
              StudentReportEntryTab(),
              // StudentEditReportTab(),
              StudentReportSummaryTab(),
            ],
          ),
        ),
      ),
    );
  }
}
