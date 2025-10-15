import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../core/class/crud.dart';
import '../controller/attendance_tech_controller.dart';
import '../data/attendance_teach_data.dart';
import 'taps/attend_report_teacher.dart';
import 'taps/attendance_report_teacher_tab.dart';
import 'taps/edit_teacher_status_tab.dart';
import 'taps/teacher_preparation__tab.dart';

class TeacherAttendanceScreen extends StatelessWidget {
  final TeacherAttendanceController controller =
      Get.put(TeacherAttendanceController(TeacherAttendanceData(Crud())));

  TeacherAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة حضور المدرسين'),
          centerTitle: true,
          backgroundColor: AppColor.primaryColor,
          bottom: const TabBar(
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorColor: Color.fromARGB(255, 87, 49, 6),
            tabs: [
              Tab(
                child: Text(
                  "تحضير المدرسين",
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
                  "تعديل حالة المدرس",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "تقرير الحضور",
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "تقري جماعي",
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
            TeacherPreparationTab(),
            EditTeacherStatusTab(),
            TeacherAttendanceReportTab(),
            MonthlyTeacherReportScreen()
          ],
        ),
      ),
    );
  }
}
