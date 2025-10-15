import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/month_report/data/month_report_data.dart';
import '../controller/month_report_controller.dart';
import 'tabs/attend_month_report.dart';
import 'tabs/monthly_summary_screen.dart';

class MothReportScreen extends StatelessWidget {
  final MonthlyReportController controller = Get.put(MonthlyReportController(MonthReportData(Crud())));

  MothReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // عدد التبويبات
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير الدوريه'),
          centerTitle: true,
          backgroundColor: AppColor.primaryColor,
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.settings),
              tooltip: 'نوع التقرير',
              onSelected: (value) {
                controller.reportTypePDF = value;
              },
              itemBuilder: (BuildContext context) => [
                _buildPopupMenuItem(
                  value: 'الأسبوعي',
                  icon: Icons.calendar_view_week,
                  title: 'تقرير أسبوعي',
                  isSelected: controller.reportTypePDF == 'الأسبوعي',
                ),
                _buildPopupMenuItem(
                  value: 'الشهري',
                  icon: Icons.calendar_month,
                  title: 'تقرير شهري',
                  isSelected: controller.reportTypePDF == 'الشهري',
                ),
                _buildPopupMenuItem(
                  value: 'السنوي',
                  icon: Icons.calendar_today,
                  title: 'تقرير سنوي',
                  isSelected: controller.reportTypePDF == 'السنوي',
                ),
                _buildPopupMenuItem(
                  value: 'الدوري',
                  icon: Icons.date_range,
                  title: 'تقرير دوري',
                  isSelected: controller.reportTypePDF == 'الدوري',
                ),
              ],
            ),
          ],
          bottom: const TabBar(
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorColor: Color.fromARGB(255, 87, 49, 6),
            tabs: [
              Tab(
                child: Text(
                  " تقرير الحضور",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "تقرير المتابعة",
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: "Schyler",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            MonthlyReportScreen(),
            MonthlySummaryScreen(),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required String value,
    required IconData icon,
    required String title,
    required bool isSelected,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: isSelected ? 24 : 20,
              color: isSelected ? AppColor.primaryColor : Colors.grey[700],
            ),
            SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: isSelected ? 16 : 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColor.primaryColor : Colors.grey[700],
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: 8),
              Icon(
                Icons.check_circle,
                size: 16,
                color: AppColor.primaryColor,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // دالة للحصول على الأيقونة المناسبة لنوع التقرير
  IconData _getIconForType(String type) {
    switch (type) {
      case 'الأسبوعي':
        return Icons.calendar_view_week;
      case 'الشهري':
        return Icons.calendar_month;
      case 'السنوي':
        return Icons.calendar_today;
      case 'الدوري':
        return Icons.date_range;
      default:
        return Icons.report;
    }
  }
}
