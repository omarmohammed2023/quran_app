import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/core/constant/routes.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/month_report_controller.dart';

class MonthlyReportScreen extends StatelessWidget {
  final MonthlyReportController controller = Get.find();

  MonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const Text(
                'التقرير الشهري حسب الحلقة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              Obx(() {
                return CustomDropdown(
                  label: "اسم الحلقة",
                  selectedItem:
                      controller.attendanceSelectedSession.value.isEmpty
                          ? null
                          : controller.attendanceSelectedSession.value,
                  items: controller.sessions.map((stu) {
                    return DropdownMenuItem<String>(
                      value: stu.sessionId,
                      child: Text(stu.sessionName),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    controller.attendanceSelectedSession.value = newValue!;
                  },
                );
              }),

              const SizedBox(height: 10),

              Row(
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(
                            context, controller.attendanceFromController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ من",
                          labelText: "التاريخ من",
                          icondata: Icons.calendar_today,
                          myController: controller.attendanceFromController,
                          valid: (value) {
                            if (value!.isEmpty) {
                              return 'يرجى تحديد تاريخ البداية';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(
                            context, controller.attendanceToController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ إلى",
                          labelText: "التاريخ إلى",
                          icondata: Icons.calendar_today,
                          myController: controller.attendanceToController,
                          valid: (value) {
                            if (value!.isEmpty) {
                              return 'يرجى تحديد تاريخ النهاية';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: controller.generateMonthlyReport,
                      icon: const Icon(Icons.visibility, color: Colors.white),
                      label: const Text(
                        "عرض التقرير",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10), // إضافة مسافة بين الأزرار
                  Expanded(
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: controller.isLoading.value
                              ? null // تعطيل الزر أثناء التحميل
                              : () async {
                                  try {
                                    await controller
                                        .exportAttendanceReportToPdf();
                                  } catch (e) {
                                    print("خطأ أثناء التصدير: $e");
                                  } finally {
                                    if (Get.isDialogOpen ?? false) {
                                      Get.back();
                                    }
                                  }
                                },
                          icon: controller.isLoading.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.picture_as_pdf,
                                  color: Colors.white),
                          label: const Text(
                            "تصدير PDF",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.isLoading.value
                                ? Colors.grey
                                : AppColor.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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
                    child: Text(
                      "لا توجد تقارير لهذا الشهر.",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  );
                } else {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: TableBorder(
                        horizontalInside:
                            const BorderSide(color: Colors.grey, width: 1),
                        verticalInside:
                            const BorderSide(color: Colors.grey, width: 1),
                        top: const BorderSide(color: Colors.grey, width: 1),
                        bottom: const BorderSide(color: Colors.grey, width: 1),
                        left: const BorderSide(color: Colors.grey, width: 1),
                        right: const BorderSide(color: Colors.grey, width: 1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      columnSpacing: 20,
                      dataRowColor:
                          WidgetStateProperty.resolveWith<Color?>((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.orange.withOpacity(0.2);
                        }
                        return null;
                      }),
                      dividerThickness: 2,
                      columns: const [
                        DataColumn(
                          label: Text(
                            'الاسم',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'الحضور',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'الغياب',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.red),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'الاستئذان',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'التأخير',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.amber),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'تفاصيل',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      rows: controller.reports.asMap().entries.map((entry) {
                        final index = entry.key;
                        final report = entry.value;

                        // ألوان الصفوف بالتناوب
                        final rowColor = index.isEven
                            ? AppColor.primaryColor.withOpacity(0.3)
                            : Colors.white;

                        return DataRow(
                          color: WidgetStateProperty.all(rowColor),
                          cells: [
                            DataCell(Text(report['student_name'] ?? '')),
                            DataCell(Center(
                                child: Text('${report['attendanceCount']}'))),
                            DataCell(Center(
                                child: Text('${report['absenceCount']}'))),
                            DataCell(Center(
                                child: Text('${report['permissionCount']}'))),
                            DataCell(
                                Center(child: Text('${report['lateCount']}'))),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.arrow_forward,
                                    color: Colors.blue),
                                onPressed: () {
                                  // الانتقال إلى صفحة التفاصيل
                                  Get.toNamed(
                                    AppRoutes
                                        .studentDetailsScreen, // اسم المسار
                                    arguments: {
                                      "data": report,
                                      'student_id': report[
                                          'student_id'], // تمرير معرف الطالب
                                      'student_name': report['student_name'],
                                    },
                                  );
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
      ),
    );
  }
}
