import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';

import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/attendance_controller.dart';

class EditStudentStatusTab extends StatelessWidget {
  final StudentAttendanceController controller = Get.find();

  EditStudentStatusTab({super.key});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            child: Text(
              "تعديل حالة الطالب",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          Obx(() {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              child: CustomDropdown(
                label: "اسم الحلقة",
                selectedItem: controller.selectSessionEdit.value.isEmpty
                    ? null
                    : controller.selectSessionEdit.value,
                items: controller.sessions.map((session) {
                  return DropdownMenuItem<String>(
                    value: session.sessionId,
                    child: Text(session.sessionName),
                  );
                }).toList(),
                onChanged: (newValue) {
                  controller.selectSessionEdit.value = newValue!;
                  controller.filterStudentsBySessionAndDate(
                    newValue,
                    controller.dateControllerEdit.text,
                  );
                },
              ),
            );
          }),
          GestureDetector(
            onTap: () {
              controller.selectDateEdit(
                Get.context!,
                controller.dateControllerEdit,
              );
              // controller.filterStudentsBySessionAndDate(
              //   controller.selectSessionEdit.value,
              //   controller.dateControllerEdit.text,
              // );
            },
            child: AbsorbPointer(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                child: CustomTextFormAuth(
                  hintText: "تاريخ التعديل",
                  labelText: "تاريخ التعديل",
                  icondata: Icons.calendar_today,
                  myController: controller.dateControllerEdit,
                  onChange: (k) {
                    print("object");
                  },
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى تحديد تاريخ التعديل';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ),
          Obx(() {
            if (controller.editAttendances.isEmpty) {
              return const Center(child: Text("لا توجد بيانات للطلاب."));
            } else {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DataTable(
                    columnSpacing: 12,
                    horizontalMargin: 20,
                    border: TableBorder(
                      right: BorderSide(color: AppColor.grey, width: 1.5),
                      left: BorderSide(color: AppColor.grey, width: 1.5),
                      bottom: BorderSide(color: AppColor.grey, width: 1.5),
                      top: BorderSide(color: AppColor.grey, width: 1.5),
                      horizontalInside:
                          BorderSide(color: AppColor.grey, width: 1.5),
                      verticalInside:
                          BorderSide(color: AppColor.grey, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    columns: [
                      DataColumn(
                        label: Text(
                          '#',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'اسم الطالب',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'تحضير',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'ملاحظات',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor),
                        ),
                      ),
                    ],
                    rows: List<DataRow>.generate(
                      controller.editAttendances.length,
                      (index) {
                        var studentSession = controller.editAttendances[index];

                        TextEditingController notesController =
                            TextEditingController(text: studentSession.notes);
                        var student = controller.students.firstWhereOrNull(
                            (stu) => stu.studentId == studentSession.studentId);
                        return DataRow(
                          color: WidgetStateProperty.resolveWith<Color?>(
                            (Set<WidgetState> states) {
                              return index % 2 == 0
                                  ? AppColor.primaryColor.withOpacity(0.3)
                                  : Colors.white;
                            },
                          ),
                          cells: [
                            DataCell(
                              Text(
                                "${(index + 1).toString()}  ",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            DataCell(Text(
                              student?.studentName ?? 'غير معروف',
                            )),
                            DataCell(
                              Obx(() {
                                String? currentState =
                                    controller.studentStates2[
                                            studentSession.studentId] ??
                                        studentSession.state;
                                return DropdownButton<String>(
                                    value: currentState.isEmpty
                                        ? null
                                        : currentState,
                                    items: controller.states.map((state) {
                                      return DropdownMenuItem<String>(
                                        value: state.id,
                                        child: Text(state.state),
                                      );
                                    }).toList(),
                                    onChanged: (newValue) {
                                      if (newValue != null) {
                                        controller.studentStates2[studentSession
                                            .studentId] = newValue;
                                        controller
                                            .update(); // تأكيد تحديث الحالة بعد الاختيار
                                      }
                                    });
                              }),
                            ),
                            DataCell(
                              TextFormField(
                                // initialValue: studentSession.notes,
                                controller: notesController,
                                decoration: InputDecoration(
                                  hintText: 'أدخل ملاحظات',
                                  border: InputBorder.none,
                                  hintStyle:
                                      TextStyle(color: Colors.grey.shade400),
                                ),
                                onChanged: (value) {
                                  controller.studentNotes2[
                                      studentSession.studentId] = value;
                                  controller.update();
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            }
          }),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: const Color.fromARGB(255, 33, 248, 26),
              borderRadius: BorderRadius.circular(25),
              child: InkWell(
                borderRadius: BorderRadius.circular(25),
                onTap: () {
                  controller.editAttendance();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.mode_edit_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "تعديل الحضور".tr,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
