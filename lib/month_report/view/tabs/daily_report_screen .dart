import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../core/function/get_name_name_day.dart';
import '../../../daily_report/data/model/evaluation.dart';
import '../../../daily_report/data/model/type_daily_report.dart';
import '../../controller/month_report_controller.dart';
import 'package:quran/quran.dart' as quran;

class DailyReportScreen extends StatelessWidget {
  final MonthlyReportController controller = Get.find();
  final Map<String, dynamic> report;

  DailyReportScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    controller.getReportsBetweenDates(
      report['student_id'],
      report['dateFrom'],
      report['dateTo'],
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.withOpacity(0.7),
        title: Text(
          "تفاصيل التقرير لطالب : ${report['student_name']}",
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ChoiceChip(
                      label: const Text("الكل"),
                      selected: controller.selectedReportType.value == "all",
                      onSelected: (selected) {
                        controller.selectedReportType.value = "all";
                      },
                      selectedColor: Colors.blue,
                      labelStyle: TextStyle(
                        color: controller.selectedReportType.value == "all" ? Colors.white : Colors.black,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text("الحفظ"),
                      selected: controller.selectedReportType.value == "memorize",
                      onSelected: (selected) {
                        controller.selectedReportType.value = "memorize";
                      },
                      selectedColor: Colors.green,
                      labelStyle: TextStyle(
                        color: controller.selectedReportType.value == "memorize" ? Colors.white : Colors.black,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text("المراجعة"),
                      selected: controller.selectedReportType.value == "review",
                      onSelected: (selected) {
                        controller.selectedReportType.value = "review";
                      },
                      selectedColor: Colors.orange,
                      labelStyle: TextStyle(
                        color: controller.selectedReportType.value == "review" ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 20),
              Obx(() {
                if (controller.dailyEndReports.isEmpty) {
                  return const Center(
                    child: Text("لا توجد تقارير ضمن الفترة المحددة."),
                  );
                } else {
                  // تصفية البيانات بناءً على الاختيار
                  final filteredReports = controller.dailyEndReports.where((record) {
                    if (controller.selectedReportType.value == "all") {
                      return true;
                    } else if (controller.selectedReportType.value == "memorize") {
                      return record['type'] == "1"; // افترض أن "1" هو نوع الحفظ
                    } else if (controller.selectedReportType.value == "review") {
                      return record['type'] == "2"; // افترض أن "2" هو نوع المراجعة
                    }

                    return false;
                  }).toList();
                  final percent = controller.calculateStudentEvaluationPercent(filteredReports);
                  final summary = controller.getStudentEvaluationSummary(filteredReports);

                  return Column(
                    children: [
                      SfCircularChart(
                        title: ChartTitle(
                          text: 'إحصائيات الإنجاز اليومي',
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        legend: Legend(
                          isVisible: true,
                          position: LegendPosition.bottom,
                          overflowMode: LegendItemOverflowMode.wrap,
                        ),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CircularSeries>[
                          PieSeries<TypeDailyReportModel, String>(
                            dataSource: controller.reportType,
                            xValueMapper: (data, _) => data.type,
                            yValueMapper: (data, _) =>
                                filteredReports.where((record) => record['type'] == data.id).length,
                            dataLabelSettings: const DataLabelSettings(
                              isVisible: true,
                              labelPosition: ChartDataLabelPosition.outside,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          border: TableBorder.all(color: Colors.grey),
                          columns: const [
                            DataColumn(
                              label: Text('اليوم', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                            DataColumn(
                              label:
                                  Text('التاريخ', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                            DataColumn(
                              label: Text('النوع', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                            DataColumn(
                              label: Text('بداية السورة - الآية',
                                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                            DataColumn(
                              label: Text('نهاية السورة - الآية',
                                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                            DataColumn(
                              label:
                                  Text('التقييم', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                            DataColumn(
                              label:
                                  Text('ملاحظة', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            ),
                          ],
                          rows: filteredReports.asMap().entries.map((entry) {
                            final index = entry.key;
                            final record = entry.value;
                            bool isLastAyahInSurah(int surahId, int ayahNumber) {
                              int totalAyahsInSurah = quran.getVerseCount(surahId);
                              return ayahNumber == totalAyahsInSurah;
                            }

                            return DataRow(
                              color: WidgetStateProperty.resolveWith(
                                (states) => index % 2 == 0 ? Colors.grey[200] : null,
                              ),
                              cells: [
                                DataCell(Text(formatDateWithNameDay(record['date']))),
                                DataCell(Text(record['date'] ?? '')),
                                DataCell(
                                  Text(
                                    controller.reportType
                                        .firstWhere(
                                          (type) => type.id == record['type'],
                                          orElse: () => TypeDailyReportModel(id: '', type: 'غير محدد'),
                                        )
                                        .type,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: record['type'] == "1" ? Colors.green : Colors.blue),
                                  ),
                                ),
                                DataCell(Text(
                                    '${controller.getSurahName(record['start_surah_id'].toString())} - ${record['start_ayah']}')),
                                DataCell(Text(
                                    '${controller.getSurahName(record['end_surah_id'].toString())} - ${record['end_ayah']}${isLastAyahInSurah(record['end_surah_id'], record['end_ayah']) ? ' (الخ...)' : ''}')),
                                DataCell(Text(
                                    controller.evalReport
                                        .firstWhere(
                                          (eval) => eval.id == record['evaluation'].toString(),
                                          orElse: () => EvaluationReportModel(id: "0", value: "غير محدد"),
                                        )
                                        .value,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: controller.evaluationColors[record['evaluation'].toString()] ??
                                            Colors.green))),
                                DataCell(Text(record['notes'] ?? 'لا توجد ملاحظة')),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          Text("التقييم الكلي: ${percent.toStringAsFixed(1)} %",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                          Text("التقدير: $summary",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                          const SizedBox(height: 10),
                        ],
                      )
                    ],
                  );
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}
