import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../core/constant/color.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/attendance_controller.dart';

class AttendanceReportTab extends StatelessWidget {
  final StudentAttendanceController controller = Get.find();

  AttendanceReportTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Center(
                      child: Text(
                        "تقرير الحضور",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Obx(() {
                      return CustomDropdown(
                        label: "اسم الحلقة",
                        selectedItem:
                            controller.selectSessionReport.value.isEmpty
                                ? null
                                : controller.selectSessionReport.value,
                        items: controller.sessions.map((stu) {
                          return DropdownMenuItem<String>(
                            value: stu.sessionId,
                            child: Text(stu.sessionName),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          controller.selectSessionReport.value = newValue!;
                          controller.selectSelectedStudentsReport.value = '';
                          controller.getStudentsBySessionId(
                              controller.selectSessionReport.value);
                        },
                      );
                    }),
                    const SizedBox(height: 10),
                    Obx(() {
                      return CustomDropdown(
                        label: "طلاب الحلقة",
                        selectedItem: controller
                                .selectSelectedStudentsReport.value.isEmpty
                            ? null
                            : controller.selectSelectedStudentsReport.value,
                        items: controller.selectedStudentsReport.map((stu) {
                          return DropdownMenuItem<String>(
                            value: stu.studentId,
                            child: Text(stu.studentName),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          controller.selectSelectedStudentsReport.value =
                              newValue!;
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
                                  context, controller.dateForController);
                            },
                            child: AbsorbPointer(
                              child: CustomTextFormAuth(
                                hintText: "التاريخ من",
                                labelText: "التاريخ من",
                                icondata: Icons.calendar_today,
                                myController: controller.dateForController,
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
                                  context, controller.dateToController);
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
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          controller.getMonthlyAttendanceReport();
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => controller.shareReport(),
                            icon: Icon(FontAwesomeIcons.whatsapp),
                            label: const Text("مشاركةعبر الواتس"),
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
                              Get.dialog(const Center(
                                  child: CircularProgressIndicator()));
                              await controller.generatePdfReport();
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Obx(() {
                      if (controller.attendanceReport.isEmpty) {
                        return const Center(
                            child: Text("لا توجد بيانات للحضور."));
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
                            columns: const <DataColumn>[
                              DataColumn(
                                label: Text(
                                  'اليوم',
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'التاريخ',
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'الحالة',
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'ملاحظة',
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'حذف',
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                            rows: controller.attendanceReport
                                .asMap()
                                .entries
                                .map((entry) {
                              int index = entry.key;
                              var record = entry.value;

                              // تحديد لون الحالة
                              Color stateColor;
                              switch (record['state']) {
                                case '1': // حاضر
                                  stateColor = Colors.green;
                                  break;
                                case '2': // غائب
                                  stateColor = Colors.red;
                                  break;
                                case '3': // متأخر
                                  stateColor = Colors.orange;
                                  break;
                                case '4': // مستأذن
                                  stateColor = Colors.blue;
                                  break;
                                default:
                                  stateColor = Colors.grey;
                              }

                              return DataRow(
                                color: WidgetStateProperty.resolveWith<Color?>(
                                    (Set<WidgetState> states) {
                                  // تلوين الصفوف بالتناوب
                                  if (index % 2 == 0) {
                                    return AppColor.primaryColor
                                        .withOpacity(0.1);
                                  }
                                  return Colors.white;
                                }),
                                cells: [
                                  DataCell(Text(
                                    formatDateWithNameDay(record['date']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )),
                                  DataCell(Text(
                                    record['date'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )),
                                  DataCell(Text(
                                    controller.getStateName(record['state']),
                                    style: TextStyle(
                                        color: stateColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16),
                                  )),
                                  DataCell(Text(
                                      record['notes'] ?? "لا توجد ملاحظة")),
                                  DataCell(IconButton(
                                    icon: const Icon(
                                      Icons.delete_forever,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      controller.deleteAttendance(
                                          record['student_id'].toString(),
                                          record['date'].toString());
                                    },
                                  )),
                                ],
                              );
                            }).toList(),
                          ),
                        );
                      }
                    }),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Obx(() {
              return Container(
                decoration: BoxDecoration(
                    border: Border.all(),
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                height: 80,

                // padding: const EdgeInsets.all(16.0),
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text(
                            "الحضور",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '1').length}")
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            "الغياب",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red),
                          ),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '2').length}")
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            "متأخر",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange),
                          ),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '3').length}")
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            "مستأذن",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue),
                          ),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '4').length}")
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
