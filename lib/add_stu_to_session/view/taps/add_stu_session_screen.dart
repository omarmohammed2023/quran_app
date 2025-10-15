import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/class/statusrequest.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/add_stu_session_controller.dart';
import '../../data/add_stu_session_data.dart';

class AddStudentSessionScreen extends StatelessWidget {
  AddStudentSessionScreen({super.key});
  final StudentSessionController controller =
      Get.put(StudentSessionController(StudentSessionData(Crud())));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: controller.formState,
        child: Container(
          padding: const EdgeInsets.all(15.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'خطوة 1 : اختر الحلقة والتاريخ',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey),
                ),
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Obx(() {
                          return CustomDropdown(
                            label: "اسم الحلقة",
                            selectedItem: controller.selectSession.value.isEmpty
                                ? null
                                : controller.selectSession.value,
                            items: controller.sessions
                                .map((session) => DropdownMenuItem<String>(
                                      value: session.sessionId,
                                      child: Text(session.sessionName),
                                    ))
                                .toList(),
                            onChanged: (newValue) {
                              controller.selectSession.value = newValue!;
                            },
                          );
                        }),
                        // الحلقة
                        SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => controller.selectDate(
                            context,
                            controller.dateController,
                          ),
                          child: AbsorbPointer(
                            child: CustomTextFormAuth(
                              hintText: "تاريخ الانضمام",
                              labelText: "تاريخ الانضمام",
                              icondata: Icons.calendar_today,
                              myController: controller.dateController,
                              valid: (value) {
                                if (value!.isEmpty) {
                                  return 'يرجى تحديد تاريخ الانضمام';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),

                        SizedBox(height: 10),
                        CustomTextFormAuth(
                          hintText: "ملاحظات",
                          labelText: "ملاحظات",
                          icondata: Icons.note,
                          myController: controller.notesController,
                          valid: (value) {
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // حقل اختيار التاريخ
                Text(
                  'خطوة 2: حدد الطلاب المراد إضافتهم',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SingleChildScrollView(
                      child: SizedBox(
                        height: 500,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("الطلاب الغير مضافين",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            // القائمة الأولى (الطلاب المتاحين)
                            Expanded(
                              child: SizedBox(
                                width: 350.w,
                                height: 300.h,
                                child: Obx(() {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: AppColor.primaryColor
                                          .withOpacity(0.7),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          spreadRadius: 2,
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ListView(
                                      children: controller.student
                                          .map((student) => CheckboxListTile(
                                                title:
                                                    Text(student.studentName),
                                                value: controller
                                                    .selectedStudents
                                                    .contains(student),
                                                onChanged: (bool? value) {
                                                  if (value == true) {
                                                    controller
                                                        .addSelectedStudent(
                                                            student);
                                                  } else {
                                                    controller
                                                        .removeSelectedStudent(
                                                            student);
                                                  }
                                                },
                                              ))
                                          .toList(),
                                    ),
                                  );
                                }),
                              ),
                            ),

                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      controller.moveSelectedStudentsToChosen();
                                    },
                                    icon: Icon(Icons.keyboard_arrow_down,
                                        color: AppColor.primaryColor2),
                                    iconSize: 40,
                                  ),
                                  SizedBox(width: 15.w),
                                  IconButton(
                                    onPressed: () {
                                      controller.moveAllStudentsToChosen();
                                    },
                                    icon: Icon(Icons.keyboard_double_arrow_down,
                                        color: AppColor.primaryColor),
                                    iconSize: 40,
                                  ),
                                  SizedBox(width: 15.w),
                                  IconButton(
                                    onPressed: () {
                                      controller.moveSelectedStudentsBack();
                                    },
                                    icon: Icon(Icons.keyboard_arrow_up,
                                        color: AppColor.primaryColor2),
                                    iconSize: 40,
                                  ),
                                  SizedBox(width: 15.w),
                                  IconButton(
                                    onPressed: () {
                                      controller.moveAllStudentsBack();
                                    },
                                    icon: Icon(Icons.keyboard_double_arrow_up,
                                        color: AppColor.primaryColor),
                                    iconSize: 40,
                                  ),
                                ],
                              ),
                            ),
                            Text("الطلاب المختارين",
                                style: TextStyle(fontWeight: FontWeight.bold)),

                            Expanded(
                              child: SizedBox(
                                width: 350.w,
                                height: 300.h,
                                child: Obx(() {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: AppColor.primaryColor2
                                          .withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          spreadRadius: 2,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ListView(
                                      children: controller.chosenStudents
                                          .map((student) => CheckboxListTile(
                                                title:
                                                    Text(student.studentName),
                                                value: controller
                                                    .selectedStudents
                                                    .contains(student),
                                                onChanged: (bool? value) {
                                                  if (value == true) {
                                                    controller
                                                        .addSelectedStudent(
                                                            student);
                                                  } else {
                                                    controller
                                                        .removeSelectedStudent(
                                                            student);
                                                  }
                                                },
                                              ))
                                          .toList(),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // أزرار الإضافة والإلغاء
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  height: 40,
                  child:
                      GetBuilder<StudentSessionController>(builder: (context) {
                    return controller.statusRequest == StatusRequest.loading
                        ? Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 12,
                              color: AppColor.primaryColor,
                            ),
                          )
                        : MaterialButton(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 80, vertical: 0),
                            textColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            color: AppColor.primaryColor2,
                            onPressed: () {
                              controller.addStudentSession();
                            },
                            child: Text(
                              "93".tr,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w900),
                            ),
                          );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
