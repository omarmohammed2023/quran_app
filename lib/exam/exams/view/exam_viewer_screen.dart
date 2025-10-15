import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constant/color.dart';
import '../../../daily_report/data/model/surahs.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../controller/exam_controller.dart';
import 'ExamDetailsScreen.dart';
import 'exam_details_screen.dart';
import 'exam_screen.dart';

class ExamViewerScreen extends StatefulWidget {
  const ExamViewerScreen({super.key});
  @override
  State<ExamViewerScreen> createState() => _ExamViewerScreenState();
}

class _ExamViewerScreenState extends State<ExamViewerScreen>
    with SingleTickerProviderStateMixin {
  final ExamController controller = Get.put(ExamController());
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    controller.fetchExams();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        centerTitle: true,
        title: const Text('سجل الاختبارات'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
                icon: Icon(
                  Icons.person,
                  color: Colors.white,
                ),
                child: Text(
                  'حسب الطلاب',
                  style: TextStyle(color: Colors.white),
                )),
            Tab(
              icon: Icon(
                Icons.group,
                color: Colors.white,
              ),
              child: Text(
                'حسب الطلاب',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          indicatorColor: Colors.white,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchExams(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.exams.isEmpty) {
                return _buildEmptyState();
              }

              return TabBarView(
                controller: _tabController,
                children: [
                  _buildStudentExamsView(),
                  _buildSessionExamsView(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.assignment, size: 50, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('لا توجد اختبارات مسجلة بعد',
              style: TextStyle(fontSize: 18, color: Colors.grey)),
          TextButton(
            onPressed: () => Get.to(() => ExamScreen()),
            child: const Text('إضافة اختبار جديد'),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentExamsView() {
    // تجميع الاختبارات حسب الطالب
    final studentsExams = <String, List<dynamic>>{};
    for (var exam in controller.exams) {
      final studentId = exam['student_id'].toString();
      if (!studentsExams.containsKey(studentId)) {
        studentsExams[studentId] = [];
      }
      studentsExams[studentId]!.add(exam);
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              // اختيار الحلقة
              Obx(() => CustomDropdown(
                    label: "اسم الحلقة",
                    selectedItem: controller.selectedSession.value.isEmpty
                        ? null
                        : controller.selectedSession.value,
                    items: controller.sessions.map((session) {
                      return DropdownMenuItem<String>(
                        value: session['session_id'].toString(),
                        child: Text(session['session_name']),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      controller.selectedSession.value = value ?? "";

                      await controller.fetchStudentsBySessionId(value!);
                      controller.selectedStudent.value = "";
                      // من الأفضل إعادة تحميل الطلاب حسب الحلقة المختارة إذا لزم الأمر
                    },
                  )),
              const SizedBox(height: 16),
              // اختيار الطالب
              Obx(() => CustomDropdown(
                    label: "اسم الطالب",
                    selectedItem: controller.selectedStudent.value.isEmpty
                        ? null
                        : controller.selectedStudent.value,
                    items: controller.studentsFilter.map((student) {
                      return DropdownMenuItem<String>(
                        value: student['student_id'].toString(),
                        child: Text(student['student_name']),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      controller.selectedStudent.value = value ?? "";
                      await controller.getStudentExamDetails();
                      // بعد جلب البيانات سيتم تحديث Rx داخل الكونترولر
                    },
                  )),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Get.dialog(
                        const Center(child: CircularProgressIndicator()));
                    await controller.generateSessionExamPdfReport(
                      sessionExams: controller.studentExams,
                    );
                    Get.back();
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("PDF"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // عرض جدول الاختبارات للطالب المختار
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.studentExams.isEmpty) {
                return const Center(child: Text('لا توجد بيانات اختبار'));
              }

              // القوائم الثلاث
              final exams =
                  (controller.studentExams); // ← هي نفسها الجاهزة بعد الدمج
              const headerStyle = TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              );

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  border: TableBorder(
                    horizontalInside:
                        const BorderSide(color: Colors.grey, width: 1),
                    verticalInside:
                        const BorderSide(color: Colors.grey, width: 1),
                    top: const BorderSide(color: Colors.grey, width: 1),
                    bottom: const BorderSide(color: Colors.grey, width: 1),
                    left: const BorderSide(color: Colors.grey, width: 1),
                    right: const BorderSide(color: Colors.grey, width: 1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  columnSpacing: 18,
                  columns: const [
                    DataColumn(label: Text('نوع الاختبار', style: headerStyle)),
                    DataColumn(label: Text('التاريخ', style: headerStyle)),
                    DataColumn(label: Text('من آية', style: headerStyle)),
                    DataColumn(label: Text('إلى آية', style: headerStyle)),
                    DataColumn(label: Text('التفاصيل', style: headerStyle)),
                  ],
                  rows: exams.asMap().entries.map<DataRow>((entry) {
                    final index = entry.key;
                    final exam = entry.value;

                    // بيانات أساسية
                    final examType = exam['type_name'] ?? '-';
                    final examDate =
                        '${exam['exam_date']} - ${exam['exam_month']}';

                    final fromAyah =
                        '${DataQuran.getSurahName(exam['start_surah_id'])} - ${exam['start_ayah']}';
                    final toAyah =
                        '${DataQuran.getSurahName(exam['end_surah_id'])} - ${exam['end_ayah']}';

                    // لون الصف المتناوب
                    final rowColor = index.isEven
                        ? AppColor.primaryColor.withOpacity(0.15)
                        : Colors.white;

                    return DataRow(
                      color: WidgetStateProperty.resolveWith<Color>(
                          (_) => rowColor),
                      cells: [
                        DataCell(Text(examType)),
                        DataCell(Text(examDate)),
                        DataCell(Text(fromAyah)),
                        DataCell(Text(toAyah)),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.arrow_forward,
                                color: Colors.blue),
                            onPressed: () => Get.to(() =>
                                ExamDetailsScreenView(exam)), // شاشة التفاصيل
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionExamsView() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // اختيار الحلقة
            Obx(() => CustomDropdown(
                  label: "اسم الحلقة",
                  selectedItem:
                      controller.selectedSessionByViewerSession.value.isEmpty
                          ? null
                          : controller.selectedSessionByViewerSession.value,
                  items: controller.sessions.map((session) {
                    return DropdownMenuItem<String>(
                      value: session['session_id'].toString(),
                      child: Text(session['session_name']),
                    );
                  }).toList(),
                  onChanged: (value) async {
                    controller.selectedSessionByViewerSession.value =
                        value ?? "";
                    controller.filteredExams.clear();
                    await controller.getSessionExamDetails();
                  },
                )),
            const SizedBox(height: 16),

            // الفلاتر وغيرها داخل ScrollView
            Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown(
                          label: "فلترة حسب",
                          selectedItem: controller.selectedFilterType.value,
                          items: const [
                            DropdownMenuItem(
                                value: 'all', child: Text('عرض الكل')),
                            DropdownMenuItem(
                                value: 'date_range',
                                child: Text('بين تاريخين')),
                          ],
                          onChanged: (value) {
                            controller.selectedFilterType.value =
                                value ?? 'all';
                            // controller.applyFilters();
                          },
                        ),
                      ),
                    ],
                  ),
                  if (controller.selectedFilterType.value == 'date_range')
                    Column(
                      children: [
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Flexible(
                              child: _buildDateField(
                                label: "التاريخ من",
                                controller: controller.startDateController,
                                onTap: () => controller.selectDate(
                                    context, controller.startDateController),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: _buildDateField(
                                label: "التاريخ إلى",
                                controller: controller.endDateController,
                                onTap: () => controller.selectDate(
                                    context, controller.endDateController),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => controller.applyFilters(),
                                icon: const Icon(Icons.search),
                                label: const Text("بحث"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColor.primaryColor,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                ],
              );
            }),
            const SizedBox(height: 16),

            // زر PDF
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      Get.dialog(
                          const Center(child: CircularProgressIndicator()));
                      await controller.generateSessionExamPdfReport(
                        sessionExams: controller.filteredExams.isNotEmpty
                            ? controller.filteredExams
                            : controller.sessionExams,
                      );
                      Get.back();
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("PDF"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // عرض جدول الاختبارات
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final examsToShow = controller.filteredExams.isNotEmpty
                  ? controller.filteredExams
                  : controller.sessionExams;

              if (examsToShow.isEmpty) {
                return const Center(child: Text('لا توجد اختبارات متاحة'));
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _buildExamDataTable(examsToShow),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: CustomTextFormAuth(
          hintText: label,
          labelText: label,
          icondata: Icons.calendar_today,
          myController: controller,
          valid: (value) {
            if (value!.isEmpty) return 'يرجى تحديد $label';
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildExamDataTable(List examsToShow) {
    return DataTable(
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
      horizontalMargin: 10,
      dataRowHeight: 60,
      headingRowHeight: 50,
      columns: const [
        DataColumn(
          label: Text(
            'م',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 14),
          ),
          numeric: true,
        ),
        DataColumn(
          label: Text(
            'اسم الطالب',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 14),
          ),
        ),
        DataColumn(
          label: Text(
            'نوع الاختبار',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 14),
          ),
        ),
        DataColumn(
          label: Text(
            'التاريخ',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 14),
          ),
        ),
        DataColumn(
          label: Text(
            'التقييم',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 14),
          ),
        ),
        DataColumn(
          label: Text(
            'التفاصيل',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 14),
          ),
        ),
      ],
      rows: examsToShow.asMap().entries.map((entry) {
        final index = entry.key;
        final exam = entry.value;

        final fromAyah =
            '${DataQuran.getSurahName(exam['start_surah_id'])}:${exam['start_ayah']}';
        final toAyah =
            '${DataQuran.getSurahName(exam['end_surah_id'])}:${exam['end_ayah']}';

        final rowColor =
            index % 2 == 0 ? Colors.orange.withOpacity(0.1) : Colors.white;

        return DataRow(
          color: WidgetStateProperty.resolveWith<Color>(
            (Set<WidgetState> states) => rowColor,
          ),
          cells: [
            DataCell(Center(
                child: Text(
              (index + 1).toString(),
              style: const TextStyle(fontSize: 14),
            ))),
            DataCell(Text(
              exam['student_name'] ?? 'غير معروف',
              style: const TextStyle(fontSize: 14),
            )),
            DataCell(Text(
              exam['type_name'] ?? '-',
              style: const TextStyle(fontSize: 14),
            )),
            DataCell(Text(
              exam['exam_date'] ?? '-',
              style: const TextStyle(fontSize: 14),
            )),
            DataCell(Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('من $fromAyah', style: const TextStyle(fontSize: 13)),
                Text('إلى $toAyah', style: const TextStyle(fontSize: 13)),
              ],
            )),
            DataCell(
              IconButton(
                icon: const Icon(Icons.arrow_forward, color: Colors.blue),
                onPressed: () {
                  Get.to(() => ExamDetailsScreenView(exam));
                },
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Color _getScoreColor(double score, double maxScore) {
    if (maxScore == 0) return Colors.grey;
    double percentage = score / maxScore;
    if (percentage >= 0.8) return Colors.green;
    if (percentage >= 0.5) return Colors.orange;
    return Colors.red;
  }

// دالة مساعدة لاختيار التاريخ
  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('ar', 'SA'),
    );
    if (picked != null) {
      controller.text =
          controller.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Widget _buildExamTile(Map<String, dynamic> exam) {
    final questions = exam['questions'] ?? [];
    final examTypeName =
        controller.getExamTypeNameById(exam['exam_type_id'].toString());

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text('نوع الاختبار: $examTypeName'),
            subtitle:
                Text('التاريخ: ${exam['exam_date']} - ${exam['exam_month']}'),
            trailing: Chip(
              label: Text(questions.length.toString()),
              backgroundColor: Colors.blue.shade100,
            ),
          ),
          ...questions.map<Widget>((q) {
            final criteria = q['criteria_results'] ?? [];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'السؤال ${q['question_number']}: ${q['surah_name'] ?? "-"} - آية ${q['ayah_number']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...criteria.map<Widget>((c) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Expanded(
                                child: Text('${c['criterion_name'] ?? "-"}')),
                            Chip(
                              label: Text('${c['error_count']} أخطاء'),
                              backgroundColor: Colors.red.shade100,
                            ),
                          ],
                        ),
                      )),
                  const Divider(),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  void _filterExams(String query) {
    // يمكنك تنفيذ وظيفة البحث هنا حسب احتياجاتك
    // ستحتاج إلى إضافة دالة بحث في الكونترولر
  }
}
