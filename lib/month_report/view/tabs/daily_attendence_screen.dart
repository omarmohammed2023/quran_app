import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:system_quran/month_report/controller/month_report_controller.dart';

import '../../../core/function/get_name_name_day.dart';

class StudentDetailsScreen extends StatelessWidget {
  final MonthlyReportController controller = Get.find();

  StudentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> arguments = Get.arguments;
    final String studentId = arguments['student_id'];
    final String studentName = arguments['student_name'];
    final data = arguments['data'];

    // جلب بيانات الحضور بين التواريخ
    controller.getAttendanceBetweenDates(
      studentId,
      controller.attendanceFromController.text,
      controller.attendanceToController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('تفاصيل الطالب: $studentName'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عرض بيانات الطالب الأساسية

              const SizedBox(height: 10),

              const Divider(height: 30, color: Colors.grey),

              // المخطط التوضيحي
              data.isEmpty
                  ? const Center(child: Text('لا توجد بيانات لعرض المخطط.'))
                  : SfCircularChart(
                      title: ChartTitle(
                        text: 'إحصائيات الحضور',
                        textStyle: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      legend: Legend(
                        isVisible: true,
                        position: LegendPosition.bottom,
                        overflowMode: LegendItemOverflowMode.wrap,
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      tooltipBehavior: TooltipBehavior(
                        enable: true,
                        header: '',
                        canShowMarker: true,
                        format: 'point.x: point.y',
                        textStyle:
                            const TextStyle(fontSize: 14, color: Colors.white),
                        color: Colors.orange,
                      ),
                      series: <CircularSeries>[
                        PieSeries<AttendanceData, String>(
                          dataSource: [
                            AttendanceData(
                                'حضور', data['attendanceCount'], Colors.green),
                            AttendanceData(
                                'غياب', data['absenceCount'], Colors.red),
                            AttendanceData('استئذان', data['permissionCount'],
                                Colors.blue),
                            AttendanceData(
                                'تأخير', data['lateCount'], Colors.orange),
                          ],
                          xValueMapper: (AttendanceData data, _) =>
                              data.category,
                          yValueMapper: (AttendanceData data, _) => data.value,
                          pointColorMapper: (AttendanceData data, _) =>
                              data.color,
                          dataLabelMapper: (AttendanceData data, _) =>
                              '${data.category}: ${(data.value / (100) * 100).toStringAsFixed(1)}%',
                          dataLabelSettings: const DataLabelSettings(
                            isVisible: true,
                            labelPosition: ChartDataLabelPosition.outside,
                            textStyle: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          explode: true,
                          explodeIndex: 0,
                          explodeOffset: '10%',
                          radius: '80%',
                        ),
                      ],
                    ),

              // جدول الحضور
              Obx(() {
                if (controller.attendanceReport.isEmpty) {
                  return const Center(child: Text("لا توجد بيانات للحضور."));
                } else {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: TableBorder(
                        horizontalInside: const BorderSide(),
                        verticalInside: const BorderSide(),
                        bottom: const BorderSide(),
                        left: const BorderSide(),
                        top: const BorderSide(),
                        right: const BorderSide(),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      columns: const <DataColumn>[
                        DataColumn(
                          label: Text(
                            'اليوم',
                            style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'التاريخ',
                            style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'الحالة',
                            style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'ملاحظة',
                            style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                      rows: controller.attendanceReport
                          .asMap()
                          .entries
                          .map((entry) {
                        final index = entry.key;
                        final record = entry.value;

                        // تحديد الألوان بناءً على شرط
                        final Color rowColor = index % 2 == 0
                            ? Colors.blue.withOpacity(0.2) // لون للصفوف الزوجية
                            : Colors.white; // لون للصفوف الفردية

                        Color stateColor;
                        switch (record.state) {
                          case '1':
                            stateColor = Colors.green; // حاضر
                            break;
                          case '2':
                            stateColor = Colors.red; // غائب
                            break;
                          case '3':
                            stateColor = Colors.orange; // متأخر
                            break;
                          case '4':
                            stateColor = Colors.blue; // مستأذن
                            break;
                          default:
                            stateColor = Colors.grey;
                        }

                        return DataRow(
                          color: WidgetStateProperty.resolveWith<Color>(
                            (Set<WidgetState> states) => rowColor,
                          ),
                          cells: [
                            DataCell(
                                Text(formatDateWithNameDay(record.dateDay))),
                            DataCell(Text(record.dateDay)),
                            DataCell(Text(
                              controller.getStateName(record.state.toString()),
                              style: TextStyle(
                                  color: stateColor,
                                  fontWeight: FontWeight.bold),
                            )),
                            DataCell(Text(record.notes)),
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
      ),
    );
  }

  // بناء عنوان قسم
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.orange,
        ),
      ),
    );
  }

  // بناء تفاصيل الصفوف
  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// نموذج بيانات المخطط
class AttendanceData {
  final String category;
  final int value;
  final Color color;

  AttendanceData(this.category, this.value, this.color);
}
