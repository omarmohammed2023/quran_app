import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constant/color.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/month_report_controller.dart';
import 'daily_report_screen .dart';
import 'package:quran/quran.dart' as quran;

class MonthlySummaryScreen extends StatelessWidget {
  final MonthlyReportController controller = Get.find();

  MonthlySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const Text(
                'ملخص شهري للحفظ والمراجعة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // اختيار الحلقة
              Obx(() {
                return CustomDropdown(
                  label: "اسم الحلقة",
                  selectedItem: controller.selectedSession.value.isEmpty ? null : controller.selectedSession.value,
                  items: controller.sessions.map((session) {
                    return DropdownMenuItem<String>(
                      value: session.sessionId,
                      child: Text(session.sessionName),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    controller.selectedSession.value = newValue!;
                  },
                );
              }),

              const SizedBox(height: 10),

              // اختيار التواريخ
              Row(
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(context, controller.dateFromController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ من",
                          labelText: "التاريخ من",
                          icondata: Icons.calendar_today,
                          myController: controller.dateFromController,
                          valid: (value) {
                            if (value!.isEmpty) {
                              return 'يرجى تحديد تاريخ البداية';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        controller.selectDate(context, controller.dateToController);
                      },
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "التاريخ إلى",
                          labelText: "التاريخ إلى",
                          icondata: Icons.calendar_today,
                          myController: controller.dateToController,
                          valid: (value) {
                            if (value!.isEmpty) {
                              return 'يرجى تحديد تاريخ النهاية';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // زر تحميل التقرير وتصدير التقرير
              Row(
                children: [
                  // مسافة بين الأزرار
                  Expanded(
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: controller.isLoadingView.value
                              ? null
                              : () async {
                                  controller.isLoadingView.value = true;
                                  try {
                                    await controller.generateMemorizationAndReviewReport();
                                  } catch (e) {
                                    print("خطأ أثناء التصدير: $e");
                                  } finally {
                                    controller.isLoading.value = false;
                                  }
                                },
                          icon: controller.isLoadingView.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.bar_chart, color: Colors.white),
                          label: const Text(
                            "عرض التقارير",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.isLoadingView.value ? Colors.grey : AppColor.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        )),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: controller.isLoading.value
                              ? null
                              : () async {
                                  controller.isLoading.value = true;
                                  try {
                                    await controller.exportReportToPdf();
                                  } catch (e) {
                                    print("خطأ أثناء التصدير: $e");
                                  } finally {
                                    controller.isLoading.value = false;
                                  }
                                },
                          icon: controller.isLoading.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.picture_as_pdf, color: Colors.white),
                          label: const Text(
                            "تصدير PDF",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.isLoading.value ? Colors.grey : AppColor.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        )),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // عرض التقرير
              GetBuilder<MonthlyReportController>(
                builder: (controller) {
                  if (controller.memorizationAndReviewReports.isEmpty) {
                    return const Center(
                      child: Text(
                        "لا توجد تقارير لهذه الحلقة.",
                        style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                    );
                  } else {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        // columnSpacing: 20,

                        border: TableBorder(
                          horizontalInside: const BorderSide(color: Colors.grey, width: 1),
                          verticalInside: const BorderSide(color: Colors.grey, width: 1),
                          top: const BorderSide(color: Colors.grey, width: 1),
                          bottom: const BorderSide(color: Colors.grey, width: 1),
                          left: const BorderSide(color: Colors.grey, width: 1),
                          right: const BorderSide(color: Colors.grey, width: 1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        columns: const [
                          DataColumn(
                            label: Text(
                              'الاسم',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الحفظ (من)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الحفظ (إلى)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'مقدار الحفظ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'المراجعة (من)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'المراجعة (إلى)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'مقدار المراجعة',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'التفاصيل',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                        rows: controller.memorizationAndReviewReports.asMap().entries.map((entry) {
                          final index = entry.key;
                          final report = entry.value;

                          final firstRecitation = report['firstRecitation'];
                          final lastRecitation = report['lastRecitation'];
                          final firstReview = report['firstReview'];
                          final lastReview = report['lastReview'];

                          // تحديد لون الصف بناءً على التكرار
                          final Color rowColor = index % 2 == 0 ? AppColor.primaryColor.withOpacity(0.3) : Colors.white;
                          bool isLastAyahInSurah(int surahId, int ayahNumber) {
                            // الحصول على عدد آيات السورة من المكتبة
                            int totalAyahsInSurah = quran.getVerseCount(surahId);
                            return ayahNumber == totalAyahsInSurah;
                          }

                          return DataRow(
                            color: WidgetStateProperty.resolveWith<Color>(
                              (Set<WidgetState> states) => rowColor,
                            ),
                            cells: [
                              DataCell(Text(
                                report['student_name'] ?? "غير معروف",
                                style: const TextStyle(fontSize: 14),
                              )),
                              DataCell(Text(
                                firstRecitation.isNotEmpty && lastRecitation.isNotEmpty
                                    ? '${controller.getSurahName(firstRecitation[0]['start_surah_id'].toString())} - ${firstRecitation[0]['start_ayah'].toString()}'
                                    : 'لا يوجد',
                                style: const TextStyle(fontSize: 14),
                              )),
                              DataCell(Text(
                                firstRecitation.isNotEmpty && lastRecitation.isNotEmpty
                                    ? '${controller.getSurahName(lastRecitation[0]['end_surah_id'].toString())} - ${lastRecitation[0]['end_ayah'].toString()}${isLastAyahInSurah(lastRecitation[0]['end_surah_id'], lastRecitation[0]['end_ayah']) ? '(نهاية السورة)' : ''}'
                                    : 'لا يوجد',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: firstRecitation.isNotEmpty && lastRecitation.isNotEmpty
                                        ? Colors.black
                                        : Colors.red),
                              )),
                              DataCell(Text(
                                report['memorization_amount'].toString(),
                                style: TextStyle(
                                    fontSize: 14,
                                    color: report['memorization_amount'] == "لم يتم تحديد المقدار"
                                        ? Colors.red
                                        : Colors.black,
                                    fontWeight: report['memorization_amount'] == "لم يتم تحديد المقدار"
                                        ? FontWeight.bold
                                        : FontWeight.normal),
                              )),
                              DataCell(Text(
                                firstReview.isNotEmpty && lastReview.isNotEmpty
                                    ? '${controller.getSurahName(firstReview[0]['start_surah_id'].toString())} - ${firstReview[0]['start_ayah'].toString()}'
                                    : 'لا يوجد',
                                style: const TextStyle(fontSize: 14),
                              )),
                              DataCell(Text(
                                firstReview.isNotEmpty && lastReview.isNotEmpty
                                    ? '${controller.getSurahName(lastReview[0]['end_surah_id'].toString())} - ${lastReview[0]['end_ayah'].toString()}${isLastAyahInSurah(lastReview[0]['end_surah_id'], lastReview[0]['end_ayah']) ? ' (الخ)' : ''}'
                                    : 'لا يوجد',
                                style: const TextStyle(fontSize: 14),
                              )),
                              DataCell(Text(
                                report['review_amount'].toString(),
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: report['review_amount'] == "لم يتم تحديد المقدار"
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color:
                                        report['review_amount'] == "لم يتم تحديد المقدار" ? Colors.red : Colors.black),
                              )),
                              DataCell(
                                IconButton(
                                  icon: const Icon(Icons.arrow_forward, color: Colors.blue),
                                  onPressed: () {
                                    // الانتقال إلى شاشة التفاصيل اليومية
                                    Get.to(() => DailyReportScreen(report: {
                                          'student_id': report['student_id'],
                                          'student_name': report['student_name'],
                                          'dateFrom': controller.dateFromController.text,
                                          'dateTo': controller.dateToController.text,
                                        }));
                                  },
                                ),
                              )
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
