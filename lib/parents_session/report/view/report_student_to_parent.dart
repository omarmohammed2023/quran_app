import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';
import '../../../core/constant/color.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../daily_report/data/model/surahs.dart';
import '../../../daily_report/data/model/type_daily_report.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../controller/parent_report_controller.dart';

// ignore: must_be_immutable
class ReportStudentToParent extends StatelessWidget {
  ReportStudentToParentController controller = Get.put(ReportStudentToParentController());
  MyServices myServices = Get.find();

  ReportStudentToParent({super.key});

  @override
  Widget build(BuildContext context) {
    String studentsJson = myServices.sharedPreferences.getString('students') ?? "[]";
    List<dynamic> students = jsonDecode(studentsJson);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text(
          'ملخص  للحفظ والمراجعة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Dropdown لاختيار الطالب
              Obx(() {
                return CustomDropdown(
                  label: "اسم الطالب",
                  selectedItem: controller.selectedStudent.value.isEmpty ? null : controller.selectedStudent.value,
                  items: students.map((student) {
                    String studentId = student['student_id']?.toString() ?? '';
                    String studentName = student['student_name'] ?? 'غير معروف';

                    return DropdownMenuItem<String>(
                      value: studentId.isNotEmpty ? studentId : null,
                      child: Text(studentName),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      controller.selectedStudent.value = newValue;
                    }
                  },
                );
              }),

              const SizedBox(height: 10),

              // حقول التاريخ
              Row(
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(context, controller.dateReportForController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ من",
                          labelText: "التاريخ من",
                          icondata: Icons.calendar_today,
                          myController: controller.dateReportForController,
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
                        controller.selectDate(context, controller.dateReportToController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ إلى",
                          labelText: "التاريخ إلى",
                          icondata: Icons.calendar_today,
                          myController: controller.dateReportToController,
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

              // زر عرض التقرير
              ElevatedButton(
                onPressed: () {
                  controller.syncDataFromServer();
                },
                child: const Text("عرض التقرير"),
              ),

              const SizedBox(height: 20),

              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                } else if (controller.dailyReports.isEmpty) {
                  return const Center(child: Text("لا توجد تقارير ضمن الفترة المحددة."));
                } else {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: TableBorder(verticalInside: BorderSide(), horizontalInside: BorderSide()),
                      columns: const [
                        DataColumn(
                          label: Text('اليوم', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('التاريخ', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('النوع', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('بداية السورة - الآية',
                              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('نهاية السورة - الآية',
                              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('التقييم', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('ملاحظة', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                      ],
                      rows: List<DataRow>.generate(
                        controller.dailyReports.length,
                        (index) {
                          final report = controller.dailyReports[index];
                          Color stateColor;
                          switch (report.type) {
                            case '1': // حاضر
                              stateColor = Colors.blue;
                              break;
                            case '2': // غائب
                              stateColor = Colors.green;
                              break;
                            default: // نوع غير معروف
                              stateColor = Colors.grey;
                          }
                          return DataRow(
                            color: WidgetStateProperty.resolveWith<Color?>(
                              (Set<WidgetState> states) {
                                if (index % 2 == 0) {
                                  return AppColor.primaryColor.withOpacity(0.1);
                                }
                                return Colors.white;
                              },
                            ),
                            cells: [
                              DataCell(Text(
                                  formatDateWithNameDay(
                                    report.date,
                                  ),
                                  style: const TextStyle(fontWeight: FontWeight.bold))),
                              // التاريخ
                              DataCell(Text(report.date, style: const TextStyle(fontWeight: FontWeight.bold))),

                              // النوع
                              DataCell(
                                Text(
                                  controller.reportType
                                      .firstWhere(
                                        (type) => type.id == report.type,
                                        orElse: () => TypeDailyReportModel(id: "", type: "غير محدد"),
                                      )
                                      .type,
                                  style: TextStyle(fontWeight: FontWeight.bold, color: stateColor),
                                ),
                              ),

                              // بداية السورة - الآية
                              DataCell(Text(
                                '${DataQuran.surahs.firstWhere(
                                  (surah) => surah['id'].toString() == report.startSurahId,
                                  orElse: () => {"name": "غير معروفة"},
                                )['name']} - ${report.startAyah}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              )),

                              // نهاية السورة - الآية
                              DataCell(Text(
                                '${DataQuran.surahs.firstWhere(
                                  (surah) => surah['id'].toString() == report.endSurahId,
                                  orElse: () => {"name": "غير معروفة"},
                                )['name']} - ${report.endAyah}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              )),

                              DataCell(Text(
                                reportEvaluationText(report.evaluation),
                                style: const TextStyle(fontWeight: FontWeight.w400),
                              )),
                              DataCell(Text(
                                report.notes ?? "لا توجد ملاحظة",
                                style: const TextStyle(fontWeight: FontWeight.w400),
                              )),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                }
              }),
              const SizedBox(height: 20),
              Obx(() {
                if (controller.dailyReports.isEmpty) {
                  return const SizedBox.shrink();
                } else {
                  final summary = controller.getSummary(controller.dailyReports);

                  return Column(
                    children: [
                      const SizedBox(height: 20),

                      // الخلاصة
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ملخص:',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'الحفظ: من ${summary['memorization']['startSurah']} - ${summary['memorization']['startAyah']} '
                              'إلى ${summary['memorization']['endSurah']} - ${summary['memorization']['endAyah']}',
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'المراجعة: من ${summary['revision']['startSurah']} - ${summary['revision']['startAyah']} '
                              'إلى ${summary['revision']['endSurah']} - ${summary['revision']['endAyah']}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }
              }),
            ],
          ),
        ),
      ),
    );
  }

  String reportEvaluationText(String evaluation) {
    switch (evaluation) {
      case "1":
        return 'ضعيف';
      case "2":
        return 'مقبول';
      case '3':
        return 'جيد';
      case '4':
        return 'جيد جداً';
      case '5':
        return 'ممتاز';
      default:
        return 'غير محدد';
    }
  }
}
