import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../attendance/data/model/attendance_model.dart';
import '../../../core/constant/color.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../daily_report/data/model/daily_report.dart';
import '../../../daily_report/data/model/surahs.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../controller/parent_dashboard_controller.dart';

class ParentDashboardScreen extends StatelessWidget {
  final ParentDashboardController controller = Get.put(ParentDashboardController());
  final RxBool showLastFiveAttendance = false.obs;
  final RxBool showLastFiveReports = false.obs;
  ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String studentsJson = controller.myServices.sharedPreferences.getString('students') ?? "[]";
    List<dynamic> students = jsonDecode(studentsJson);

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة متابعة الأبناء'),
        backgroundColor: AppColor.primaryColor,
      ),
      body: Obx(() {
        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اختيار الطالب
              CustomDropdown(
                label: "اسم الطالب",
                selectedItem: controller.selectedStudent.value.isEmpty ? null : controller.selectedStudent.value,
                items: students.map((student) {
                  return DropdownMenuItem<String>(
                    value: student['student_id'].toString(),
                    child: Text(student['student_name'] ?? 'غير معروف'),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    controller.loadStudentData(newValue);
                  }
                },
              ),
              SizedBox(height: 10.h),

              // اختيار التاريخ
              GestureDetector(
                onTap: () => controller.selectDate(context),
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "تاريخ اليوم",
                    labelText: "تاريخ اليوم",
                    icondata: Icons.calendar_today,
                    myController: controller.dateController,
                    valid: (value) => null,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              if (controller.isLoading.value) ...[
                const Center(child: CircularProgressIndicator())
              ] else if (controller.selectedStudent.value.isNotEmpty) ...[
                _buildTodayAttendanceStatus(),
                SizedBox(height: 20.h),
                _buildTodayReport(),
                SizedBox(height: 20.h),
                _buildLastFiveAttendance(),
                SizedBox(height: 20.h),
                _buildLastFiveReports(),
              ] else
                Center(child: Text('الرجاء اختيار طالب لعرض البيانات')),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTodayAttendanceStatus() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'حالة الحضور اليومي',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColor.primaryColor,
              ),
            ),
            SizedBox(height: 10.h),
            Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          'حالة الطالب ليوم ${formatDateWithNameDay(controller.selectedDate.value)}',
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                        Chip(
                          label: Text(
                            controller.getAttendanceStatus(controller.todayAttendanceStatus.value),
                            style: TextStyle(fontSize: 14.sp, color: Colors.white),
                          ),
                          backgroundColor: _getStatusColor(controller.todayAttendanceStatus.value),
                        ),
                      ],
                    ),
                    if (controller.todayAttendanceNotes.value.isNotEmpty) ...[
                      Row(
                        children: [
                          SizedBox(width: 20),
                          Text(
                            'ملاحظة: ',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 248, 55, 7),
                            ),
                          ),
                          Text(
                            controller.todayAttendanceNotes.value,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 7, 120, 248),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayReport() {
    return Obx(() => Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تقرير اليوم',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor,
                  ),
                ),
                SizedBox(height: 10.h),
                if (controller.todayReport.isEmpty)
                  Text('لا يوجد تقرير لهذا اليوم', style: TextStyle(fontSize: 14.sp))
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ...controller.todayReport.map((report) => _buildReportItemUp(report)),
                    ],
                  )
              ],
            ),
          ),
        ));
  }

  Widget _buildLastFiveAttendance() {
    return Obx(() => Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'آخر 5 أيام حضور',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primaryColor,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        showLastFiveAttendance.value ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 24.w,
                      ),
                      onPressed: () => showLastFiveAttendance.toggle(),
                    ),
                  ],
                ),
                if (showLastFiveAttendance.value) ...[
                  SizedBox(height: 10.h),
                  if (controller.lastFiveAttendance.isEmpty)
                    Text('لا يوجد بيانات حضور', style: TextStyle(fontSize: 14.sp))
                  else
                    Column(
                      children: List.generate(
                        5,
                        (index) {
                          if (index < controller.lastFiveAttendance.length) {
                            return _buildAttendanceItem(controller.lastFiveAttendance[index]);
                          } else {
                            return _buildEmptyAttendanceItem(index);
                          }
                        },
                      ),
                    ),
                ],
              ],
            ),
          ),
        ));
  }

  Widget _buildLastFiveReports() {
    return Obx(() => Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'آخر 5 تقارير',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primaryColor,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        showLastFiveReports.value ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 24.w,
                      ),
                      onPressed: () => showLastFiveReports.toggle(),
                    ),
                  ],
                ),
                if (showLastFiveReports.value) ...[
                  SizedBox(height: 10.h),
                  if (controller.lastFiveReports.isEmpty)
                    Text('لا يوجد تقارير لهذا اليوم', style: TextStyle(fontSize: 14.sp))
                  else
                    ...controller.lastFiveReports.map((report) => _buildReportItem(report)),
                ],
              ],
            ),
          ),
        ));
  }

  Widget _buildEmptyAttendanceItem(int index) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.hourglass_empty, size: 24.w, color: Colors.grey),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'بيانات الحضور غير متوفرة',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey,
              ),
            ),
          ),
          Chip(
            label: Text('غير معروف'),
            backgroundColor: Colors.grey.withOpacity(0.2),
          ),
        ],
      ),
    );
  }

  Widget _buildReportItemUp(DailyReportModel report) {
    return Container(
      decoration: BoxDecoration(
          border: Border.all(
              color:
                  report.type == "1" ? const Color.fromARGB(255, 85, 156, 3) : const Color.fromARGB(255, 5, 100, 179)),
          borderRadius: BorderRadius.circular(20)),
      padding: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.type == '1' ? 'تقرير الحفظ' : 'تقرير المراجعة',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: report.type == '1' ? Colors.green : Colors.blue,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'من ${_getSurahName(report.startSurahId)} الآية ${report.startAyah}',
            style: TextStyle(fontSize: 14.sp),
          ),
          Text(
            'إلى ${_getSurahName(report.endSurahId)} الآية ${report.endAyah}',
            style: TextStyle(fontSize: 14.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            'مقدار التسميع:',
            style: TextStyle(fontSize: 12.sp, color: Colors.teal),
          ),
          SizedBox(height: 4.h),
          Text(
            controller.calculateMemorizationAmountFromReport(report),
            style: TextStyle(fontSize: 12.sp, color: Colors.teal),
          ),
          SizedBox(height: 4.h),
          Text(
            "التقييم :${controller.reportEvaluationText(report.evaluation)}",
            style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp, color: const Color.fromARGB(255, 182, 104, 2)),
          ),
          SizedBox(height: 4.h),
          Text(
            'التاريخ: ${report.date}',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey),
          ),
          if (report.notes != null && report.notes!.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              'ملاحظات: ${report.notes}',
              style: TextStyle(fontSize: 12.sp, color: Colors.orange),
            ),
          ],
          Divider(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildAttendanceItem(AttendanceModel attendance) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(
            _getAttendanceIcon(attendance.state),
            color: _getAttendanceColor(attendance.state),
            size: 24.w,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDateWithNameDay(attendance.dateDay),
                  style: TextStyle(fontSize: 14.sp),
                ),
                Text(
                  attendance.dateDay,
                  style: TextStyle(fontSize: 12.sp, color: AppColor.black, fontWeight: FontWeight.bold),
                ),
                if (attendance.notes.isNotEmpty)
                  Text(
                    attendance.notes,
                    style: TextStyle(fontSize: 12.sp, color: AppColor.grey),
                  ),
              ],
            ),
          ),
          Chip(
            label: Text(
              controller.getAttendanceStatus(attendance.state),
              style: TextStyle(fontSize: 12.sp),
            ),
            backgroundColor: _getAttendanceColor(attendance.state).withOpacity(0.2),
          ),
        ],
      ),
    );
  }

  Widget _buildReportItem(DailyReportModel report) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.type == '1' ? 'تقرير الحفظ' : 'تقرير المراجعة',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: report.type == '1' ? Colors.green : Colors.blue,
            ),
          ),
          SizedBox(height: 6.h),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 17.sp,
                color: Colors.black87, // لون النص الأساسي
              ),
              children: [
                TextSpan(text: 'من '),
                TextSpan(
                  text: _getSurahName(report.startSurahId),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor, // لون السورة
                  ),
                ),
                TextSpan(text: ' الآية '),
                TextSpan(
                  text: report.startAyah,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red, // لون بارز للأرقام
                    fontSize: 17.sp, // حجم أكبر قليلاً
                  ),
                ),
                TextSpan(text: ' إلى '),
                TextSpan(
                  text: _getSurahName(report.endSurahId),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor, // لون السورة
                  ),
                ),
                TextSpan(text: ' الآية '),
                TextSpan(
                  text: report.endAyah,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red, // لون بارز للأرقام
                    fontSize: 17, // حجم أكبر قليلاً
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                'مقدار التسميع: ${controller.calculateMemorizationAmountFromReport(report)}',
                style: TextStyle(fontSize: 12.sp, color: Colors.teal),
              ),
              Text(
                'التقييم: ${controller.reportEvaluationText(report.evaluation)}',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 12.sp, color: const Color.fromARGB(255, 247, 134, 6)),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'التاريخ: ${report.date}',
            style: TextStyle(fontSize: 12.sp, color: Colors.black),
          ),
          if (report.notes != null && report.notes!.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              'ملاحظات: ${report.notes}',
              style: TextStyle(fontSize: 12.sp, color: Colors.orange),
            ),
          ],
          Divider(height: 16.h),
        ],
      ),
    );
  }

  String _getSurahName(String? surahId) {
    return DataQuran.surahs.firstWhere(
      (s) => s['id'].toString() == surahId,
      orElse: () => {'name': 'غير معروفة'},
    )['name'] as String;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case '1':
        return Colors.green;
      case '2':
        return Colors.red;
      case '3':
        return Colors.orange;
      case '4':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getAttendanceIcon(String state) {
    switch (state) {
      case '1':
        return Icons.check;
      case '2':
        return Icons.close;
      case '3':
        return Icons.access_time;
      case '4':
        return Icons.exit_to_app;
      default:
        return Icons.help_outline;
    }
  }

  Color _getAttendanceColor(String state) {
    switch (state) {
      case '1':
        return Colors.green;
      case '2':
        return Colors.red;
      case '3':
        return Colors.orange;
      case '4':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
