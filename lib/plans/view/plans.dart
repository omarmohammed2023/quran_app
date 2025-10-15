import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/core/constant/routes.dart';
import 'package:system_quran/daily_report/data/model/surahs.dart';
import 'package:system_quran/plans/data/plans_data.dart';
import 'package:system_quran/techer/view/widget/custom_dropdown.dart';
import 'package:system_quran/techer/view/widget/customtextformAuth.dart';
import '../../daily_report/widget/session_student_selector.dart';
import '../controller/plans_controller.dart';

class PlanStudentScreen extends StatelessWidget {
  final PlanController controller = Get.put(PlanController(PlanData(Crud())));

  PlanStudentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text(
          'خطط الحفظ والمراجعة',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          side: BorderSide(color: Colors.amberAccent, width: 1.4),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
              // icon: const Icon(Icons.visibility),
              label: const Text(
                'عرض الخطط',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.black),
              ),
              onPressed: () {
                Get.toNamed(AppRoutes.viewPlansScreen);
              },
            ),
          ),
        ],
      ),
      backgroundColor: Colors.grey[200],
      body: Form(
        key: controller.formState,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(10),
          child: Column(
            children: [
              _buildInternetWarning(),
              Column(
                children: [
                  _buildSessionInfoSection(),
                  const SizedBox(height: 16),
                  _buildPlanTypeSection(),
                  const SizedBox(height: 16),
                  _buildPlanDetailsSection(),
                  const SizedBox(height: 24),
                  _buildActionButtons(),
                  const SizedBox(height: 16),
                  _buildPlansList(),
                  const SizedBox(height: 10),
                  _buildActionButtons2()
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInternetWarning() {
    return Obx(() {
      if (!controller.isHasConnected.value) {
        return Column(
          children: [
            SizedBox(
              height: 10,
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off_rounded, color: Colors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "لا يوجد اتصال بالإنترنت - يمكن حفظ البيانات محلياً والمزامنة لاحقاً",
                      style: TextStyle(),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.5, end: 0),
          ],
        );
      }
      return const SizedBox();
    });
  }

  Widget _buildSessionInfoSection() {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "معلومات الطالب",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.primaryColor,
              ),
            ),
            SessionStudentSelector(
              onSelected: (sessionId, studentId, studentName) {
                controller.selectSessionReport.value = sessionId ?? '';
                controller.selectedStudent.value = studentId ?? '';
                controller.selectedStudentsReport.value = studentName ?? [];
              },
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
  }

  Widget _buildPlanTypeSection() {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "تفاصيل الخطة",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.primaryColor,
              ),
            ),
            GestureDetector(
              onTap: () => controller.selectDate(Get.context!, controller.startDateController),
              child: AbsorbPointer(
                child: CustomTextFormAuth(
                  hintText: "من تاريخ",
                  labelText: "من تاريخ",
                  icondata: Icons.calendar_today,
                  myController: controller.startDateController,
                  valid: (value) {
                    if (value!.isEmpty) return 'يجب تحديد تاريخ البداية';
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: () => controller.selectDate(Get.context!, controller.endDateController),
              child: AbsorbPointer(
                child: CustomTextFormAuth(
                  hintText: "إلى تاريخ",
                  labelText: "إلى تاريخ",
                  icondata: Icons.calendar_today,
                  myController: controller.endDateController,
                  valid: (value) {
                    if (value!.isEmpty) return 'يجب تحديد تاريخ النهاية';
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => CustomDropdown(
                  label: "نوع الخطة",
                  selectedItem:
                      controller.reportTypeSelected.value.isEmpty ? null : controller.reportTypeSelected.value,
                  items: controller.reportType.map((type) {
                    return DropdownMenuItem<String>(
                      value: type.id,
                      child: Text(
                        type.type,
                        style: TextStyle(fontSize: 14),
                      ),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    controller.reportTypeSelected.value = newValue!;
                  },
                )),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
  }

  Widget _buildPlanDetailsSection() {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "نطاق الحفظ",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.primaryColor,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Obx(() => CustomDropdown(
                        label: "من سورة",
                        selectedItem:
                            controller.selectedForSurah.value.isEmpty ? null : controller.selectedForSurah.value,
                        items: DataQuran.surahs.isNotEmpty
                            ? DataQuran.surahs.map((surah) {
                                return DropdownMenuItem<String>(
                                  value: surah["id"].toString(),
                                  child: Text(
                                    surah["name"],
                                    style: TextStyle(fontSize: 14),
                                  ),
                                );
                              }).toList()
                            : [],
                        onChanged: (newValue) {
                          controller.selectedForSurah.value = newValue!;
                          int surahId =
                              DataQuran.surahs.firstWhere((surah) => surah["id"].toString() == newValue)["id"];
                          controller.updateForAyatList(surahId);
                          controller.selectedToSurah.value = newValue;
                          controller.updateToAyatList(surahId);
                        },
                      )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => CustomDropdown(
                        label: "إلى سورة",
                        selectedItem:
                            controller.selectedToSurah.value.isEmpty ? null : controller.selectedToSurah.value,
                        items: DataQuran.surahs.isNotEmpty
                            ? DataQuran.surahs.map((surah) {
                                return DropdownMenuItem<String>(
                                  value: surah["id"].toString(),
                                  child: Text(
                                    surah["name"],
                                    style: TextStyle(fontSize: 14),
                                  ),
                                );
                              }).toList()
                            : [],
                        onChanged: (newValue) {
                          controller.selectedToSurah.value = newValue!;
                          int surahId =
                              DataQuran.surahs.firstWhere((surah) => surah["id"].toString() == newValue)["id"];
                          controller.updateToAyatList(surahId);
                        },
                      )),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Obx(() => CustomDropdown(
                        label: "من الآية",
                        selectedItem: controller.selectedForAia.value.isEmpty ? null : controller.selectedForAia.value,
                        items: controller.ayatForList.isNotEmpty
                            ? controller.ayatForList.map((aya) {
                                return DropdownMenuItem<String>(
                                  value: aya['number'],
                                  child: Text(
                                    aya['text']!,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                );
                              }).toList()
                            : [],
                        onChanged: (newValue) {
                          controller.selectedForAia.value = newValue!;
                        },
                      )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => CustomDropdown(
                        label: "إلى الآية",
                        selectedItem: controller.selectedToAia.value.isEmpty ? null : controller.selectedToAia.value,
                        items: controller.ayatToList.isNotEmpty
                            ? controller.ayatToList.map((aya) {
                                return DropdownMenuItem<String>(
                                  value: aya['number'],
                                  child: Text(
                                    aya['text']!,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                );
                              }).toList()
                            : [],
                        onChanged: (newValue) {
                          controller.selectedToAia.value = newValue!;
                        },
                      )),
                ),
              ],
            ),
            CustomTextFormAuth(
              hintText: 'ادخل ملاحظة ',
              labelText: 'الملاحظات',
              icondata: Icons.note_add,
              myController: controller.notesController,
              keyboardType: TextInputType.text,
              valid: (value) {
                return null;
              },
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
  }

  Widget _buildPlansList() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        // margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Obx(() {
          if (controller.tempReports.isEmpty) {
            return Container(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.list, size: 40, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      "لا توجد خطط مضافة",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
          }

          return Obx(() {
            return Column(
              children: [
                DataTable(
                  border: TableBorder(verticalInside: BorderSide(), horizontalInside: BorderSide()),
                  headingRowColor: WidgetStateProperty.resolveWith<Color>(
                    (states) => AppColor.primaryColor.withOpacity(0.1),
                  ),
                  columns: [
                    DataColumn(label: _buildHeaderCell('م')),
                    DataColumn(label: _buildHeaderCell('الطالب')),
                    DataColumn(label: _buildHeaderCell('من تاريخ')),
                    DataColumn(label: _buildHeaderCell('الى تاريخ')),
                    DataColumn(label: _buildHeaderCell('النوع')),
                    DataColumn(label: _buildHeaderCell('من سورة')),
                    DataColumn(label: _buildHeaderCell('من آية')),
                    DataColumn(label: _buildHeaderCell('إلى سورة')),
                    DataColumn(label: _buildHeaderCell('إلى آية')),
                    DataColumn(label: _buildHeaderCell('المقدار تقريباَ')),
                    DataColumn(label: _buildHeaderCell('تعديل')),
                    DataColumn(label: _buildHeaderCell('حذف')),
                  ],
                  rows: controller.tempReports.asMap().entries.map((entry) {
                    final index = entry.key;
                    final plan = entry.value;

                    return DataRow(
                      color: WidgetStateProperty.resolveWith<Color?>(
                        (states) => index.isEven ? Colors.grey[50] : null,
                      ),
                      cells: [
                        _buildDataCell('${index + 1}'),
                        _buildDataCell(() {
                          try {
                            return controller.selectedStudentsReport
                                .firstWhere((test) => test['id'] == plan.studentId!)["name"];
                          } catch (e) {
                            return "غير معروف";
                          }
                        }()),
                        _buildDataCell(plan.startDate!),
                        _buildDataCell(plan.endDate!),
                        _buildDataCell(plan.planType!),
                        _buildDataCell(plan.startSurahName!),
                        _buildDataCell(plan.fromAyah!),
                        _buildDataCell(plan.endSurahName!),
                        _buildDataCell(plan.toAyah!),
                        _buildDataCell(plan.memorizationAmount!),
                        DataCell(
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              controller.editReportFromTempList(index);
                              controller.tempReports.removeAt(index);
                            },
                          ),
                        ),
                        DataCell(
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => controller.tempReports.removeAt(index),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            );
          });
        }),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
  }

  Widget _buildActionButtons() {
    return ElevatedButton.icon(
      onPressed: () {
        try {
          controller.addReportToTempList();
        } catch (e) {
          Get.snackbar("خطأ", "حدث خطأ أثناء إضافة الخطة: ${e.toString()}");
        }
      },
      icon: const Icon(Icons.add),
      label: const Text("إضافة إلى القائمة"),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColor.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildActionButtons2() {
    return // زر حفظ جميع الخطط
        ElevatedButton.icon(
      onPressed: () {
        try {
          controller.addPlan();
        } catch (e) {
          Get.snackbar("خطأ", "حدث خطأ أثناء حفظ الخطط: ${e.toString()}");
        }
      },
      icon: const Icon(FontAwesomeIcons.floppyDisk),
      label: const Text("حفظ جميع الخطط"),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColor.primaryColor,
        ),
      ),
    );
  }

  DataCell _buildDataCell(String text) {
    return DataCell(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          text,
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }
//    Widget _buildPreviousPlansList() {
//   return Obx(() {
//     if (controller.plansList.isEmpty) {
//       return const Text("لا توجد خطط سابقة");
//     }
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SizedBox(height: 20),
//         Text(
//           "الخطط السابقة",
//           style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: AppColor.primaryColor),
//         ),
//         const SizedBox(height: 10),
//         ...controller.plansList.map((plan) {
//           return Card(
//             elevation: 2,
//             shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12)),
//             child: ListTile(
//               title: Text("من ${plan.startDate} إلى ${plan.endDate}"),
//               subtitle: Text(
//                   "من ${plan.fromSurahName} آية ${plan.fromAya} إلى ${plan.toSurahName} آية ${plan.toAya}"),
//               trailing: Icon(Icons.visibility, color: AppColor.primaryColor),
//             ),
//           );
//         }).toList(),
//       ],
//     );
//   });
// }
}
