import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/attendance_tech_controller.dart';

class TeacherPreparationTab extends StatelessWidget {
  final TeacherAttendanceController controller = Get.find();

  TeacherPreparationTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: controller.formState,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'تحضير المدرسين',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              GestureDetector(
                onTap: () => controller.selectDate(
                    Get.context!, controller.dateController),
                child: AbsorbPointer(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 15),
                    child: CustomTextFormAuth(
                      hintText: "تاريخ الحضور",
                      labelText: "تاريخ الحضور",
                      icondata: Icons.calendar_today,
                      myController: controller.dateController,
                      valid: (value) {
                        if (value!.isEmpty) {
                          return 'يرجى تحديد تاريخ الحضور';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text('مدرسين المدرسة المحددة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              Obx(() {
                if (controller.teachers.isEmpty) {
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
                                right: BorderSide(
                                    color: AppColor.grey, width: 1.5),
                                left: BorderSide(
                                    color: AppColor.grey, width: 1.5),
                                bottom: BorderSide(
                                    color: AppColor.grey, width: 1.5),
                                top: BorderSide(
                                    color: AppColor.grey, width: 1.5),
                                horizontalInside: BorderSide(
                                    color: AppColor.grey, width: 1.5),
                                verticalInside: BorderSide(
                                    color: AppColor.grey, width: 1.5),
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
                                  controller.teachers.length, (index) {
                                var teacher = controller.teachers[index];

                                return DataRow(
                                    color:
                                        WidgetStateProperty.resolveWith<Color?>(
                                      (Set<WidgetState> states) {
                                        return index % 2 == 0
                                            ? AppColor.primaryColor
                                                .withOpacity(0.3)
                                            : Colors.white;
                                      },
                                    ),
                                    cells: [
                                      DataCell(
                                        Center(
                                          child: Text(
                                            ('${(index + 1).toString()}  '),
                                            style:
                                                const TextStyle(fontSize: 16),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          teacher.name,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ),
                                      DataCell(
                                        DropdownButton<String>(
                                          value: controller
                                                  .teacherStates[teacher.id] ??
                                              controller.states[0].id,
                                          items: controller.states.map((state) {
                                            return DropdownMenuItem<String>(
                                              value: state.id,
                                              child: Text(state.state),
                                            );
                                          }).toList(),
                                          onChanged: (newValue) {
                                            if (newValue != null) {
                                              controller.teacherStates[
                                                  teacher.id] = newValue;
                                            }
                                          },
                                        ),
                                      ),
                                      DataCell(
                                        Obx(() {
                                          String currentNote = controller
                                                  .teacherNotes[teacher.id] ??
                                              '';
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8.0),
                                            child: TextFormField(
                                              initialValue: currentNote,
                                              decoration: InputDecoration(
                                                hintText: 'أدخل ملاحظات',
                                                border: InputBorder.none,
                                                hintStyle: TextStyle(
                                                    color:
                                                        Colors.grey.shade900),
                                              ),
                                              onChanged: (value) {
                                                controller.teacherNotes[
                                                    teacher.id] = value;
                                              },
                                              style: const TextStyle(
                                                  fontSize: 16.0),
                                            ),
                                          );
                                        }),
                                      )
                                    ]);
                              }))));
                }
              }),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                height: 50,
                child: Material(
                  color: AppColor.primaryColor2,
                  borderRadius: BorderRadius.circular(25),
                  child: InkWell(
                    onTap: () {
                      controller.addTeacherAttendance();
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline,
                              color: Colors.white, size: 24),
                          SizedBox(width: 10),
                          Text("تحضير المدرسين",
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
        ),
      ),
    );
  }
}
