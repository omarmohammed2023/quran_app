import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/routes.dart';
import 'package:system_quran/daily_report/data/model/surahs.dart';
import '../../../add_stu_to_session/data/model/data_view_model.dart';
import '../../../core/constant/color.dart';
import '../../../student/data/model/student_model.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../controller/dailt_report_controller.dart';
import '../progress_tracking_screen.dart';
import '../widget/internet_status_widget.dart';

class StudentReportEntryTab extends StatelessWidget {
  final StudentDailyReportController controller = Get.find();

  StudentReportEntryTab({super.key});
  @override
  Widget build(BuildContext context) {
    TextStyle s1 = TextStyle(fontWeight: FontWeight.bold, color: AppColor.primaryColor);
    return Scaffold(
        body: Form(
            key: controller.formState,
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  InternetStatusWidget(internetChecker: controller.internetChecker),
                  Obx(() {
                    if (controller.isRepNOTAsync.value == true) {
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          if (controller.internetChecker.isHasConnected.value) {
                            controller.sendStoredReports();
                            controller.checkRepAsync();
                          } else {
                            if (Get.isSnackbarOpen) {
                              Get.snackbar("ملاحظه", "لا يتوفر انترنت حاول مرة اخرى عند توفر الانترنت");
                            }
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange, width: 1.2),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.sync_problem_rounded, color: Colors.orange, size: 26),
                              const SizedBox(width: 12),
                              Text(
                                "يوجد تقارير غير متزامنة - اضغط للمزامنة",
                                style: TextStyle(
                                  color: controller.isReportSending.value
                                      ? Colors.blue[700]
                                      : const Color.fromARGB(255, 94, 86, 86),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3, end: 0),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  Obx(() {
                    // ❌ لم يتم التحضير اليوم بعد
                    if (controller.isNotAttenByDateDay.value == false &&
                        controller.selectSessionReport.value.isNotEmpty) {
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          Get.toNamed(AppRoutes.attendanceScreen);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red, width: 1.2),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.event_busy_rounded, color: Colors.red, size: 26),
                              SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  "لم يتم تحضير الطلاب لهذا اليوم - اضغط لإجراء التحضير الآن",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3, end: 0),
                      );
                    }

                    return const SizedBox.shrink();
                  }),
                  Obx(() {
                    return Column(
                      children: [
                        // زر التبديل بين نوعي القوائم
                        Row(
                          children: [
                            const Text(
                              "اختر الحلقة:",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),

                        GestureDetector(
                            onTap: () => controller.selectDate(context, controller.dateController),
                            child: AbsorbPointer(
                              child: CustomTextFormAuth(
                                hintText: "تاريخ التقرير",
                                labelText: "تاريخ التقرير",
                                icondata: Icons.calendar_today,
                                myController: controller.dateController,
                                valid: (value) {
                                  if (value!.isEmpty) {
                                    return 'يرجى إدخال تاريخ الإضافة';
                                  }
                                  return null;
                                },
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                            )),
                        const SizedBox(height: 10),
                        Obx(() {
                          return CustomDropdown(
                            label: "اسم الحلقة",
                            selectedItem: controller.selectSessionReport.value.isEmpty
                                ? null
                                : controller.selectSessionReport.value,
                            items: controller.sessions.map((stu) {
                              return DropdownMenuItem<String>(
                                value: stu.sessionId,
                                child: Text(stu.sessionName),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              controller.selectSessionReport.value = newValue!;
                              controller.selectSelectedStudentsReport.value = '';
                              controller.getStudentsBySessionId(controller.selectSessionReport.value);
                              controller.checkAttendanceByDateDay(controller.dateController.text, int.parse(newValue));
                            },
                          ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
                        }),
                        const SizedBox(height: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // العنوان وزر التبديل
                            Row(
                              children: [
                                Expanded(
                                  child: Obx(() {
                                    return controller.isMultiSelectMode.value
                                        ? _buildMultiSelectStudentList()
                                        : _buildSingleSelectDropdown();
                                  }),
                                ),
                                const SizedBox(width: 12),
                                Obx(() => IconButton(
                                      key: ValueKey(controller.isMultiSelectMode.value),
                                      icon: Icon(
                                        !controller.isMultiSelectMode.value
                                            ? Icons.checklist_rtl
                                            : Icons.person_outline,
                                        color: AppColor.primaryColor,
                                        size: 28,
                                      ),
                                      onPressed: controller.toggleSelectionMode,
                                      tooltip: controller.isMultiSelectMode.value
                                          ? 'الرجوع إلى اختيار فردي'
                                          : 'التحويل إلى اختيار جماعي',
                                    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0)),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // عرض الطلاب المختارين في الوضع الجماعي
                            Obx(() {
                              if (controller.isMultiSelectMode.value && controller.selectedStudentsIds.isNotEmpty) {
                                return _buildSelectedStudentsChips();
                              }
                              return const SizedBox.shrink();
                            }),

                            const SizedBox(height: 8),

                            // عرض الخطة أو الرسالة
                            Obx(() {
                              if (controller.selectSelectedStudentsReport.value.isEmpty ||
                                  controller.isMultiSelectMode.value) {
                                return const SizedBox();
                              }

                              if (controller.isLoadingPlan.value) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              if (!controller.hasPlan.value) {
                                return Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      const Text(
                                        "لا توجد خطة لهذا الطالب",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Get.toNamed(AppRoutes.planStudentScreen);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColor.primaryColor,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(25),
                                          ),
                                          elevation: 5,
                                        ),
                                        icon: const Icon(Icons.add, color: Colors.white, size: 20),
                                        label: const Text(
                                          "إضافة خطة",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
                              }

                              // إذا كانت هناك خطة
                              return Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      // زر عرض/إخفاء الخطة
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          controller.showStudentPlan.value = !controller.showStudentPlan.value;

                                          if (controller.showStudentPlan.value) {
                                            controller.studentPlan.value = controller.planStudent
                                                .map((plan) => controller.formatPlanText(plan))
                                                .join('\n');
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColor.primaryColor,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(25),
                                          ),
                                          elevation: 5,
                                        ),
                                        icon: Icon(
                                          controller.showStudentPlan.value ? Icons.visibility_off : Icons.visibility,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        label: Text(
                                          controller.showStudentPlan.value ? "إخفاء الخطة" : "عرض الخطة",
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),

                                      // زر متابعة التقدم
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          final selectedStudent = controller.selectedStudentsReport.firstWhereOrNull(
                                              (stu) => stu.studentId == controller.selectSelectedStudentsReport.value);

                                          if (selectedStudent != null) {
                                            Get.to(() => ProgressTrackingScreen(
                                                  studentId: controller.selectSelectedStudentsReport.value,
                                                  studentName: selectedStudent.studentName,
                                                  plans: controller.planStudent,
                                                ));
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColor.primaryColor2,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(25),
                                          ),
                                          elevation: 5,
                                        ),
                                        icon: const Icon(
                                          Icons.track_changes,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        label: const Text(
                                          "متابعة التقدم",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // عرض الخطة كنص
                                  if (controller.showStudentPlan.value)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        controller.studentPlan.value,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                        Obx(() {
                          return Row(
                            children: [
                              Expanded(
                                  child: CustomDropdown(
                                label: " نوع التسميع",
                                selectedItem: controller.reportTypeSelected.value.isEmpty
                                    ? null
                                    : controller.reportTypeSelected.value,
                                items: controller.reportType.map((type) {
                                  return DropdownMenuItem<String>(
                                    value: type.id,
                                    child: Text(type.type),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  controller.reportTypeSelected.value = newValue!;
                                },
                              )).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                  child: CustomTextFormAuth(
                                hintText: 'ادخل ملاحظة ',
                                labelText: 'الملاحظات',
                                icondata: Icons.note_add,
                                myController: controller.notesController,
                                keyboardType: TextInputType.text,
                                valid: (value) {
                                  return null;
                                },
                              )).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                            ],
                          );
                        }),

                        const SizedBox(height: 10),
                        Obx(() {
                          final sortedSurahs = controller.sortFromBaqara.value
                              ? DataQuran.surahs // من البقرة للناس
                              : DataQuran.surahs.reversed.toList(); // من الناس للبقرة

                          return Row(
                            children: [
                              // Dropdown "من سورة"
                              if (controller.useSearchableDropdown.value)
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      _showSurahSelectionModal(
                                        context: context,
                                        sortedSurahs: sortedSurahs,
                                        currentlySelectedSurahName: controller.selectedForSurahName.value,
                                        onSurahSelected: (surahName, surahId, totalAyat) {
                                          controller.selectedForSurahName.value = surahName;
                                          controller.selectedForSurah.value = surahId;
                                          controller.updateForAyatList(totalAyat);
                                          controller.selectedToSurah.value = surahId;
                                          controller.selectedToSurahName.value = surahName;
                                          controller.updateToAyatList(totalAyat);
                                        },
                                        primaryColor: AppColor.primaryColor,
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 20),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(25),
                                        border: Border.all(color: Colors.grey.shade700),
                                        color: Colors.white,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            !controller.selectedForSurahName.value.isNotEmpty ? "" : "من: ",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 17,
                                              color: !controller.selectedForSurahName.value.isNotEmpty
                                                  ? Colors.black
                                                  : AppColor.primaryColor,
                                            ),
                                            // textAlign: TextAlign.right,
                                          ),
                                          Text(
                                            controller.selectedForSurahName.value.isNotEmpty
                                                ? controller.selectedForSurahName.value
                                                : "من سورة",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 17,
                                              color: controller.selectedForSurahName.value.isNotEmpty
                                                  ? Colors.black
                                                  : AppColor.primaryColor,
                                            ),
                                            // textAlign: TextAlign.right,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                                )
                              else
                                Expanded(
                                  child: CustomDropdown(
                                    label: "من سورة",
                                    selectedItem: controller.selectedForSurah.value.isEmpty
                                        ? null
                                        : controller.selectedForSurah.value,
                                    items: sortedSurahs.map((data) {
                                      return DropdownMenuItem<String>(
                                        value: data["id"].toString(),
                                        child: Text(data["name"]),
                                      );
                                    }).toList(),
                                    onChanged: (newValue) {
                                      controller.selectedForSurah.value = newValue!;
                                      int totalAyat = DataQuran.surahs
                                          .firstWhere((surah) => surah["id"].toString() == newValue)["id"];
                                      controller.updateForAyatList(totalAyat);
                                      controller.selectedToSurah.value = newValue;
                                      controller.updateToAyatList(totalAyat);
                                    },
                                  ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                                ),

                              const SizedBox(width: 10),

                              // Dropdown "إلى سورة"
                              if (controller.useSearchableDropdown.value)
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      _showSurahSelectionModal(
                                        context: context,
                                        sortedSurahs: sortedSurahs, // قائمة السور
                                        currentlySelectedSurahName: controller.selectedToSurahName.value,
                                        onSurahSelected: (surahName, surahId, totalAyat) {
                                          controller.selectedToSurahName.value = surahName;
                                          controller.selectedToSurah.value = surahId;
                                          controller.updateToAyatList(totalAyat);
                                        },
                                        primaryColor: AppColor.primaryColor, // لون اختياري
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: 7, horizontal: 20),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(25),
                                        border: Border.all(color: Colors.grey.shade700),
                                        color: Colors.white,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            !controller.selectedToSurahName.value.isNotEmpty ? "" : "إلى: ",
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: !controller.selectedToSurahName.value.isNotEmpty
                                                  ? Colors.black
                                                  : AppColor.primaryColor,
                                            ),
                                          ),
                                          Text(
                                            controller.selectedToSurahName.value.isNotEmpty
                                                ? controller.selectedToSurahName.value
                                                : "إلى سورة",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: controller.selectedToSurahName.value.isNotEmpty
                                                  ? Colors.black
                                                  : AppColor.primaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0)
                              else
                                Expanded(
                                  child: CustomDropdown(
                                    label: "الى سورة",
                                    selectedItem: controller.selectedToSurah.value.isEmpty
                                        ? null
                                        : controller.selectedToSurah.value,
                                    items: sortedSurahs.map((data) {
                                      return DropdownMenuItem<String>(
                                        value: data["id"].toString(),
                                        child: Text(data["name"]),
                                      );
                                    }).toList(),
                                    onChanged: (newValue) {
                                      controller.selectedToSurah.value = newValue!;
                                      int totalAyat = DataQuran.surahs
                                          .firstWhere((surah) => surah["id"].toString() == newValue)["id"];
                                      controller.updateToAyatList(totalAyat);
                                    },
                                  ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                                ),
                            ],
                          );
                        }),
                        const SizedBox(height: 10),
                        Obx(() {
                          return Row(
                            children: [
                              Expanded(
                                child: CustomDropdown(
                                  label: "من الآية",
                                  selectedItem:
                                      controller.selectedForAia.value.isEmpty ? null : controller.selectedForAia.value,
                                  items: controller.ayatForList.map((aya) {
                                    return DropdownMenuItem<String>(
                                      value: aya['number'],
                                      child: Text(
                                        aya['text']!,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (newValue) {
                                    controller.selectedForAia.value = newValue!;
                                    if (controller.selectedForSurah.value == controller.selectedToSurah.value) {
                                      controller.selectedToAia.value = newValue;
                                    }
                                  },
                                ),
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CustomDropdown(
                                  label: "إلى الآية",
                                  selectedItem:
                                      controller.selectedToAia.value.isEmpty ? null : controller.selectedToAia.value,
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
                                  onChanged: (newValue) {
                                    controller.selectedToAia.value = newValue!;
                                  },
                                ),
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
                            ],
                          );
                        }),
                        SizedBox(
                          height: 10,
                        ),
                        if (controller.useChipEvaluation.value)
                          Obx(() {
                            final reports = controller.evalReport.reversed.toList();

                            return Wrap(
                              alignment: WrapAlignment.start,
                              spacing: 8.0,
                              children: reports.map((e) {
                                return ChoiceChip(
                                  label: Text(
                                    e.value,
                                    style: TextStyle(
                                      color: controller.selectedEvaluation.value == e.id ? Colors.white : Colors.black,
                                      fontSize: 14,
                                      fontFamily: 'Amiri',
                                    ),
                                  ),
                                  selectedColor: controller.evaluationColors[e.id] ?? Colors.green,
                                  selected: controller.selectedEvaluation.value == e.id,
                                  backgroundColor: Colors.grey.shade200,
                                  onSelected: (selected) {
                                    controller.selectedEvaluation.value = e.id;
                                  },
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                );
                              }).toList(),
                            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
                          })
                        else
                          Obx(() {
                            return CustomDropdown(
                              label: "التقييم",
                              selectedItem: controller.selectedEvaluation.value.isEmpty
                                  ? null
                                  : controller.selectedEvaluation.value,
                              items: controller.evalReport.map((e) {
                                return DropdownMenuItem<String>(
                                  value: e.id,
                                  child: Text(e.value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                controller.selectedEvaluation.value = newValue!;
                              },
                            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
                          }),
                        const SizedBox(height: 10),
                        Center(
                            child: ElevatedButton.icon(
                          onPressed: () {
                            if (controller.isMultiSelectMode.value) {
                              // وضع تحديد متعدد: كرر لكل طالب
                              for (var studentId in controller.selectedStudentsIds) {
                                controller.addReportToTempList(studentId);
                              }

                              Get.snackbar("تمت الإضافة", "تمت إضافة جميع التقارير بنجاح.");
                              // controller.clearFields();
                            } else {
                              // وضع فردي: أضف الطالب المحدد فقط
                              controller.addReportToTempList(controller.selectSelectedStudentsReport.value,
                                  isBulk: true);
                            }
                          },
                          icon: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 30,
                          ),
                          label: Text(
                            "إضافة إلى القائمة",
                            style: TextStyle(color: AppColor.background, fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0)),
                        const SizedBox(height: 20),

                        Obx(() {
                          if (controller.tempReports.isEmpty) {
                            return const Text("لا توجد تقارير مضافة.");
                          } else {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColor.background,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.grey,
                                      spreadRadius: 5,
                                      blurRadius: 10,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: DataTable(
                                  border: TableBorder(
                                    horizontalInside: BorderSide(color: AppColor.grey, width: 1.5),
                                    verticalInside: BorderSide(color: AppColor.grey, width: 1.5),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  columns: [
                                    DataColumn(
                                      label: SizedBox(
                                        width: 30,
                                        child: Text('رقم', style: s1),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text('اسم الطالب', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('نوع التقرير', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('السورة من', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('الآية من', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('السورة إلى', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('الآية إلى', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('المقدار تقريباً', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('التقييم', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('ملاحظات', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('تعديل', style: s1),
                                    ),
                                    DataColumn(
                                      label: Text('حذف', style: s1),
                                    ),
                                  ],
                                  rows: controller.tempReports.asMap().entries.map((entry) {
                                    int index = entry.key;
                                    var report = entry.value;
                                    var style = TextStyle(
                                      color: AppColor.black,
                                      fontWeight: FontWeight.w500,
                                    );

                                    return DataRow(
                                      color: WidgetStateProperty.resolveWith<Color?>(
                                        (Set<WidgetState> states) {
                                          if (index % 2 == 0) {
                                            return AppColor.primaryColor.withOpacity(0.1);
                                          }
                                          return null;
                                        },
                                      ),
                                      cells: [
                                        DataCell(
                                          Text((index + 1).toString(), style: style),
                                        ),
                                        DataCell(
                                          Text(report.studentName, style: style),
                                        ),
                                        DataCell(
                                          Text(report.typeName, style: style),
                                        ),
                                        DataCell(
                                          Text(report.startSurahName, style: style),
                                        ),
                                        DataCell(
                                          Text(report.startAyah, style: style),
                                        ),
                                        DataCell(
                                          Text(report.endSurahName, style: style),
                                        ),
                                        DataCell(
                                          Text(report.endAyah, style: style),
                                        ),
                                        DataCell(
                                          Text(report.memorizationAmount ?? "-", style: style),
                                        ),
                                        DataCell(
                                          Text(report.evaluation, style: style),
                                        ),
                                        DataCell(
                                          Text(report.notes ?? "-", style: style),
                                        ),
                                        DataCell(
                                          IconButton(
                                            icon: Icon(Icons.edit, color: Colors.green, size: 24),
                                            onPressed: () async {
                                              controller.editReportFromTempList(index);
                                              controller.tempReports.removeAt(index);
                                            },
                                          ),
                                        ),
                                        DataCell(
                                          IconButton(
                                            icon: Icon(Icons.delete, color: Colors.red, size: 24),
                                            onPressed: () {
                                              controller.tempReports.removeAt(index);
                                            },
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          }
                        }),
                        SizedBox(height: 20),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              controller.addReport();
                            },
                            icon: Icon(
                              Icons.save_as_sharp,
                              color: AppColor.background,
                            ),
                            label: Text(
                              "حفظ جميع التقارير",
                              style: TextStyle(color: AppColor.background),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primaryColor2,
                              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),
                        ),
                        Obx(() {
                          if (controller.isLoading.value) {
                            return const Column(
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 8),
                                Text("جاري الإرسال..."),
                              ],
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        })
                      ],
                    );
                  })
                ]))));
  }

  Widget _buildSingleSelectDropdown() {
    return CustomDropdown(
      label: "اختر طالباً",
      selectedItem:
          controller.selectSelectedStudentsReport.value.isEmpty ? null : controller.selectSelectedStudentsReport.value,
      items: controller.selectedStudentsReport.map((stu) {
        return DropdownMenuItem<String>(
          value: stu.studentId,
          child: Text(stu.studentName),
        );
      }).toList(),
      onChanged: (newValue) {
        controller.selectSelectedStudentsReport.value = newValue!;
        controller.showStudentPlan.value = false;
        controller.fetchStudentPlan();
      },
    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
  }

  Widget _buildMultiSelectStudentList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      constraints: BoxConstraints(maxHeight: 200),
      child: ListView.builder(
        itemCount: controller.selectedStudentsReport.length,
        itemBuilder: (context, index) {
          final item = controller.selectedStudentsReport[index];

          // التحويل الآمن للنماذج
          final studentName = item is StudentModel ? item.studentName : (item as ViewStudentSessionModel).studentName;

          final studentId = item is StudentModel ? item.studentId : (item as ViewStudentSessionModel).studentId;

          return Obx(() => ListTile(
                title: Text(studentName),
                trailing: Checkbox(
                  value: controller.selectedStudentsIds.contains(studentId),
                  onChanged: (_) => controller.toggleStudentSelection(item),
                ),
                onTap: () => controller.toggleStudentSelection(item),
              ));
        },
      ),
    );
  }

  Widget _buildSelectedStudentsChips() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: controller.selectedStudentsIds.map((studentId) {
          final student = controller.selectedStudentsReport.firstWhere(
            (s) => s.studentId == studentId,
            orElse: () => null,
          );
          return student != null
              ? Chip(
                  label: Text(student.studentName),
                  deleteIcon: Icon(Icons.close, size: 16),
                  onDeleted: () => controller.selectedStudentsIds.remove(studentId),
                  backgroundColor: AppColor.primaryColor.withOpacity(0.1),
                  labelPadding: EdgeInsets.symmetric(horizontal: 8),
                )
              : SizedBox.shrink();
        }).toList(),
      ),
    );
  }

  void _showSurahSelectionModal({
    required BuildContext context,
    required List<dynamic> sortedSurahs,
    required Function(String, String, int) onSurahSelected,
    required String currentlySelectedSurahName,
    Color? primaryColor,
  }) {
    final Color effectivePrimaryColor = primaryColor ?? Colors.blue;

    final Map<String, GlobalKey> keys = {for (var surah in sortedSurahs) surah["name"]: GlobalKey()};

    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController searchController = TextEditingController();
        List<dynamic> filteredSurahs = List.from(sortedSurahs);

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: const EdgeInsets.all(10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // شريط العنوان
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: effectivePrimaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),

                          // شريط البحث
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              decoration: InputDecoration(
                                hintStyle: TextStyle(color: Colors.white),

                                hintText: "    ابحث باسم السورة...",
                                // prefixIcon: const Icon(Icons.search),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  filteredSurahs = sortedSurahs
                                      .where((surah) => (surah["name"] as String).contains(value.trim()))
                                      .toList();
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // قائمة السور
                    Expanded(
                      child: SingleChildScrollView(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: filteredSurahs.map<Widget>((surah) {
                            final surahName = surah["name"] as String;
                            final surahId = surah["id"].toString();
                            final totalAyat = surah["id"] as int;
                            final isSelected = currentlySelectedSurahName == surahName;

                            return ChoiceChip(
                              key: keys[surahName],
                              label: Text(
                                surahName,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Amiri',
                                  color: isSelected ? Colors.white : Colors.black,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: effectivePrimaryColor,
                              backgroundColor: Colors.grey.shade200,
                              onSelected: (selected) {
                                onSurahSelected(surahName, surahId, totalAyat);
                                Navigator.pop(context);
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
