import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../add_stu_to_session/controller/add_stu_session_controller.dart';
import '../../add_stu_to_session/data/add_stu_session_data.dart';
import '../../core/class/crud.dart';
import '../../core/constant/color.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';

class ViewStudentSessionScreen extends StatelessWidget {
  final StudentSessionController controller =
      Get.put(StudentSessionController(StudentSessionData(Crud())));

  ViewStudentSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عرض الطلاب حسب الحلقة'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(7.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'اختيار الحلقة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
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

                    controller.filterStudentsBySession(newValue);
                  },
                );
              }),
              const SizedBox(height: 10),
              GetBuilder<StudentSessionController>(builder: (context) {
                return CustomTextFormAuth(
                  hintText: "مدرس الحلقة",
                  labelText: "مدرس الحلقة",
                  icondata: Icons.person_2_outlined,
                  enabled: false,
                  myController: controller.teacherNameController,
                  valid: (value) {
                    return null;
                  },
                );
              }),
              const SizedBox(height: 20),
              Obx(() {
                if (controller.selectSession.value.isEmpty) {
                  if (controller.studentsSessions.isEmpty) {
                    return const Center(
                      child: Text("لا يوجد طلاب."),
                    );
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: TableBorder(
                        horizontalInside:
                            BorderSide(color: AppColor.grey, width: 1.5),
                        verticalInside:
                            BorderSide(color: AppColor.grey, width: 1.5),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      columns: <DataColumn>[
                        DataColumn(
                          label: Text(
                            '#',
                            style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'اسم الطالب',
                            style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'تاريخ الانضمام',
                            style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                      rows: controller.allStudentsSessions
                          .asMap()
                          .entries
                          .map((entry) {
                        int index = entry.key;
                        var studentSession = entry.value;

                        return DataRow(
                          color: WidgetStateProperty.resolveWith<Color?>(
                              (Set<WidgetState> states) {
                            if (index % 2 == 0) {
                              return AppColor.primaryColor.withOpacity(0.3);
                            }
                            return Colors.white;
                          }),
                          cells: [
                            DataCell(Text(
                              index.toString(),
                            )),
                            DataCell(Text(
                              studentSession.studentName,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            )),
                            DataCell(Text(studentSession.dateAdded)),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                } else {
                  if (controller.filterStudentsSessions.isEmpty) {
                    return Center(
                      child: Text("لا يوجد طلاب في هذه الحلقة"),
                    );
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: TableBorder(
                        horizontalInside:
                            BorderSide(color: AppColor.grey, width: 1.5),
                        verticalInside:
                            BorderSide(color: AppColor.grey, width: 1.5),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      columns: <DataColumn>[
                        DataColumn(
                          label: Text(
                            '#',
                            style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'اسم الطالب',
                            style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'تاريخ الانضمام',
                            style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                      rows: controller.filterStudentsSessions
                          .asMap()
                          .entries
                          .map((entry) {
                        int index = entry.key;
                        var studentSession = entry.value;

                        return DataRow(
                          color: WidgetStateProperty.resolveWith<Color?>(
                              (Set<WidgetState> states) {
                            if (index % 2 == 0) {
                              return AppColor.primaryColor.withOpacity(0.3);
                            }
                            return Colors.white;
                          }),
                          cells: [
                            DataCell(Text((index + 1).toString())),
                            DataCell(Text(
                              studentSession.studentName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            )),
                            DataCell(Text(studentSession.dateAdded)),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                }
              })
            ],
          ),
        ),
      ),
    );
  }
}
