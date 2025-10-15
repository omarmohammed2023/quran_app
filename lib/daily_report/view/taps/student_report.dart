import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:system_quran/daily_report/data/model/evaluation.dart';

import '../../../core/constant/color.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/dailt_report_controller.dart';
import '../../data/model/surahs.dart';
import '../../data/model/type_daily_report.dart';

class StudentReportSummaryTab extends StatelessWidget {
  final StudentDailyReportController controller = Get.find();

  StudentReportSummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const Text(
                'ملخص تقارير الطلاب',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Obx(() {
                return CustomDropdown(
                  label: "اسم الحلقة",
                  selectedItem:
                      controller.selectSessionEndReport.value.isEmpty ? null : controller.selectSessionEndReport.value,
                  items: controller.sessions.map((stu) {
                    return DropdownMenuItem<String>(
                      value: stu.sessionId,
                      child: Text(stu.sessionName),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    controller.selectSessionEndReport.value = newValue!;
                    controller.selectedStudentsEndReport.value = '';
                    controller.getStudentsBySessionIdByEndReport(controller.selectSessionEndReport.value);
                  },
                );
              }),
              const SizedBox(height: 10),
              Obx(() {
                return CustomDropdown(
                  label: "طلاب الحلقة",
                  selectedItem: controller.selectedStudentsEndReport.value.isEmpty
                      ? null
                      : controller.selectedStudentsEndReport.value,
                  items: controller.selectedStudentsReport.map((stu) {
                    return DropdownMenuItem<String>(
                      value: stu.studentId,
                      child: Text(stu.studentName),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    controller.selectSelectedStudentsReport.value = "";
                    controller.selectedStudentsEndReport.value = newValue!;
                  },
                );
              }),
              const SizedBox(height: 10),
              Row(
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(context, controller.dateFromController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ من",
                          labelText: "التاريخ من",
                          icondata: Icons.calendar_today,
                          myController: controller.dateFromController,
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
                        controller.selectDate(context, controller.dateToController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ إلى",
                          labelText: "التاريخ إلى",
                          icondata: Icons.calendar_today,
                          myController: controller.dateToController,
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
              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    controller.getReportsBetweenDates();
                  },
                  icon: const Icon(Icons.bar_chart),
                  label: const Text("عرض التقرير"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade800,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // زر مشاركة وتصدير
              // في جزء الأزرار في واجهة المستخدم (بداخل Widget build)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.shareMemorizationReport(), // تغيير هنا
                      icon: Icon(FontAwesomeIcons.whatsapp),
                      label: const Text("مشاركة عبر الواتس"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Get.dialog(const Center(child: CircularProgressIndicator()));
                        await controller.generateMemorizationPdfReport(); // تغيير هنا
                        Get.back();
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("PDF"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 15),
              Obx(() {
                if (controller.dailyEndReports.isEmpty) {
                  return const Center(child: Text("لا توجد تقارير ضمن الفترة المحددة."));
                } else {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: const TableBorder(
                        horizontalInside: BorderSide(),
                        verticalInside: BorderSide(),
                        // top: BorderSide(),
                        // right: BorderSide()
                      ),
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
                        DataColumn(
                          label: Text('حذف', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                        ),
                      ],
                      rows: List<DataRow>.generate(
                        controller.dailyEndReports.length,
                        (index) {
                          final record = controller.dailyEndReports[index];
                          Color stateColor;
                          switch (record['type']) {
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
                                // تحديد لون الصف بالتناوب
                                if (index % 2 == 0) {
                                  return AppColor.primaryColor.withOpacity(0.1);
                                }
                                return Colors.white;
                              },
                            ),
                            cells: [
                              DataCell(Text(
                                formatDateWithNameDay(record['date']),
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              )),
                              // التاريخ
                              DataCell(Text(record['date'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold))),

                              // النوع
                              DataCell(
                                Text(
                                  controller.reportType
                                      .firstWhere(
                                        (type) => type.id == record['type'],
                                        orElse: () => TypeDailyReportModel(id: "", type: "غير محدد"),
                                      )
                                      .type,
                                  style: TextStyle(fontWeight: FontWeight.bold, color: stateColor),
                                ),
                              ),

                              // بداية السورة - الآية
                              DataCell(Text(
                                '${DataQuran.surahs.firstWhere((surah) => surah['id'] == record['start_surah_id'], orElse: () => {
                                      "name": "غير معروفة"
                                    })['name']} - ${record['start_ayah']}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              )),

                              // نهاية السورة - الآية
                              DataCell(Text(
                                '${DataQuran.surahs.firstWhere((surah) => surah['id'] == record['end_surah_id'], orElse: () => {
                                      "name": "غير معروفة"
                                    })['name']} - ${record['end_ayah']}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              )),

                              DataCell(Text(
                                  controller.evalReport
                                      .firstWhere(
                                        (eval) => eval.id == record['evaluation'].toString(),
                                        orElse: () => EvaluationReportModel(id: "0", value: "غير محدد"),
                                      )
                                      .value,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: controller.evaluationColors[record['evaluation']] ?? Colors.green))),
                              DataCell(Text(record['notes'] ?? "لا توجد ملاحظة",
                                  style: const TextStyle(fontWeight: FontWeight.w400))),
                              DataCell(IconButton(
                                icon: const Icon(
                                  Icons.delete_forever,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  controller.deleteStudent(record['student_id'].toString(), record['date'].toString(),
                                      record['type'].toString());
                                },
                              )),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                }
              }),
              Obx(() {
                final percent = controller.calculateStudentEvaluationPercent();
                final summary = controller.getStudentEvaluationSummary();

                return Column(
                  children: [
                    Text("التقييم الكلي: ${percent.toStringAsFixed(1)} %",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                    Text("التقدير: $summary",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                    const SizedBox(height: 10),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
