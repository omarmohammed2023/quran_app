import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constant/color.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../controller/attend_stu_controller.dart';

class ParentAttendanceReport extends StatelessWidget {
  final ParentReportAttendanceController controller =
      Get.put(ParentReportAttendanceController());

  ParentAttendanceReport({super.key});

  @override
  Widget build(BuildContext context) {
    // تحميل بيانات الطلاب من SharedPreferences
    String studentsJson =
        controller.myServices.sharedPreferences.getString('students') ?? "[]";
    List<dynamic> students = jsonDecode(studentsJson);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقرير حضور الأبناء'),
        backgroundColor: AppColor.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: ListView(
          children: [
            // اختيار اسم الطالب
            Obx(() {
              return CustomDropdown(
                label: "اسم الطالب",
                selectedItem: controller.selectedStudent.value.isEmpty
                    ? null
                    : controller.selectedStudent.value,
                items: students.map((student) {
                  // التحقق من أن student_id و name ليست null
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

            Row(
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: () {
                      controller.selectDate(
                          context, controller.fromDateController);
                    },
                    child: AbsorbPointer(
                      child: CustomTextFormAuth(
                        hintText: "التاريخ من",
                        labelText: "التاريخ من",
                        icondata: Icons.calendar_today,
                        myController: controller.fromDateController,
                        valid: (value) {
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
                          context, controller.toDateController);
                    },
                    child: AbsorbPointer(
                      child: CustomTextFormAuth(
                        hintText: "التاريخ إلى",
                        labelText: "التاريخ إلى",
                        icondata: Icons.calendar_today,
                        myController: controller.toDateController,
                        valid: (value) {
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
              onPressed: () async {
                String studentId = controller.selectedStudent.value;
                String startDate = controller.fromDateController.text;
                String endDate = controller.toDateController.text;

                if (studentId.isNotEmpty &&
                    startDate.isNotEmpty &&
                    endDate.isNotEmpty) {
                  await controller.getAttendanceReportStudent(
                      studentId, startDate, endDate);
                } else {
                  Get.snackbar('خطأ', 'الرجاء اختيار الطالب والتواريخ');
                }
              },
              child: const Text("عرض التقرير"),
            ),
            const SizedBox(height: 10),

            // عرض تقرير الحضور
            Obx(() {
              if (controller.attendanceReport.isEmpty) {
                return controller.isLoading.value == true
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : const Center(child: Text("لا توجد بيانات للحضور."));
              } else {
                return Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        border: TableBorder(
                          horizontalInside:
                              BorderSide(color: AppColor.grey, width: 1.5),
                          verticalInside:
                              BorderSide(color: AppColor.grey, width: 1.5),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.background,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        columns: [
                          DataColumn(
                            label: Text(
                              'اليوم',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'التاريخ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الحالة',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'ملاحظة',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                        ],
                        rows: controller.attendanceReport
                            .asMap()
                            .entries
                            .map((entry) {
                          int index = entry.key;
                          var record = entry.value;

                          var style = TextStyle(
                              color: AppColor.black,
                              fontWeight: FontWeight.w500);

                          return DataRow(
                            color: WidgetStateProperty.resolveWith<Color?>(
                                (Set<WidgetState> states) {
                              if (index % 2 == 0) {
                                return AppColor.primaryColor.withOpacity(0.1);
                              }
                              return null;
                            }),
                            cells: [
                              DataCell(Text(
                                  formatDateWithNameDay(record.dateDay),
                                  style: style)),
                              DataCell(Text(record.dateDay, style: style)),
                              DataCell(Text(
                                controller.getStateName(record.state),
                                style: style.copyWith(
                                    color: record.state == "1"
                                        ? Colors.green
                                        : record.state == "2"
                                            ? Colors.red
                                            : record.state == "3"
                                                ? const Color.fromARGB(
                                                    255, 216, 144, 37)
                                                : Colors.blue,
                                    fontWeight: FontWeight.bold),
                              )),
                              DataCell(Text(record.notes, style: style)),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              }
            }),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(),
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            height: 80.h, // ضبط الارتفاع حسب الحاجة
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // الحضور
                  Column(
                    children: [
                      Text(
                        "الحضور",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        "${controller.attendanceReport.where((record) => record.state == "1").length}",
                        style: TextStyle(
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                  // الغياب
                  Column(
                    children: [
                      Text(
                        "الغياب",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      Text(
                        "${controller.attendanceReport.where((record) => record.state == '2').length}",
                        style: TextStyle(
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                  // التأخير
                  Column(
                    children: [
                      Text(
                        "متأخر",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      Text(
                        "${controller.attendanceReport.where((record) => record.state == '3').length}",
                        style: TextStyle(
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                  // الاستئذان
                  Column(
                    children: [
                      Text(
                        "مستأذن",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Text(
                        "${controller.attendanceReport.where((record) => record.state == '4').length}",
                        style: TextStyle(
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
