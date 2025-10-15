import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:quran/quran.dart' as quran;
import 'package:intl/intl.dart';
import 'package:system_quran/core/function/get_name_name_day.dart';
import 'package:system_quran/daily_report/controller/dailt_report_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constant/color.dart';
import '../../plans/data/model/plans_model.dart';

class ProgressTrackingScreen extends StatefulWidget {
  final String studentId;
  final String studentName; // Add studentName parameter
  final List<PlanMod> plans;

  const ProgressTrackingScreen({
    required this.studentId,
    required this.studentName, // Initialize studentName
    required this.plans,
    super.key,
  });

  @override
  _ProgressTrackingScreenState createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen> {
  final StudentDailyReportController reportController = Get.find();

  PlanMod? selectedPlan;

  // State to manage the visibility of each section
  Map<String, bool> sectionVisibility = {
    "planDetails": true,
    "progressDetails": true,
    "dailyReports": true,
  };

  @override
  void initState() {
    super.initState();
    if (widget.plans.isNotEmpty) {
      selectedPlan = widget.plans.first; // Default to the first plan
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.whatsapp, color: Colors.white),
            onPressed: _shareProgressViaWhatsApp,
          ),
        ],
        backgroundColor: AppColor.primaryColor,
        title: const Text(
          'متابعة التقدم',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStudentHeader(), // Add the student header
              const SizedBox(height: 20),
              _buildPlanSelector(),
              const SizedBox(height: 20),
              _buildCollapsibleSection(
                title: "تفاصيل الخطة",
                sectionKey: "planDetails",
                content: _buildPlanDetails(),
              ),
              const SizedBox(height: 20),
              _buildCollapsibleSection(
                title: "التقدم",
                sectionKey: "progressDetails",
                content: _buildProgressDetails(),
              ),
              const SizedBox(height: 20),
              _buildCollapsibleSection(
                title: "عرض التقارير خلال فترة الخطة",
                sectionKey: "dailyReports",
                content: _buildDailyReportsTable(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsibleSection({
    required String title,
    required String sectionKey,
    required Widget content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              sectionVisibility[sectionKey] =
                  !(sectionVisibility[sectionKey] ?? true);
            });
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primaryColor,
                ),
              ),
              Icon(
                sectionVisibility[sectionKey] ?? true
                    ? Icons.expand_less
                    : Icons.expand_more,
                color: AppColor.primaryColor,
              ),
            ],
          ),
        ),
        if (sectionVisibility[sectionKey] ?? true) ...[
          const SizedBox(height: 10),
          content,
        ],
      ],
    );
  }

  Widget _buildStudentHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColor.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.primaryColor, width: 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColor.primaryColor,
            child: Text(
              widget.studentName.substring(0, 1), // Display the first letter
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.studentName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "رقم الطالب: ${widget.studentId}",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColor.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.primaryColor, width: 1.5),
      ),
      child: DropdownButton<PlanMod>(
        value: selectedPlan,
        isExpanded: true,
        underline: const SizedBox(), // Remove default underline
        dropdownColor: Colors.white,
        icon: Icon(
          Icons.arrow_drop_down_circle,
          color: AppColor.primaryColor,
          size: 24,
        ),
        items: widget.plans.map((plan) {
          return DropdownMenuItem<PlanMod>(
            value: plan,
            child: Row(
              children: [
                Icon(
                  plan.planType == '0' ? Icons.bookmark : Icons.refresh,
                  color: plan.planType == '0'
                      ? Colors.green
                      : Colors.blue, // Icon color based on plan type
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "الخطة: ${plan.planType == '0' ? 'حفظ' : 'مراجعة'} - من ${quran.getSurahNameArabic(int.parse(plan.fromSura ?? '1'))} إلى ${quran.getSurahNameArabic(int.parse(plan.toSura ?? '1'))}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (PlanMod? newPlan) {
          setState(() {
            selectedPlan = newPlan;
          });
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColor.primaryColor,
      ),
    );
  }

  Widget _buildPlanDetails() {
    if (selectedPlan == null) {
      return const Text("يرجى اختيار خطة لعرض التفاصيل.",
          style: TextStyle(color: Colors.red));
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.primaryColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("النوع: ${selectedPlan!.planType == '0' ? 'حفظ' : 'مراجعة'}",
              style: _detailTextStyle()),
          Text(
              "من: سورة ${quran.getSurahNameArabic(int.parse(selectedPlan!.fromSura ?? '1'))} - آية ${selectedPlan!.fromAyah}",
              style: _detailTextStyle()),
          Text(
              "إلى: سورة ${quran.getSurahNameArabic(int.parse(selectedPlan!.toSura ?? '1'))} - آية ${selectedPlan!.toAyah}",
              style: _detailTextStyle()),
          Text(
              "المدة: من ${selectedPlan!.startDate} إلى ${selectedPlan!.endDate}",
              style: _detailTextStyle()),
        ],
      ),
    );
  }

  Widget _buildProgressDetails() {
    if (selectedPlan == null) {
      return const Text("يرجى اختيار خطة لعرض التقدم.",
          style: TextStyle(color: Colors.red));
    }

    return FutureBuilder<int>(
      future: _calculateReverseProgress(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text("حدث خطأ: ${snapshot.error}",
              style: TextStyle(color: Colors.red));
        } else {
          final requiredPages = snapshot.data ?? 0;

          if (requiredPages == 0) {
            return const Text(
              "لا توجد صفحات مطلوبة لهذه الخطة.",
              style: TextStyle(color: Colors.grey),
            );
          }

          return FutureBuilder<int>(
            future: _calculateCompletedPages(),
            builder: (context, completedSnapshot) {
              if (completedSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (completedSnapshot.hasError) {
                return Text("حدث خطأ: ${completedSnapshot.error}",
                    style: TextStyle(color: Colors.red));
              } else {
                final completedPages = completedSnapshot.data ?? 0;
                final percentage = requiredPages > 0
                    ? ((completedPages / requiredPages) * 100).roundToDouble()
                    : 0.0; // Ensure no division by zero
                final roundedPercentage =
                    (percentage / 10).round() * 10; // Round to 10%

                return Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("عدد الأوجه المطلوبة: $requiredPages",
                          style: _detailTextStyle()),
                      Text("عدد الأوجه المنجزة: $completedPages",
                          style: _detailTextStyle()),
                      Text("النسبة المئوية للتقدم: $roundedPercentage%",
                          style: _detailTextStyle()),
                    ],
                  ),
                );
              }
            },
          );
        }
      },
    );
  }

  Widget _buildDailyReportsTable() {
    if (selectedPlan == null) {
      return const Text("يرجى اختيار خطة لعرض التقارير.",
          style: TextStyle(color: Colors.red));
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchDailyReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text("حدث خطأ: ${snapshot.error}",
              style: TextStyle(color: Colors.red));
        } else {
          final reports = snapshot.data ?? [];
          if (reports.isEmpty) {
            return Text("لا توجد تقارير متاحة.",
                style: TextStyle(color: Colors.grey));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              border: TableBorder.all(color: Colors.grey.shade300),
              headingRowColor: WidgetStateProperty.all(
                  AppColor.primaryColor.withOpacity(0.1)),
              columns: [
                DataColumn(
                  label: Text(
                    'اليوم',
                    style: TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'التاريخ',
                    style: TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'النوع',
                    style: TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'من',
                    style: TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'إلى',
                    style: TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'ملاحظات',
                    style: TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: reports.asMap().entries.map((entry) {
                final index = entry.key;
                final report = entry.value;

                return DataRow(
                  color: WidgetStateProperty.resolveWith<Color?>(
                    (Set<WidgetState> states) {
                      return index % 2 == 0
                          ? AppColor.primaryColor.withOpacity(0.05)
                          : null;
                    },
                  ),
                  cells: [
                    DataCell(Text(
                      formatDateWithNameDay(report['date']!),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    )),
                    DataCell(Text(report['date']!)),
                    DataCell(Text(report['type']!)),
                    DataCell(Text(report['from']!)),
                    DataCell(Text(report['to']!)),
                    DataCell(Text(report['notes']!)),
                  ],
                );
              }).toList(),
            ),
          );
        }
      },
    );
  }

  TextStyle _detailTextStyle() {
    return const TextStyle(
        fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87);
  }

  Future<int> _calculateReverseProgress() async {
    if (selectedPlan == null) return 0;

    int fromSura = int.parse(selectedPlan!.fromSura ?? '1');
    int fromAyah = int.parse(selectedPlan!.fromAyah ?? '1');
    int toSura = int.parse(selectedPlan!.toSura ?? '1');
    int toAyah = int.parse(selectedPlan!.toAyah ?? '1');

    if (fromSura == toSura && fromAyah == toAyah) return 0;

    Set<int> countedPages = {};

    // ✅ لو السورة الأولى رقمها أكبر يعني تسميع عكسي
    if (fromSura > toSura || (fromSura == toSura && fromAyah > toAyah)) {
      // من بداية التسميع لآخر السورة الأولى
      int startPage = quran.getPageNumber(fromSura, fromAyah);
      int endPageSura1 =
          quran.getPageNumber(fromSura, quran.getVerseCount(fromSura));
      for (int page = startPage; page <= endPageSura1; page++) {
        countedPages.add(page);
      }

      // من السور اللي بعد السورة الأولى حتى السورة الأخيرة
      for (int sura = fromSura - 1; sura > toSura; sura--) {
        int pageStart = quran.getPageNumber(sura, 1);
        int pageEnd = quran.getPageNumber(sura, quran.getVerseCount(sura));
        for (int page = pageStart; page <= pageEnd; page++) {
          countedPages.add(page);
        }
      }

      // من بداية السورة الأخيرة لآية النهاية
      int pageStartLast = quran.getPageNumber(toSura, 1);
      int pageEndLast = quran.getPageNumber(toSura, toAyah);
      for (int page = pageStartLast; page <= pageEndLast; page++) {
        countedPages.add(page);
      }
    } else {
      // ✅ تسميع طبيعي من سورة أصغر إلى سورة أكبر
      int startPage = quran.getPageNumber(fromSura, fromAyah);
      int endPage = quran.getPageNumber(toSura, toAyah);
      for (int page = startPage; page <= endPage; page++) {
        countedPages.add(page);
      }
    }

    return countedPages.length;
  }

  Future<int> _calculateCompletedPages() async {
    if (selectedPlan == null) return 0;

    final reports = await reportController.reportData.getReportsBetweenDates(
        widget.studentId,
        selectedPlan!.startDate ?? '',
        selectedPlan!.endDate ?? '');

    final filteredReports = reports.where((report) {
      return report['type'].toString() ==
          (selectedPlan!.planType == "0" ? "1" : "2");
    }).toList();

    Set<int> countedPages = {};

    for (var report in filteredReports) {
      int startSurah = int.parse(report['start_surah_id'].toString());
      int startAyah = int.parse(report['start_ayah'].toString());
      int endSurah = int.parse(report['end_surah_id'].toString());
      int endAyah = int.parse(report['end_ayah'].toString());

      int startPage = quran.getPageNumber(startSurah, startAyah);
      int endPage = quran.getPageNumber(endSurah, endAyah);

      for (int page = startPage; page <= endPage; page++) {
        countedPages.add(page);
      }
    }

    return countedPages.length;
  }

  Future<List<Map<String, dynamic>>> _fetchDailyReports() async {
    if (selectedPlan == null) return [];

    final reports = await reportController.reportData.getReportsBetweenDates(
        widget.studentId,
        selectedPlan!.startDate ?? '',
        selectedPlan!.endDate ?? '');

    return reports
        .where((report) =>
            report['type'].toString() ==
            (selectedPlan!.planType == "0" ? "1" : "2"))
        .map((report) {
      return {
        'date': report['date']?.toString() ?? '-',
        'type': report['type'].toString() == "1" ? "حفظ" : "مراجعه" ?? '-',
        'from': report['start_surah_id'] != null
            ? 'سورة ${quran.getSurahNameArabic(int.parse(report['start_surah_id'].toString()))} - آية ${report['start_ayah']?.toString() ?? '-'}'
            : '-',
        'to': report['end_surah_id'] != null
            ? 'سورة ${quran.getSurahNameArabic(int.parse(report['end_surah_id'].toString()))} - آية ${report['end_ayah']?.toString() ?? '-'}'
            : '-',
        'notes': report['notes']?.toString() ?? '-',
      };
    }).toList();
  }

  void _shareProgressViaWhatsApp() async {
    if (widget.plans.isEmpty) {
      Get.snackbar('تنبيه', 'لا توجد خطط للمشاركة');
      return;
    }

    // بناء نص يحتوي تفاصيل جميع الخطط
    StringBuffer plansText = StringBuffer();
    plansText.writeln('تقرير تقدم الطالب: ${widget.studentName}');
    plansText.writeln('\nتفاصيل جميع الخطط:\n');

    for (var plan in widget.plans) {
      setState(() {
        selectedPlan = plan as PlanMod?;
      });
      final requiredPages = await _calculateReverseProgress();
      final completedPages = await _calculateCompletedPages();
      final percentage = requiredPages > 0
          ? ((completedPages / requiredPages) * 100).round()
          : 0;

      plansText
          .writeln("نوع الخطة: ${plan.planType == '0' ? 'حفظ' : 'مراجعة'}");
      plansText.writeln(
          "من سورة: ${quran.getSurahNameArabic(int.parse(plan.fromSura ?? '1'))} - آية: ${plan.fromAyah}");
      plansText.writeln(
          "إلى سورة: ${quran.getSurahNameArabic(int.parse(plan.toSura ?? '1'))} - آية: ${plan.toAyah}");
      plansText.writeln(
          "المدة: من ${formatDate(plan.startDate)} إلى ${formatDate(plan.endDate)}");

      plansText.writeln('''
✅ الأوجه المطلوبة: $requiredPages
📖 الأوجه المنجزة: $completedPages
📊 نسبة التقدم: $percentage%
''');
      plansText.writeln('---------------------------------\n');
    }

    final encodedText = Uri.encodeComponent(plansText.toString());
    final whatsappUrl = "https://wa.me/?text=$encodedText";

    await launch(whatsappUrl);
  }

  String formatDate(String? date) {
    const zeroWidthSpace = '\u200B';
    return date!.replaceAll('-', '$zeroWidthSpace-');
  }
}
