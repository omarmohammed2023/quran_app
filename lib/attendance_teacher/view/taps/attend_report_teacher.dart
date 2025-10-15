import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../controller/attendance_tech_controller.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import 'package:system_quran/core/constant/routes.dart';

class MonthlyTeacherReportScreen extends StatelessWidget {
  final TeacherAttendanceController controller = Get.find();

  MonthlyTeacherReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            const Text(
              'التقرير الشهري للمدرسين',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // اختيار المدرس

            // التاريخ من / إلى
            Row(
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: () {
                      controller.selectDate(context, controller.fromDateController);
                    },
                    child: AbsorbPointer(
                      child: CustomTextFormAuth(
                        hintText: "التاريخ من",
                        labelText: "التاريخ من",
                        icondata: Icons.calendar_today,
                        myController: controller.fromDateController,
                        valid: (value) => value!.isEmpty ? 'يرجى تحديد التاريخ' : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: GestureDetector(
                    onTap: () {
                      controller.selectDate(context, controller.toDateController);
                    },
                    child: AbsorbPointer(
                      child: CustomTextFormAuth(
                        hintText: "التاريخ إلى",
                        labelText: "التاريخ إلى",
                        icondata: Icons.calendar_today,
                        myController: controller.toDateController,
                        valid: (value) => value!.isEmpty ? 'يرجى تحديد التاريخ' : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // أزرار عرض وتصدير
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.generateMonthlyReportForTeachers,
                    icon: const Icon(Icons.visibility, color: Colors.white),
                    label: const Text("عرض التقرير", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(() => ElevatedButton.icon(
                        onPressed: controller.isLoading.value
                            ? null
                            : () async {
                                // await controller.exportTeacherReportToPdf();
                              },
                        icon: controller.isLoading.value
                            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            : const Icon(Icons.picture_as_pdf, color: Colors.white),
                        label: const Text("تصدير PDF", style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor2,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      )),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // عرض التقرير
            Obx(() {
              if (controller.reports.isEmpty) {
                return const Center(
                  child: Text("لا توجد تقارير", style: TextStyle(fontSize: 18, color: Colors.grey)),
                );
              } else {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    border: TableBorder.all(color: Colors.grey),
                    columnSpacing: 20,
                    columns: const [
                      DataColumn(label: Text('الاسم', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('الحضور', style: TextStyle(color: Colors.green))),
                      DataColumn(label: Text('الغياب', style: TextStyle(color: Colors.red))),
                      DataColumn(label: Text('الاستئذان', style: TextStyle(color: Colors.blue))),
                      DataColumn(label: Text('التأخير', style: TextStyle(color: Colors.orange))),
                      DataColumn(label: Text('تفاصيل')),
                    ],
                    rows: controller.reports.asMap().entries.map((entry) {
                      final index = entry.key;
                      final report = entry.value;

                      final rowColor = index.isEven ? AppColor.primaryColor.withOpacity(0.2) : Colors.white;

                      return DataRow(
                        color: WidgetStateProperty.all(rowColor),
                        cells: [
                          DataCell(Text(report['teacher_name'] ?? '')),
                          DataCell(Center(child: Text('${report['attendanceCount']}'))),
                          DataCell(Center(child: Text('${report['absenceCount']}'))),
                          DataCell(Center(child: Text('${report['permissionCount']}'))),
                          DataCell(Center(child: Text('${report['lateCount']}'))),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.arrow_forward, color: Colors.blue),
                              onPressed: () {
                                Get.toNamed(AppRoutes.teacherDetailsScreen, arguments: {
                                  'teacher_id': report['teacher_id'],
                                  'teacher_name': report['teacher_name'],
                                  'data': report,
                                });
                              },
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              }
            }),
          ],
        ),
      ),
    );
  }
}
