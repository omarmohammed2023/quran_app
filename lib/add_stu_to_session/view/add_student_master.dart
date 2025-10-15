import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../core/class/crud.dart';
import '../../core/constant/routes.dart';
import '../controller/add_stu_session_controller.dart';
import '../data/add_stu_session_data.dart';
import 'taps/add_stu_session_screen.dart';
import 'taps/move_student.dart';

class StudentSessionScreen extends StatelessWidget {
  final StudentSessionController controller =
      Get.put(StudentSessionController(StudentSessionData(Crud())));

  StudentSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              onPressed: () {
                Get.toNamed(AppRoutes.viewStudentSessionScreen);
              },
              icon: Icon(
                Icons.grid_view,
                color: AppColor.primaryColor2,
              ),
            ),
          ],
          title: const Text('إدارة الحلقات'),
          centerTitle: true,
          backgroundColor: AppColor.primaryColor,
          bottom: const TabBar(
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorColor: Color.fromARGB(255, 87, 49, 6),
            tabs: [
              Tab(
                child: Text(
                  "اضافة الطلاب الى الحلقات",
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
                  "نقل الطلاب بين الحلقات",
                  style: TextStyle(
                    fontSize: 12,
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
          children: [AddStudentSessionScreen(), TransferStudentSessionScreen()],
        ),
      ),
    );
  }
}
