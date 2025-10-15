import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constant/color.dart';
import '../../daily_report/sum_count_page.dart';
import '../../daily_report/widget/session_student_selector.dart';
import '../controller/view_plans_controller.dart';
import 'package:quran/quran.dart' as quran;
import '../data/model/plans_model.dart';

class ViewByStudentWidget extends StatefulWidget {
  final ViewPlansController controller;

  const ViewByStudentWidget({super.key, required this.controller});

  @override
  State<ViewByStudentWidget> createState() => _ViewByStudentWidgetState();
}

class _ViewByStudentWidgetState extends State<ViewByStudentWidget> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // 👈 هذا يجعل التبويب يحتفظ بالحالة

  @override
  Widget build(BuildContext context) {
    super.build(context); // 👈 ضروري عند استخدام mixin
    final controller = widget.controller;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // 🔹 صندوق اختيار الطالب والزر
          Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Text(
                    "معلومات الطالب",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColor.primaryColor,
                    ),
                  ),
                  SessionStudentSelector(
                    onSelected: (sessionId, studentId, students) {
                      controller.selectSessionReport.value = sessionId ?? '';
                      controller.selectedStudent.value = studentId ?? '';
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.search, color: Colors.white),
                      label: const Text(
                        "بحث",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        elevation: 3,
                        backgroundColor: AppColor.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 5),
                      ),
                      onPressed: () {
                        if (controller.selectedStudent.value.isEmpty) {
                          Get.snackbar("تنبيه", "يرجى اختيار الطالب أولاً");
                          return;
                        }
                        controller.plansListByStudent.clear();
                        controller.getPlansForSingleStudent(controller.selectedStudent.value);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 🔹 عرض النتائج
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                );
              }

              if (controller.plansListByStudent.isEmpty) {
                return const Center(child: Text("لاتوجد خطط"));
              }

              final plans = controller.plansListByStudent;

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    border: TableBorder.all(
                      color: Colors.grey.shade400,
                      width: 1,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    headingRowHeight: 50,
                    dataRowMinHeight: 48,
                    columnSpacing: 20,
                    dividerThickness: 1,
                    columns: _buildColumns(),
                    rows: List<DataRow>.generate(
                      plans.length,
                      (index) => _buildDataRow(plans[index], index, controller),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  List<DataColumn> _buildColumns() {
    final style = TextStyle(
      fontWeight: FontWeight.bold,
      color: AppColor.primaryColor,
    );

    return [
      DataColumn(label: Text('م', style: style)),
      DataColumn(label: Text('من تاريخ', style: style)),
      DataColumn(label: Text('إلى تاريخ', style: style)),
      DataColumn(label: Text('النوع', style: style)),
      DataColumn(label: Text('من السورة', style: style)),
      DataColumn(label: Text('من الآية', style: style)),
      DataColumn(label: Text('إلى السورة', style: style)),
      DataColumn(label: Text('إلى الآية', style: style)),
      DataColumn(label: Text('المقدار تقريبًا', style: style)),
      DataColumn(label: Text('ملاحظات', style: style)),
      DataColumn(label: Text('حذف', style: style)),
    ];
  }

  DataRow _buildDataRow(PlanMod plan, int index, ViewPlansController controller) {
    final fromSurah = quran.getSurahNameArabic(int.tryParse(plan.fromSura ?? '') ?? 1);
    final toSurah = quran.getSurahNameArabic(int.tryParse(plan.toSura ?? '') ?? 1);

    final rowColor = index.isEven ? AppColor.primaryColor.withOpacity(0.1) : Colors.white;

    return DataRow(
      color: WidgetStateProperty.all(rowColor),
      cells: [
        DataCell(Center(child: Text('${index + 1}'))),
        DataCell(Center(child: Text(plan.startDate ?? "-"))),
        DataCell(Center(child: Text(plan.endDate ?? "-"))),
        DataCell(Center(child: Text(plan.planType == "0" ? "حفظ" : "مراجعة"))),
        DataCell(Center(child: Text(fromSurah))),
        DataCell(Center(child: Text('${plan.fromAyah}'))),
        DataCell(Center(child: Text(toSurah))),
        DataCell(Center(child: Text('${plan.toAyah}'))),
        DataCell(Center(child: Text(calculateMemorizationAmountFromPlan(plan), textAlign: TextAlign.center))),
        DataCell(Center(
          child: Text(
            plan.notes ?? '',
            textAlign: TextAlign.center,
          ),
        )),
        DataCell(Center(
          child: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
            onPressed: () => controller.confirmAndDeletePlan(plan.id.toString()),
          ),
        )),
      ],
    );
  }

  String calculateMemorizationAmountFromPlan(PlanMod plan) {
    return QuranPageCalculator.calculateMemorization(
      fromSurah: plan.fromSura ?? "1",
      fromAyah: plan.fromAyah ?? "1",
      toSurah: plan.toSura ?? "1",
      toAyah: plan.toAyah ?? "1",
    );
  }
}
