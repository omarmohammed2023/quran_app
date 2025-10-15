import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constant/color.dart';
import '../../daily_report/sum_count_page.dart';
import '../../daily_report/widget/session_student_selector.dart';
import '../../student/data/model/student_model.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/view_plans_controller.dart';
import 'package:quran/quran.dart' as quran;
import '../data/model/plans_model.dart';

class ViewBySessionWidget extends StatefulWidget {
  final ViewPlansController controller;

  const ViewBySessionWidget({super.key, required this.controller});

  @override
  State<ViewBySessionWidget> createState() => _ViewBySessionWidgetState();
}

class _ViewBySessionWidgetState extends State<ViewBySessionWidget> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // 👈 هذا يجعل التبويب يحتفظ بالحالة

  @override
  Widget build(BuildContext context) {
    super.build(context); // 👈 ضروري عند استخدام mixin

    return Padding(
        padding: const EdgeInsets.all(3.0),
        child: Obx(() => Column(children: [
              Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Text(
                        "معلومات الحلقة",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColor.primaryColor,
                        ),
                      ),
                      SessionSelector(
                        onSelected: (sessionId) {
                          widget.controller.selectSessionReport.value = sessionId ?? '';
                          // controller.selectedStudent.value = '';
                          // controller.getStudentsBySessionId(sessionId ?? '');
                        },
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => widget.controller.selectDate(context, widget.controller.startDateRepSession),
                              child: AbsorbPointer(
                                child: CustomTextFormAuth(
                                  hintText: "من تاريخ",
                                  labelText: "من تاريخ",
                                  icondata: Icons.calendar_today,
                                  myController: widget.controller.startDateRepSession,
                                  valid: (value) {
                                    if (value!.isEmpty) return 'يرجى تحديد تاريخ البداية';
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => widget.controller.selectDate(context, widget.controller.endDateRepSession),
                              child: AbsorbPointer(
                                child: CustomTextFormAuth(
                                  hintText: "إلى تاريخ",
                                  labelText: "إلى تاريخ",
                                  icondata: Icons.calendar_today,
                                  myController: widget.controller.endDateRepSession,
                                  valid: (value) {
                                    if (value!.isEmpty) return 'يرجى تحديد تاريخ النهاية';
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 3,
                            backgroundColor: AppColor.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 5),
                          ),
                          onPressed: () {
                            widget.controller.plansListBySession.clear();
                            widget.controller.getPlansForSessionStudents(widget.controller.selectSessionReport.value);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.search, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                "بحث",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: Obx(() {
                final plans = widget.controller.plansListBySession;
                if (widget.controller.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                      strokeWidth: 3,
                    ),
                  );
                }
                if (plans.isEmpty) {
                  return const Center(child: Text("لا توجد خطط."));
                }

                return Center(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(2),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: InteractiveViewer(
                          panEnabled: true,
                          scaleEnabled: true,
                          minScale: 0.3,
                          maxScale: 10.0,
                          boundaryMargin: EdgeInsets.all(100), // يمنع التحريك خارج حدود الكونتينر
                          constrained: true, // يجعل التحريك والتكبير داخل حدود الكونتينر فقط
                          child: DataTable(
                            border: TableBorder(
                              horizontalInside: const BorderSide(color: Colors.grey, width: 1),
                              verticalInside: const BorderSide(color: Colors.grey, width: 1),
                              top: const BorderSide(color: Colors.grey, width: 1),
                              bottom: const BorderSide(color: Colors.grey, width: 1),
                              left: const BorderSide(color: Colors.grey, width: 1),
                              right: const BorderSide(color: Colors.grey, width: 1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            columnSpacing: 20,
                            headingRowHeight: 50,
                            dataRowColor: WidgetStateProperty.resolveWith<Color?>((states) {
                              if (states.contains(WidgetState.selected)) {
                                return Colors.orange.withOpacity(0.2);
                              }
                              return null;
                            }),
                            dividerThickness: 2,
                            columns: const [
                              DataColumn(label: Text('م')),
                              DataColumn(label: Text('اسم الطالب')),
                              DataColumn(label: Text('من تاريخ')),
                              DataColumn(label: Text('إلى تاريخ')),
                              DataColumn(label: Text('نوع')),
                              DataColumn(label: Text('من السورة')),
                              DataColumn(label: Text('من الآية')),
                              DataColumn(label: Text('إلى السورة')),
                              DataColumn(label: Text('إلى الآية')),
                              DataColumn(label: Text('المقدار تقريباَ')),
                              DataColumn(label: Text('ملاحظات')),
                            ],
                            rows: List<DataRow>.generate(
                              plans.length,
                              (index) {
                                final plan = plans[index];
                                final fromSurah = quran.getSurahNameArabic(int.tryParse(plan.fromSura ?? '') ?? 1);
                                final toSurah = quran.getSurahNameArabic(int.tryParse(plan.toSura ?? '') ?? 1);
                                final rowColor = index.isEven ? AppColor.primaryColor.withOpacity(0.3) : Colors.white;

                                final studentName = widget.controller.students
                                    .firstWhere(
                                      (student) => student.studentId == plan.studentId,
                                    )
                                    .studentName;

                                return DataRow(
                                  color: WidgetStateProperty.all(rowColor),
                                  cells: [
                                    DataCell(Text('${index + 1}')),
                                    DataCell(Text(studentName)),
                                    DataCell(Text(plan.startDate ?? "-")),
                                    DataCell(Text(plan.endDate ?? "-")),
                                    DataCell(Text(plan.planType == "0" ? "حفظ" : "مراجعة")),
                                    DataCell(Text(fromSurah)),
                                    DataCell(Text(plan.fromAyah ?? "-")),
                                    DataCell(Text(toSurah)),
                                    DataCell(Text(plan.toAyah ?? "-")),
                                    DataCell(Text(calculateMemorizationAmountFromPlan(plan))),
                                    DataCell(Text(plan.notes?.trim() ?? '')),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }))
            ])));
  }
}

String calculateMemorizationAmountFromPlan(PlanMod plan) {
  String memorizationAmount = QuranPageCalculator.calculateMemorization(
    fromSurah: plan.fromSura ?? "1",
    fromAyah: plan.fromAyah ?? "1",
    toSurah: plan.toSura ?? "1",
    toAyah: plan.toAyah ?? "1",
  );
  return memorizationAmount;
}
