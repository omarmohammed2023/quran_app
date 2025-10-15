import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/class/crud.dart';
import '../../../core/class/statusrequest.dart';
import '../../../core/constant/color.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../controller/add_stu_session_controller.dart';
import '../../data/add_stu_session_data.dart';

class TransferStudentSessionScreen extends StatelessWidget {
  TransferStudentSessionScreen({super.key});
  final StudentSessionController controller =
      Get.put(StudentSessionController(StudentSessionData(Crud())));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(15.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'نقل الطلاب من حلقة إلى أخرى',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10.h),

              // قائمة اختيار الحلقة الأصلية
              Obx(() {
                return CustomDropdown(
                  label: "الحلقة القديمة",
                  selectedItem: controller.selectOldSession.value.isEmpty
                      ? null
                      : controller.selectOldSession.value,
                  items: controller.sessions
                      .map((session) => DropdownMenuItem<String>(
                            value: session.sessionId,
                            child: Text(session.sessionName),
                          ))
                      .toList(),
                  onChanged: (newValue) {
                    controller.selectOldSession.value = newValue!;
                    controller.fetchStudentsBySession(newValue); // جلب الطلاب
                  },
                );
              }),
              const SizedBox(height: 10),

              // قائمة اختيار الحلقة الهدف
              Obx(() {
                return CustomDropdown(
                  label: "الحلقة الجديدة",
                  selectedItem: controller.selectNewSession.value.isEmpty
                      ? null
                      : controller.selectNewSession.value,
                  items: controller.sessions
                      .map((session) => DropdownMenuItem<String>(
                            value: session.sessionId,
                            child: Text(session.sessionName),
                          ))
                      .toList(),
                  onChanged: (newValue) {
                    controller.selectNewSession.value = newValue!;
                  },
                );
              }),
              const SizedBox(height: 10),

              // عرض الطلاب المرتبطين بالحلقة الأصلية
              Obx(() {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الطلاب في الحلقة القديمة',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      height: 200.h,
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColor.primaryColor),
                      ),
                      child: ListView(
                        children: controller.studentsBySession
                            .map((student) => CheckboxListTile(
                                  title: Text(student.studentName),
                                  value: controller.selectedStudentsMoving
                                      .contains(student),
                                  onChanged: (bool? value) {
                                    controller
                                        .addSelectedStudentMoving(student);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                );
              }),
              SizedBox(height: 20.h),

              // زر نقل الطلاب
              GetBuilder<StudentSessionController>(builder: (context) {
                return controller.statusRequest2 == StatusRequest.loading
                    ? Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 12,
                          color: AppColor.primaryColor,
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        height: 40,
                        child: MaterialButton(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 80, vertical: 0),
                          textColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          color: AppColor.primaryColor2,
                          onPressed: () async {
                            controller.transferStudents();
                          },
                          child: const Text(
                            "نقل الطلاب",
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ),
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
