import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/exam/exams/controller/exam_controller.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../../daily_report/data/model/surahs.dart';
import '../../../techer/view/widget/custom_dropdown.dart';

class ExamDetailsScreen extends StatefulWidget {
  final String studentName;
  final String examType;
  final RxList<Map<String, dynamic>> criteriaList;
  final List<String> allSurahs;
  final Map<String, List<int>>? surahAyahs;

  const ExamDetailsScreen({
    required this.studentName,
    required this.examType,
    required this.criteriaList,
    required this.allSurahs,
    this.surahAyahs,
    super.key,
  });

  @override
  State<ExamDetailsScreen> createState() => _ExamDetailsScreenState();
}

class _ExamDetailsScreenState extends State<ExamDetailsScreen> {
  final ExamController controller = Get.find();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String? selectedSurah;
  int? selectedAyah;
  bool showCriteria = false;

  List<Map<String, dynamic>> tempAnswers = [];
  bool showQuestionForm = true;
  bool showButtonNewQuestion = false;

  @override
  void initState() {
    super.initState();
    selectedSurah = null;
    selectedAyah = null;
    showCriteria = false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => await _showExitConfirmationDialog(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("تفاصيل الاختبار"),
          centerTitle: true,
          backgroundColor: AppColor.primaryColor,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  if (showQuestionForm) ...[
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: Colors.white,
                      child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 20),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.0),
                                    child: Text(
                                      "السورة: ",
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.primaryColor),
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.0),
                                    child: Text(
                                      "الآية: ",
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.primaryColor),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4.0),
                                      child: _buildSurahDropdown(),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4.0),
                                      child: _buildAyahDropdown(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )),
                    ),
                    if (showButtonNewQuestion) ...[
                      const SizedBox(height: 20),
                      _buildStartTestButton(),
                    ],
                  ],
                  if (showCriteria) ...[
                    const SizedBox(height: 20),
                    _buildCriteriaForm(),
                  ],
                  const SizedBox(height: 20),
                  _buildResultsTable(),
                  const SizedBox(height: 20),
                  _buildFinalSaveButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                "اسم الطالب : ",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent.withOpacity(0.8),
                ),
              ),
              Text(
                widget.studentName,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    overflow: TextOverflow.visible),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSurahDropdown() {
    return Obx(() => CustomDropdown(
          label: "اختر السورة",
          selectedItem: controller.selectedCheckSurahId.value.isEmpty
              ? null
              : controller.selectedCheckSurahId.value,
          items: DataQuran.surahs
              .where(
                  (surah) => widget.allSurahs.contains(surah["id"].toString()))
              .map((surah) {
            return DropdownMenuItem<String>(
              value: surah["id"].toString(),
              child: Text(surah["name"] as String),
            );
          }).toList(),
          onChanged: (value) {
            controller.selectedCheckSurahId.value = value!;
            controller.updateCheckAyatList(
                int.parse(controller.selectedCheckSurahId.value));
            controller.selectedCheckAyah.value = '';
            setState(() {
              selectedSurah = value;
              selectedAyah = null;
              showCriteria = false;
            });
          },
        ));
  }

  Widget _buildAyahDropdown() {
    return Obx(() => CustomDropdown(
          label: "اختر الآية",
          selectedItem: controller.selectedCheckAyah.value.isEmpty
              ? null
              : controller.selectedCheckAyah.value,
          items: controller.ayatForList.map((ayah) {
            return DropdownMenuItem<String>(
              value: ayah['number'],
              child: Text(
                ayah['text']!,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
          onChanged: (value) {
            controller.selectedCheckAyah.value = value!;
            setState(() {
              selectedAyah = int.tryParse(value);
              showCriteria = false;
              showButtonNewQuestion = true;
            });
          },
        ));
  }

  Widget _buildStartTestButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            setState(() {
              showCriteria = true;
              showQuestionForm = false;
              showButtonNewQuestion = false; // إخفاء زر السؤال الجديد
            });
          }
          // إظهار نموذج السؤال عند البدء بسؤال جديد
        },
        icon:
            const Icon(Icons.add_circle_outline, size: 26, color: Colors.white),
        label: const Text(
          "سؤال جديد",
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.primaryColor,
          minimumSize: const Size(220, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: AppColor.primaryColor.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildCriteriaForm() {
    List<int> errorCounts = List.filled(widget.criteriaList.length, 0);
    List<double> remainingMarks =
        widget.criteriaList.map((c) => c['full_mark'] as double).toList();
    widget.criteriaList.map((c) => c['deduction_value'] as double).toList();

    return StatefulBuilder(
      builder: (context, setStateSB) {
        double totalFullMark = widget.criteriaList
            .fold(0, (sum, c) => sum + (c['full_mark'] as double));
        double totalRemaining = remainingMarks.fold(0, (sum, m) => sum + m);
        double totalDeductions = totalFullMark - totalRemaining;

        return Card(
          elevation: 5,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "تقييم الأداء",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColor.primaryColor),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          controller.selectedCheckSurahId.value = '';
                          controller.selectedCheckAyah.value = '';
                          showCriteria = false;
                          showQuestionForm = true;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const SizedBox(height: 10),
                ...List.generate(widget.criteriaList.length, (i) {
                  final c = widget.criteriaList[i];
                  final fullMark = c['full_mark'] as double;
                  final deductionValue = c['deduction_value'] as double;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                c['description'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                            Text(
                              "${(remainingMarks[i]).toString()}/${(fullMark).toStringAsFixed(1)}",
                              style: TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "قيمة الخصم لكل خطأ: ${deductionValue.toStringAsFixed(1)}",
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.grey),
                            ),
                            Text(
                              "إجمالي الخصم: ${(errorCounts[i] * deductionValue).toStringAsFixed(1)}",
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.red),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            /// زر الإنقاص
                            Expanded(
                              child: IconButton(
                                icon: const Icon(Icons.remove_circle,
                                    size: 30, color: Colors.red),
                                onPressed: () {
                                  setStateSB(() {
                                    if (errorCounts[i] > 0) {
                                      errorCounts[i]--;
                                      remainingMarks[i] = (fullMark -
                                              (errorCounts[i] * deductionValue))
                                          .clamp(0, fullMark);
                                    }
                                  });
                                },
                              ),
                            ),

                            /// عداد الأخطاء
                            Container(
                              width: 50,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: Colors.grey.shade300, width: 1.5),
                              ),
                              child: Text(
                                errorCounts[i].toString(),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),

                            /// زر الزيادة
                            Expanded(
                              child: IconButton(
                                icon: const Icon(Icons.add_circle,
                                    size: 30, color: Colors.green),
                                onPressed: () {
                                  setStateSB(() {
                                    errorCounts[i]++;
                                    remainingMarks[i] = (fullMark -
                                            (errorCounts[i] * deductionValue))
                                        .clamp(0, fullMark);
                                  });
                                },
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                }),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final surahName = DataQuran.surahs.firstWhere((surah) =>
                          surah['id'].toString() == selectedSurah)['name'];

                      final result = {
                        'surah_id': selectedSurah,
                        'surah_name': surahName,
                        'ayah_number': selectedAyah,
                        'ayah_text': controller.ayatForList.firstWhere((ayah) =>
                            ayah['number'] ==
                            controller.selectedCheckAyah.value)['text'],
                        'criteria': List.generate(
                            widget.criteriaList.length,
                            (i) => {
                                  'id': widget.criteriaList[i]['id'],
                                  'name': widget.criteriaList[i]['description'],
                                  'full_mark': widget.criteriaList[i]
                                      ['full_mark'],
                                  'deduction_value': widget.criteriaList[i]
                                      ['deduction_value'],
                                  'remaining_mark': remainingMarks[i],
                                  'error_count': errorCounts[i],
                                  'total_deduction': (errorCounts[i] *
                                      widget.criteriaList[i]
                                          ['deduction_value']),
                                }),
                        'total_full_mark': totalFullMark,
                        'total_remaining_mark': totalRemaining,
                        'total_deductions': totalDeductions,
                        'date': DateTime.now().toIso8601String(),
                      };
                      final newQuestion = {
                        'question_number': controller.currentQuestionNumber,
                        'surah_id':
                            selectedSurah, // سيتحول إلى int في دالة saveExam
                        'ayah_number':
                            selectedAyah, // سيتحول إلى int في دالة saveExam
                        'criteria_results': List.generate(
                          widget.criteriaList.length,
                          (i) => {
                            'id': widget.criteriaList[i]
                                ['criterion_id'], // تأكد أنه رقم
                            'error_count': errorCounts[i], // تأكد أنه رقم
                          },
                        ),
                      };
                      setState(() {
                        controller.currentQuestionNumber++;
                        controller.questionsList.add(newQuestion);
                        controller.examResults.add(result);
                        showCriteria = false;
                        selectedAyah = null;
                        selectedSurah = null;
                        showQuestionForm = true;
                        controller.selectedCheckSurahId.value = '';
                        controller.selectedCheckAyah.value = '';
                        controller.ayatForList.clear(); // إفراغ قائمة الآيات
                        _formKey.currentState?.reset();
                      });
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text(
                      "حفظ نتائج السؤال ",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor2,
                      minimumSize: const Size(220, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      shadowColor: AppColor.primaryColor.withOpacity(0.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultsTable() {
    if (controller.examResults.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            "لا توجد نتائج بعد. أضف سؤالاً جديداً.",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ),
      );
    }

    // حساب الدرجة الكلية القصوى (مجموع درجات جميع الأسئلة)
    final double maxPossibleScore = widget.criteriaList.fold(
        0.0, (sum, criterion) => sum + (criterion['full_mark'] as double));
    // حساب إجمالي الخصومات (مجموع الأخطاء من جميع الأسئلة)
    final double totalDeductions = controller.examResults
        .fold(0, (sum, r) => sum + (r['total_deductions'] as double));

    // حساب الدرجة النهائية
    final double finalScore = maxPossibleScore - totalDeductions;

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Text(
              "ملخص النتائج",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.examResults.length,
              separatorBuilder: (context, idx) => SizedBox.shrink(),
              itemBuilder: (context, index) {
                final result = controller.examResults[index];
                return ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  // contentPadding: EdgeInsets.zero,
                  leading: IconButton(
                    icon: Icon(Icons.cancel, color: Colors.red, size: 30),
                    onPressed: () => _showDeleteDialog(index),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          "سورة ${result['surah_name']} - آية ${result['ayah_number']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.remove,
                                  size: 16, color: Colors.red),
                              const SizedBox(width: 4),
                              Text(
                                "خصم: ${result['total_deductions'].toStringAsFixed(1)}",
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          // عنوان الجدول
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor.withOpacity(0.05),
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10)),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Text(
                                    "المعيار",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Center(
                                    child: Text(
                                      "الأخطاء",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Center(
                                    child: Text(
                                      "الخصم",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // محتوى الجدول
                          ...List.generate(
                            result['criteria'].length,
                            (i) {
                              final crit = result['criteria'][i];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        crit['name'],
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            "${crit['error_count']}",
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Text(
                                          "-${crit['total_deduction'].toStringAsFixed(1)}",
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
            const Divider(),
            Container(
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
                      const Text("عدد الأسئلة:",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("${controller.examResults.length}"),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("الدرجة الكلية القصوى:",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(maxPossibleScore.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("إجمالي الخصومات:",
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold)),
                      Text(totalDeductions.toStringAsFixed(1),
                          style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("الدرجة النهائية:",
                          style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      Text(
                        finalScore.toStringAsFixed(1),
                        style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinalSaveButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: controller.examResults.isEmpty
            ? null
            : () {
                controller.addExam();
              },
        icon: const Icon(
          Icons.add_box,
          size: 30,
          color: Colors.white,
        ),
        label: const Text(
          "حفظ النتائج النهائية ",
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.primaryColor,
          minimumSize: const Size(220, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: AppColor.primaryColor.withOpacity(0.2),
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(int index) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("حذف النتيجة"),
        content: const Text("هل أنت متأكد من حذف هذه النتيجة؟"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                controller.examResults.removeAt(index);
              });
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("حذف"),
          ),
        ],
      ),
    );
  }

  Future<bool> _showExitConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("تأكيد الخروج"),
              content: const Text(
                  "هل أنت متأكد أنك تريد الخروج؟ سيتم فقدان البيانات غير المحفوظة."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("إلغاء"),
                ),
                ElevatedButton(
                  onPressed: () {
                    controller.selectedCheckSurahId.value = '';
                    controller.selectedCheckAyah.value = '';
                    Navigator.of(context).pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryColor,
                  ),
                  child: const Text("تأكيد"),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}
