import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:system_quran/core/class/statusrequest.dart';

import '../../../core/constant/color.dart';
import '../controller/admin_controller.dart';

class AdminDashboardScreen extends StatelessWidget {
  AdminDashboardScreen({super.key});
  final AdminController controller = Get.put(AdminController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المشرف'),
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            const Center(
              child: Text(
                'المدارس المسجلة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              if (controller.schools.isEmpty) {
                if (controller.statusRequest == StatusRequest.loading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                return const Text("لا توجد مدارس مسجلة.");
              } else {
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
                    decoration: BoxDecoration(
                      color: AppColor.background,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey,
                          spreadRadius: 5,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    columns: [
                      DataColumn(
                        label: Text(
                          'اسم المدرسة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'رقم المدرسة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'الاسم بالانجليزية',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'تفعيل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                    ],
                    rows: controller.schools.asMap().entries.map((entry) {
                      int index = entry.key;
                      var school = entry.value;
                      var style = TextStyle(
                        color: AppColor.black,
                        fontWeight: FontWeight.w500,
                      );

                      return DataRow(
                        color: WidgetStateProperty.resolveWith<Color?>(
                          (Set<WidgetState> states) {
                            if (index % 2 == 0) {
                              return AppColor.primaryColor.withOpacity(0.1);
                            }
                            return null;
                          },
                        ),
                        cells: [
                          DataCell(
                            Text(school.name, style: style),
                          ),
                          DataCell(
                            Text(school.id.toString(), style: style),
                          ),
                          DataCell(
                            Text(school.nameEn.toString(), style: style),
                          ),
                          DataCell(
                            ElevatedButton(
                              onPressed: () {
                                controller.saveSchoolToPreferences(school.name,
                                    school.nameEn, school.id.toString());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.primaryColor2,
                              ),
                              child: const Text(
                                'تفعيل',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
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
