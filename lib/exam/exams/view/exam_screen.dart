import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/exam/exams/controller/exam_controller.dart';
import 'package:system_quran/core/constant/color.dart';

import '../../../daily_report/data/model/surahs.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import 'exam_details_screen.dart';

class ExamScreen extends StatelessWidget {
  final ExamController controller = Get.put(ExamController());

  ExamScreen({super.key});
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إدارة الاختبارات"),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Form(
        key: formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSessionAndStudentDropdowns(),
                      const SizedBox(height: 20),
                      _buildBasicInfoForm(),
                      const SizedBox(height: 20),
                      // _buildEvaluationDetails(),
                    ],
                  ),
                ),
              ),
              _buildStartExamButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionAndStudentDropdowns() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "اختيار الحلقة والطالب",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Obx(() => CustomDropdown(
              label: "الحلقة",
              selectedItem: controller.selectedSessionId.value.isEmpty
                  ? null
                  : controller.selectedSessionId.value,
              items: controller.sessions.map((session) {
                return DropdownMenuItem<String>(
                  value: session['session_id'].toString(),
                  child: Text(session['session_name']),
                );
              }).toList(),
              onChanged: (newValue) {
                controller.selectedSessionId.value = newValue!;
                controller.fetchStudentsBySessionId(newValue);
                controller.selectedStudentId.value = '';
              },
            )),
        const SizedBox(height: 10),
        Obx(() => CustomDropdown(
              label: "اسم الطالب",
              selectedItem: controller.selectedStudentId.value.isEmpty
                  ? null
                  : controller.selectedStudentId.value,
              items: controller.studentsFilter.map((student) {
                return DropdownMenuItem<String>(
                  value: student['student_id'].toString(),
                  child: Text(student['student_name']),
                );
              }).toList(),
              onChanged: (value) {
                controller.selectedStudentId.value = value!;
              },
            )),
      ],
    );
  }

  Widget _buildBasicInfoForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "البيانات الأساسية",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Obx(() => CustomDropdown(
              label: "نوع الاختبار",
              selectedItem: controller.selectedExamTypeId.value.isEmpty
                  ? null
                  : controller.selectedExamTypeId.value,
              items: controller.examTypes.map((type) {
                return DropdownMenuItem<String>(
                  value: type['exam_type_id'].toString(),
                  child: Text(type['type_name']),
                );
              }).toList(),
              onChanged: (value) {
                controller.selectedExamTypeId.value = value!;
              },
            )),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => controller.selectDate(Get.context!, controller.examDate),
          child: AbsorbPointer(
            child: CustomTextFormAuth(
              hintText: "تاريخ الاختبار",
              labelText: "تاريخ الاختبار",
              icondata: Icons.calendar_today,
              myController: controller.examDate,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال تاريخ الاختبار';
                }
                return null;
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Obx(() => CustomDropdown(
              label: "شهر الاختبار",
              selectedItem: controller.examMonth.value.isEmpty
                  ? null
                  : controller.examMonth.value,
              items: controller.months.map((month) {
                return DropdownMenuItem<String>(
                  value: month,
                  child: Text(month),
                );
              }).toList(),
              onChanged: (value) {
                controller.examMonth.value = value!;
              },
            )),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(() => CustomDropdown(
                    label: "من السورة",
                    selectedItem: controller.selectedStartSurahId.value.isEmpty
                        ? null
                        : controller.selectedStartSurahId.value,
                    items: DataQuran.surahs.map((surah) {
                      return DropdownMenuItem<String>(
                        value: surah["id"].toString(), // استخدام رقم السورة
                        child: Text(surah["name"] as String),
                      );
                    }).toList(),
                    onChanged: (value) {
                      controller.selectedStartSurahId.value = value!;
                      controller.updateForAyatList(
                          int.parse(controller.selectedStartSurahId.value));
                      controller.selectedEndSurahId.value = value;
                      controller.updateToAyatList(
                          int.parse(controller.selectedEndSurahId.value));
                    },
                  )),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(() => CustomDropdown(
                    label: "من الآية",
                    selectedItem: controller.selectedStartAyah.value.isEmpty
                        ? null
                        : controller.selectedStartAyah.value,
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
                      controller.selectedStartAyah.value = value!;
                    },
                  )),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(() => CustomDropdown(
                    label: "إلى السورة",
                    selectedItem: controller.selectedEndSurahId.value.isEmpty
                        ? null
                        : controller.selectedEndSurahId.value,
                    items: DataQuran.surahs.map((surah) {
                      return DropdownMenuItem<String>(
                        value: surah["id"].toString(), // استخدام رقم السورة
                        child: Text(surah["name"] as String),
                      );
                    }).toList(),
                    onChanged: (value) {
                      controller.selectedEndSurahId.value = value!;
                      controller.updateToAyatList(
                          int.parse(controller.selectedEndSurahId.value));
                    },
                  )),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Obx(
              () => CustomDropdown(
                label: "إلى الآية",
                selectedItem: controller.selectedEndAyah.value.isEmpty
                    ? null
                    : controller.selectedEndAyah.value,
                items: controller.ayatToList.map((aya) {
                  return DropdownMenuItem<String>(
                    value: aya['number'],
                    child: Text(
                      aya['text']!,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  controller.selectedEndAyah.value = value!;
                },
              ),

              ///
            ))
          ],
        ),
      ],
    );
  }

  Widget _buildEvaluationDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "تفاصيل التقييم",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Obx(() {
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.evaluationDetails.length,
            itemBuilder: (context, index) {
              final detail = controller.evaluationDetails[index];
              final criterionName =
                  detail['criterion_name'] ?? 'غير محدد'; // التحقق من القيمة
              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      criterionName,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle,
                              color: Colors.red),
                          onPressed: () {
                            controller.decreaseErrorCount(index);
                          },
                        ),
                        Text(
                          "${detail['error_count'] ?? 0}", // التحقق من القيمة
                          style: const TextStyle(fontSize: 16),
                        ),
                        IconButton(
                          icon:
                              const Icon(Icons.add_circle, color: Colors.green),
                          onPressed: () {
                            controller.increaseErrorCount(index);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        }),
        const SizedBox(height: 10),
        //   Center(
        //     child: ElevatedButton.icon(
        //       onPressed: () {
        //         controller.addEvaluationDetail();
        //       },
        //       icon: const Icon(Icons.add),
        //       label: const Text("إضافة معيار"),
        //       style: ElevatedButton.styleFrom(
        //         backgroundColor: AppColor.primaryColor,
        //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        //         shape: RoundedRectangleBorder(
        //           borderRadius: BorderRadius.circular(10),
        //         ),
        //       ),
        //     ),
        //   ),
      ],
    );
  }

  Widget _buildStartExamButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () {
          if (!formKey.currentState!.validate()) {
            Get.snackbar(
              "خطأ",
              "يرجى تعبئة جميع الحقول بشكل صحيح قبل بدء الاختبار",
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          } else {
            Get.to(() => ExamDetailsScreen(
                  studentName: controller
                      .getStudentNameById(controller.selectedStudentId.value),
                  examType: controller
                      .getExamTypeNameById(controller.selectedExamTypeId.value),
                  criteriaList: controller.evaluationDetails,
                  allSurahs: DataQuran.surahs
                      .where((surah) {
                        int start =
                            int.parse(controller.selectedStartSurahId.value);
                        int end =
                            int.parse(controller.selectedEndSurahId.value);
                        int surahId = int.parse(surah['id'].toString());
                        return surahId >= start && surahId <= end;
                      })
                      .map<String>((surah) => surah['id'].toString())
                      .toList(),
                ));
          }
        },
        icon: const Icon(Icons.play_arrow),
        label: const Text("بدء الاختبار"),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
