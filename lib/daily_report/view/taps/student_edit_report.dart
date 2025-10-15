import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constant/color.dart';
import '../../controller/dailt_report_controller.dart';

class StudentEditReportTab extends StatelessWidget {
  final StudentDailyReportController controller = Get.find();

  StudentEditReportTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'تعديل تقرير الطلاب',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            GestureDetector(
              onTap: () => controller.selectDate(
                  Get.context!, controller.dateControllerEdit),
              child: AbsorbPointer(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  child: TextField(
                    controller: controller.dateControllerEdit,
                    decoration: const InputDecoration(
                      hintText: "حدد تاريخ التقرير",
                      labelText: "تاريخ التقرير",
                      icon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text('تقرير الطلاب',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Obx(() {
              if (controller.dailyReports.isEmpty) {
                return const Center(child: Text("لا توجد بيانات للتعديل."));
              } else {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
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
                          'نوع التقرير',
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
                      DataColumn(
                        label: Text(
                          'إجراءات',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor),
                        ),
                      ),
                    ],
                    rows: List<DataRow>.generate(
                      controller.dailyReports.length,
                      (index) {
                        var report = controller.dailyReports[index];

                        return DataRow(
                          cells: [
                            DataCell(
                              Text(report.studentId),
                            ),
                            DataCell(
                              DropdownButton<String>(
                                value: report.type,
                                items: ["حفظ", "مراجعة"].map((type) {
                                  return DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    // report.type = newValue;
                                    controller.update();
                                  }
                                },
                              ),
                            ),
                            DataCell(
                              TextField(
                                controller:
                                    TextEditingController(text: report.notes),
                                decoration:
                                    InputDecoration(border: InputBorder.none),
                                onChanged: (value) {
                                  // report.notes = value;
                                },
                              ),
                            ),
                            DataCell(
                              IconButton(
                                icon: Icon(Icons.save),
                                color: Colors.green,
                                onPressed: () {
                                  // controller.editReport(report);
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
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
