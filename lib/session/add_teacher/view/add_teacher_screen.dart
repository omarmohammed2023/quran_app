import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/constant/color.dart';

import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../controller/add_teacher_controller.dart';
import '../data/add_teacher_data.dart';

class SessionTeacherScreen extends StatelessWidget {
  SessionTeacherScreen({super.key});
  final SessionTeacherController controller =
      Get.put(SessionTeacherController(SessionTeacherData(Crud())));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة ربط المدرسين بالحلقات'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            Form(
              key: controller.formState,
              child: Column(
                children: [
                  const Text(
                    'نموذج إضافة مدرس إلى حلقة',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  Obx(() {
                    return CustomDropdown(
                      label: "اسم المدرس",
                      selectedItem: controller.selectTeacher.value.isEmpty
                          ? null
                          : controller.selectTeacher.value,
                      items: controller.teachers
                          .map((teacher) => DropdownMenuItem<String>(
                                value: teacher.id,
                                child: Text(teacher.name),
                              ))
                          .toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          controller.selectTeacher.value = newValue;
                        }
                      },
                    );
                  }),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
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
                            return 'يرجى إدخال تاريخ الربط';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        height: 40,
                        child: MaterialButton(
                          textColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          color: const Color.fromARGB(255, 53, 226, 30),
                          onPressed: () {
                            controller.clearControllers();
                          },
                          child: const Text(
                            "جديد",
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                      SizedBox(width: 20.w),
                      Container(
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
                          onPressed: () {
                            controller.addSessionTeacher();
                          },
                          child: const Text(
                            "إضافة",
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Transform.translate(
              offset: const Offset(0, 4),
              child: const Text(
                'المدرسون المرتبطون بالحلقات',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.black,
                  decorationThickness: 1,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              if (controller.sessionsTeachers.isEmpty) {
                return const Center(
                  child: Text(
                    "لا توجد ارتباطات.",
                    style: TextStyle(fontSize: 18, color: Colors.red),
                  ),
                );
              } else {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    border: TableBorder(
                      horizontalInside: BorderSide(color: Colors.grey.shade300),
                      verticalInside: BorderSide(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.grey,
                          spreadRadius: 9,
                          blurRadius: 9,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    columns: const [
                      DataColumn(
                          label: Text('رقم ',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey))),
                      DataColumn(
                          label: Text('اسم المدرس',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('اسم الحلقة',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('تاريخ الانضمام',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(
                          label: Text('حذف',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: controller.sessionsTeachers
                        .asMap()
                        .entries
                        .map((entry) {
                      int index = entry.key;
                      var data = entry.value;
                      return DataRow(cells: [
                        DataCell(
                            Text((index + 1).toString(), style: TextStyle())),
                        DataCell(Text(
                            controller.teachers
                                    .any((teach) => teach.id == data.teacherId)
                                ? controller.teachers
                                    .firstWhere(
                                        (teach) => teach.id == data.teacherId)
                                    .name
                                : 'غير معروف',
                            style: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold))),
                        DataCell(Text(
                            controller.sessions
                                .firstWhere(
                                  (sess) => sess.sessionId == data.sessionId,
                                )
                                .sessionName,
                            style: const TextStyle(
                                color: Colors.blueGrey,
                                fontWeight: FontWeight.bold))),
                        DataCell(Text(data.dateAdded.toString().split(' ')[0],
                            style: const TextStyle(color: Colors.grey))),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              controller
                                  .deleteSessionTeacher(data.sessionTeacherId);
                            },
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                );
              }
            }),
          ],
        ),
      ),
    );
  }
}
