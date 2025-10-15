import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/plans/view/view_by_session_widget.dart';

import '../../core/class/crud.dart';
import '../../core/constant/color.dart';
import '../../daily_report/widget/session_student_selector.dart';
import '../../plans/data/plans_data.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/view_plans_controller.dart';
import 'view_by_student_widget.dart';

class ViewPlansScreen extends StatelessWidget {
  final ViewPlansController controller = Get.put(ViewPlansController(PlanData(Crud())));

  ViewPlansScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primaryColor,
          title: const Text(
            'عرض الخطط السابقة',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontFamily: "Schyler",
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () async {
                // عرض نافذة اختيار نوع التقرير
                await _showReportTypeDialog(context);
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
                  'حسب الطالب',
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
                  'حسب الحلقة',
                  style: TextStyle(
                    fontSize: 13,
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
            ViewByStudentWidget(controller: controller),
            ViewBySessionWidget(controller: controller),
          ],
        ),
      ),
    );
  }

  Future<void> _showReportTypeDialog(BuildContext context) async {
    await Get.dialog(
      AlertDialog(
        title: const Text('تحديد نوع التقرير'),
        content: Obx(() => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('تقرير حسب الطالب'),
                  leading: Radio<String>(
                    value: 'student',
                    groupValue: controller.typeReportPdf.value,
                    onChanged: (value) {
                      controller.typeReportPdf.value = value!;
                    },
                  ),
                  onTap: () {
                    controller.typeReportPdf.value = 'student';
                  },
                ),
                ListTile(
                  title: const Text('تقرير حسب الحلقة'),
                  leading: Radio<String>(
                    value: 'session',
                    groupValue: controller.typeReportPdf.value,
                    onChanged: (value) {
                      controller.typeReportPdf.value = value!;
                    },
                  ),
                  onTap: () {
                    controller.typeReportPdf.value = 'session';
                  },
                ),
              ],
            )),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          ElevatedButton(
              onPressed: () {
                if (controller.typeReportPdf.value.isNotEmpty) {
                  Get.back();
                  _showEntitySelectionDialog(context, controller.typeReportPdf.value);
                } else {
                  Get.snackbar("تنبيه", "يرجى اختيار نوع التقرير");
                }
              },
              child: const Text('التالي'))
        ],
      ),
    );
  }

  Future<void> _showEntitySelectionDialog(BuildContext context, String typeReportPdf) async {
    await Get.dialog(
      AlertDialog(
        title: Text(typeReportPdf == 'student' ? 'اختر الطالب' : 'اختر الحلقة'),
        content: SingleChildScrollView(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.typeReportPdf.toString() == 'student')
              SizedBox(
                height: 130, // Adjust the height as needed
                child: SessionStudentSelector(
                  onSelected: (sessionId, studentId, students) {
                    controller.selectedSessionByReport.value = sessionId ?? '';
                    controller.selectedStudentByReport.value = studentId ?? '';
                  },
                ),
              )
            else
              SizedBox(
                height: 70, // Adjust the height as needed
                child: SessionSelector(
                  onSelected: (sessionId) {
                    controller.selectedSessionByReport.value = sessionId ?? '';
                  },
                ),
              ),
            GestureDetector(
              onTap: () => controller.selectDate(context, controller.startDateControllerPDf),
              child: AbsorbPointer(
                child: CustomTextFormAuth(
                  hintText: "من تاريخ",
                  labelText: "من تاريخ",
                  icondata: Icons.calendar_today,
                  myController: controller.startDateControllerPDf,
                  valid: (value) {
                    if (value!.isEmpty) return 'يرجى تحديد تاريخ البداية';
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => controller.selectDate(context, controller.endDateControllerPDF),
              child: AbsorbPointer(
                child: CustomTextFormAuth(
                  hintText: "إلى تاريخ",
                  labelText: "إلى تاريخ",
                  icondata: Icons.calendar_today,
                  myController: controller.endDateControllerPDF,
                  valid: (value) {
                    if (value!.isEmpty) return 'يرجى تحديد تاريخ النهاية';
                    return null;
                  },
                ),
              ),
            ),
          ],
        )),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          GetBuilder<ViewPlansController>(
            builder: (controller) {
              return controller.isLoading.value
                  ? SizedBox(
                      width: 70,
                      height: 24,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                          strokeWidth: 4,
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () async {
                        controller.createReportPdf();
                      },
                      child: const Text('إنشاء التقرير'),
                    );
            },
          ),
        ],
      ),
    );
  }
}
