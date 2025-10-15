import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/attendance_tech_controller.dart';

class TeacherAttendanceReportTab extends StatelessWidget {
  final TeacherAttendanceController controller = Get.find();

  TeacherAttendanceReportTab({super.key});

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
                        label: "مدرسين المدرسة",
                        selectedItem:
                            controller.selectedTeacherReport.value.isEmpty
                                ? null
                                : controller.selectedTeacherReport.value,
                        items: controller.teachers.map((teacher) {
                          return DropdownMenuItem<String>(
                            value: teacher.id,
                            child: Text(teacher.name),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          controller.selectedTeacherReport.value = newValue!;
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
                                  context, controller.dateFromController);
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
                    ElevatedButton(
                      onPressed: () {
                        String startDate = controller.dateFromController.text;
                        String endDate = controller.dateToController.text;
                        controller.getMonthlyAttendanceReport(
                            controller.selectedTeacherReport.value,
                            startDate,
                            endDate);
                      },
                      child: const Text("عرض التقرير"),
                    ),
                    const SizedBox(height: 10),
                    Obx(() {
                      if (controller.attendanceReport.isEmpty) {
                        return const Center(
                            child: Text("لا توجد بيانات للحضور."));
                      } else {
                        return SizedBox(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              border: const TableBorder(
                                  horizontalInside: BorderSide(),
                                  verticalInside: BorderSide()),
                              columns: const [
                                DataColumn(
                                  label: Text('اليوم',
                                      style: TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold)),
                                ),
                                DataColumn(
                                  label: Text('التاريخ',
                                      style: TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold)),
                                ),
                                DataColumn(
                                  label: Text('الحالة',
                                      style: TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold)),
                                ),
                                DataColumn(
                                  label: Text('ملاحظة',
                                      style: TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                              rows: controller.attendanceReport.map((record) {
                                Color stateColor;
                                switch (record['state']) {
                                  case '1':
                                    stateColor = Colors.green;
                                    break;
                                  case '2':
                                    stateColor = Colors.red;
                                    break;
                                  case '3':
                                    stateColor = Colors.orange;
                                    break;
                                  case '4':
                                    stateColor = Colors.blue;
                                    break;
                                  default:
                                    stateColor = Colors.grey;
                                }

                                return DataRow(cells: [
                                  DataCell(Text(
                                    formatDateWithNameDay(record['date']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )),
                                  DataCell(Text(record['date'],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold))),
                                  DataCell(Text(
                                      controller.getStateName(record['state']),
                                      style: TextStyle(
                                          color: stateColor,
                                          fontWeight: FontWeight.w700))),
                                  DataCell(Text(
                                      record['notes'] ?? "لا توجد ملاحظة")),
                                ]);
                              }).toList(),
                            ),
                          ),
                        );
                      }
                    }),
                    // const SizedBox(height: 300),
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
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text("الحضور",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '1').length}")
                        ],
                      ),
                      Column(
                        children: [
                          const Text("الغياب",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red)),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '2').length}")
                        ],
                      ),
                      Column(
                        children: [
                          const Text("متأخر",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange)),
                          Text(
                              "${controller.attendanceReport.where((record) => record['state'] == '3').length}")
                        ],
                      ),
                      Column(
                        children: [
                          const Text("مستأذن",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue)),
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
