import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/core/function/checkinternet.dart';
import '../../../core/class/statusrequest.dart';
import '../../../daily_report/view/widget/internet_status_widget.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/attendance_controller.dart';

// ignore: must_be_immutable
class StudentPreparationTab extends StatelessWidget {
  final StudentAttendanceController controller = Get.find();
  InternetChecker internetChecker = InternetChecker();
  StudentPreparationTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: controller.formState,
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InternetStatusWidget(internetChecker: controller.internetChecker),
                Obx(() {
                  if (controller.isAttenNOTAsync.value) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        await controller.sendStoredAttendance();
                        controller.checkAttenAsync();
                      },
                      child: Container(
                        margin: const EdgeInsets.all(10),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                        decoration: BoxDecoration(
                          color: controller.isReportSending2.value
                              ? Colors.blue.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: controller.isReportSending2.value ? Colors.blue : Colors.orange,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            controller.isReportSending2.value
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                    ),
                                  )
                                : const Icon(
                                    Icons.sync_problem_rounded,
                                    color: Colors.orange,
                                    size: 26,
                                  ),
                            const SizedBox(width: 12),
                            Text(
                              controller.isReportSending2.value
                                  ? "جاري المزامنة..."
                                  : "يوجد تحضيرات غير متزامنة - اضغط للمزامنة",
                              style: TextStyle(
                                color: controller.isReportSending2.value
                                    ? Colors.blue[700]
                                    : const Color.fromARGB(255, 94, 86, 86),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                    );
                  }
                  return const SizedBox.shrink();
                }),
                const Text('تحضير الحلقات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideY(begin: -0.5, end: 0),
                GetBuilder<StudentAttendanceController>(
                  builder: (controller) {
                    if (controller.statusRequest == StatusRequest.loading) {
                      return const Center(
                        child: CircularProgressIndicator(), // عرض دائرة التحميل
                      );
                    } else if (controller.statusRequest == StatusRequest.failure) {
                      return const Center(
                        child: Text("فشل في تحميل البيانات"), // عرض رسالة خطأ
                      );
                    } else if (controller.statusRequest == StatusRequest.success) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                        child: CustomDropdown(
                          label: "اسم الحلقة",
                          selectedItem: controller.selectSession.value.isEmpty ? null : controller.selectSession.value,
                          items: controller.sessions
                              .map((session) => DropdownMenuItem<String>(
                                    value: session.sessionId,
                                    child: Text(session.sessionName),
                                  ))
                              .toList(),
                          onChanged: (newValue) {
                            controller.selectSession.value = newValue!;
                            controller.filterStudentsBySession(newValue);
                            controller.initializeControllers(controller.filterStudents.length);
                          },
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.5, end: 0);
                    } else {
                      return const Center(
                        child: Text("لا توجد بيانات"), // حالة افتراضية
                      );
                    }
                  },
                ),

                // حقل اختيار التاريخ
                GestureDetector(
                  onTap: () => controller.selectDate(
                    Get.context!,
                    controller.dateController,
                  ),
                  child: AbsorbPointer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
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
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.5, end: 0),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'طلاب الحلقة المحدده', // قم بتعبئة بيانات المركز
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.5, end: 0),
                Obx(() {
                  if (controller.allStudentsSession.isEmpty) {
                    return const Center(child: Text("لا توجد بيانات للطلاب."));
                  } else {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: DataTable(
                          key: ValueKey(controller.filterStudents.length),
                          columnSpacing: 12,
                          horizontalMargin: 20,
                          border: TableBorder(
                            right: BorderSide(color: AppColor.grey, width: 1.5),
                            left: BorderSide(color: AppColor.grey, width: 1.5),
                            bottom: BorderSide(color: AppColor.grey, width: 1.5),
                            top: BorderSide(color: AppColor.grey, width: 1.5),
                            horizontalInside: BorderSide(color: AppColor.grey, width: 1.5),
                            verticalInside: BorderSide(color: AppColor.grey, width: 1.5),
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
                                'اسم الطالب',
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
                            controller.filterStudents.length,
                            (index) {
                              var studentSession = controller.filterStudents[index];

                              // ⚡ كل صف يجي بحركة مختلفة بفاصل زمني
                              return DataRow(
                                color: WidgetStateProperty.resolveWith<Color?>(
                                  (Set<WidgetState> states) {
                                    return index % 2 == 0 ? AppColor.primaryColor.withOpacity(0.2) : Colors.white;
                                  },
                                ),
                                cells: [
                                  DataCell(
                                    Text(
                                      (index + 1).toString(),
                                      style: const TextStyle(fontSize: 16),
                                    )
                                        .animate()
                                        .fadeIn(delay: Duration(milliseconds: 100 * index))
                                        .slideX(begin: -0.3, end: 0),
                                  ),
                                  DataCell(
                                    Text(
                                      studentSession.studentName,
                                      style: const TextStyle(fontSize: 16),
                                    )
                                        .animate()
                                        .fadeIn(delay: Duration(milliseconds: 120 * index))
                                        .slideX(begin: -0.4, end: 0),
                                  ),
                                  DataCell(
                                    Obx(() {
                                      return DropdownButton<String>(
                                        value: controller.studentStates[studentSession.studentId] ??
                                            controller.states[0].id,
                                        items: controller.states.map((state) {
                                          return DropdownMenuItem<String>(
                                            value: state.id,
                                            child: Text(state.state),
                                          );
                                        }).toList(),
                                        onChanged: (newValue) {
                                          if (newValue != null) {
                                            controller.studentStates[studentSession.studentId] = newValue;
                                            controller.update();
                                          }
                                        },
                                      )
                                          .animate()
                                          .fadeIn(delay: Duration(milliseconds: 140 * index))
                                          .slideX(begin: 0.4, end: 0);
                                    }),
                                  ),
                                  DataCell(
                                    TextFormField(
                                      controller: controller.notesControllers[index],
                                      decoration: InputDecoration(
                                        hintText: 'أدخل ملاحظات',
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(color: Colors.grey.shade400),
                                      ),
                                      onChanged: (value) {
                                        controller.studentNotes[studentSession.studentId] = value;
                                        controller.update();
                                      },
                                    )
                                        .animate()
                                        .fadeIn(delay: Duration(milliseconds: 160 * index))
                                        .slideX(begin: 0.5, end: 0),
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
                // زر تحضير الطلاب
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
                    color: AppColor.primaryColor2,
                    borderRadius: BorderRadius.circular(25),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(25),
                      onTap: () {
                        controller.addAttendance();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "تحضير الطلاب".tr,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.7, end: 0),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: -0.5, end: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
