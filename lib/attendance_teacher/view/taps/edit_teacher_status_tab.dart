import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/attendance_tech_controller.dart';

class EditTeacherStatusTab extends StatelessWidget {
  final TeacherAttendanceController controller = Get.find();

  EditTeacherStatusTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          Text("تعديل حالة المدرس",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          GestureDetector(
            onTap: () {
              controller.selectDate(
                  Get.context!, controller.dateControllerEdit);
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
          IconButton(
            color: AppColor.primaryColor.withOpacity(0.5),
            onPressed: () {
              controller.getTeacherByDateDay(
                  controller.dateControllerEdit.value.text);
            },
            icon: Icon(Icons.search, size: 40, color: AppColor.primaryColor),
          ),
          const SizedBox(height: 10),
          Obx(() {
            if (controller.editAttendances.isEmpty) {
              return const Center(child: Text("لا توجد بيانات للمدرسين."));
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
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'اسم المدرس',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'تحضير',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'ملاحظات',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                        ],
                        rows: List<DataRow>.generate(
                          controller.editAttendances.length,
                          (index) {
                            var teacherSession =
                                controller.editAttendances[index];

                            // تخصيص المحرر للملاحظات
                            TextEditingController notesController =
                                TextEditingController(
                                    text: teacherSession.notes);

                            return DataRow(
                              color: WidgetStateProperty.resolveWith<Color?>(
                                (Set<WidgetState> states) {
                                  return index % 2 == 0
                                      ? AppColor.primaryColor.withOpacity(
                                          0.3) // لون الصفوف الزوجية
                                      : Colors.white; // لون الصفوف الفردية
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
                                  controller.teachers
                                      .firstWhere((t) =>
                                          t.id == teacherSession.teacherId)
                                      .name, // اسم المدرس
                                )),
                                DataCell(
                                  Obx(() {
                                    String? currentState =
                                        controller.teacherStates2[
                                                teacherSession.teacherId] ??
                                            teacherSession.state;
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
                                          controller.teacherStates2[
                                                  teacherSession.teacherId] =
                                              newValue;
                                          controller
                                              .update(); // تأكيد التحديث بعد الاختيار
                                        }
                                      },
                                    );
                                  }),
                                ),
                                DataCell(
                                  TextFormField(
                                    controller: notesController,
                                    decoration: InputDecoration(
                                      hintText: 'أدخل ملاحظات',
                                      border: InputBorder.none,
                                      hintStyle: TextStyle(
                                          color: Colors.grey.shade400),
                                    ),
                                    onChanged: (value) {
                                      controller.teacherNotes2[
                                          teacherSession.teacherId] = value;
                                      controller.update();
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      )));
            }
          }),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            height: 50,
            child: Material(
              color: const Color.fromARGB(255, 33, 248, 26),
              borderRadius: BorderRadius.circular(25),
              child: InkWell(
                onTap: () {
                  controller.editAttendance();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mode_edit_outline,
                          color: Colors.white, size: 24),
                      SizedBox(width: 10),
                      Text("تعديل الحضور",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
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
