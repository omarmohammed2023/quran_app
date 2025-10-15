import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/exam/exams/controller/exam_controller.dart';
import '../../../daily_report/data/model/surahs.dart';

class ExamDetailsScreenView extends StatelessWidget {
  final Map<String, dynamic> exam;
  ExamDetailsScreenView(this.exam, {super.key});
  ExamController examController = Get.find<ExamController>();

  @override
  Widget build(BuildContext context) {
    final questions = (exam['questions'] as List?) ?? [];
    final studentName = examController.students.firstWhere(
      (data) => data['student_id'].toString() == exam['student_id'].toString(),
      orElse: () => {'student_name': 'غير معروف'},
    )['student_name'];

    final examDate = exam['exam_date'] ?? '--';
    final examType = exam['exam_type_name'] ?? '--';

    // حساب الدرجة الكاملة لسؤال واحد (نفترض أن جميع الأسئلة لها نفس الدرجة الكاملة)
    double singleQuestionFullMark = 0;
    if (questions.isNotEmpty && questions[0]['evaluations'] != null) {
      for (var eval in questions[0]['evaluations']) {
        singleQuestionFullMark += (eval['full_mark'] ?? 10).toDouble();
      }
    }

    // حساب مجموع الأخطاء الكلي
    double totalDeductions = 0;
    double totalErrors = 0;
    for (var q in questions) {
      final evals = (q['evaluations'] as List?) ?? [];
      for (var eval in evals) {
        double deductionValue = (eval['deduction_value'] ?? 1).toDouble();
        int errors = eval['error_count'] ?? 0;
        totalDeductions += errors * deductionValue;
        totalErrors += errors;
      }
    }

    // حساب الدرجة النهائية
    double examFullMark = singleQuestionFullMark * questions.length;
    double finalScore = max(0, examFullMark - totalDeductions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الاختبار'),
        backgroundColor: AppColor.primaryColor,
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header Card
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: AppColor.primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        studentName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoItem(Icons.calendar_today, examDate),
                      _buildInfoItem(Icons.assignment, examType),
                      _buildInfoItem(
                        Icons.library_books,
                        '${questions.length} أسئلة',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // عرض المجموع الكلي بالطريقة الجديدة
                  _buildTotalScoreCard(
                    finalScore,
                    examFullMark,
                    totalErrors,
                    singleQuestionFullMark,
                  ),
                ],
              ),
            ),
          ),

          // Questions List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: questions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final q = questions[index];
                final evals = (q['evaluations'] as List?) ?? [];
                final surahName = DataQuran.getSurahName(q['surah_id']);

                // حساب أخطاء السؤال
                double questionDeductions = 0;
                double questionErrors = 0;
                for (var eval in evals) {
                  double deductionValue =
                      (eval['deduction_value'] ?? 1).toDouble();
                  int errors = eval['error_count'] ?? 0;
                  questionDeductions += errors * deductionValue;
                  questionErrors += errors;
                }

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColor.primaryColor.withOpacity(0.2),
                      child: Text('${index + 1}',
                          style: TextStyle(color: AppColor.primaryColor)),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'سورة $surahName - آية ${q['ayah_number']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container
                            // عرض أخطاء السؤال فقط
                            (
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColor.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${questionErrors.toInt()} أخطاء',
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      'خصم ${questionDeductions.toStringAsFixed(1)} درجة',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: evals
                              .map((ev) => _buildEvaluationItem(ev))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildEvaluationItem(Map<String, dynamic> eval) {
    double deductionValue = (eval['deduction_value'] ?? 1).toDouble();
    int errors = eval['error_count'] ?? 0;
    double totalDeduction = errors * deductionValue;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              eval['criterion_description'] ?? '--',
              style: const TextStyle(fontSize: 15),
            ),
          ),
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getErrorCountColor(errors),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$errors أخطاء',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'خصم ${totalDeduction.toStringAsFixed(1)}',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalScoreCard(
    double finalScore,
    double examFullMark,
    double totalErrors,
    double singleQuestionFullMark,
  ) {
    double percentage =
        examFullMark > 0 ? (finalScore / examFullMark) * 100 : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('الدرجة الكاملة:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                singleQuestionFullMark.toStringAsFixed(0),
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('إجمالي الخصم:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                (examFullMark - finalScore).toStringAsFixed(0),
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('المجموع:',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red)),
              Text(
                (singleQuestionFullMark - (examFullMark - finalScore))
                    .toStringAsFixed(0),
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('النسبة المئوية:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  )),
              Text(
                '(${percentage.toStringAsFixed(1)}%)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _getPercentageColor(percentage),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getErrorCountColor(int count) {
    if (count == 0) return Colors.green;
    if (count <= 2) return Colors.orange;
    return Colors.red;
  }

  Color _getPercentageColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}
