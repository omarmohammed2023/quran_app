import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/month_report/data/month_report_data.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/class/crud.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/send_report_controller.dart';

class SendReportScreen extends StatelessWidget {
  final SendReportController controller =
      Get.put(SendReportController(MonthReportData(Crud())));

  SendReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text('التقرير اليومي', style: TextStyle(fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            side: BorderSide(color: Colors.amberAccent, width: 1.4)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اختيار الحلقة
              Obx(() {
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "اختيار الحلقة",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),

                        // قائمة الحلقات
                        CustomDropdown(
                          label: "اسم الحلقة",
                          selectedItem: controller.selectedSession.value.isEmpty
                              ? null
                              : controller.selectedSession.value,
                          items: controller.sessions.map((stu) {
                            return DropdownMenuItem<String>(
                              value: stu.sessionId,
                              child: Text(stu.sessionName),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            controller.selectedSession.value = newValue!;
                          },
                        ),
                        const SizedBox(height: 10),

                        // اختيار تاريخ التقرير
                        GestureDetector(
                          onTap: () => controller.selectDate(
                              Get.context!, controller.dataReport),
                          child: AbsorbPointer(
                            child: CustomTextFormAuth(
                              hintText: "تاريخ التقرير",
                              labelText: "تاريخ التقرير",
                              icondata: Icons.calendar_today,
                              myController: controller.dataReport,
                              valid: (value) {
                                if (value!.isEmpty) {
                                  return 'يرجى تحديد تاريخ التقرير';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Obx(() {
                          return CheckboxListTile(
                            title: const Text("تحديد وقت الخروج"),
                            value: controller.isExitTimeEnabled.value,
                            onChanged: (bool? value) {
                              controller.isExitTimeEnabled.value = value!;
                            },
                          );
                        }),

                        // حقل إدخال وقت الخروج
                        Obx(() {
                          return controller.isExitTimeEnabled.value
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: CustomTextFormAuth(
                                    hintText: "أدخل وقت الخروج",
                                    labelText: "وقت الخروج",
                                    icondata: Icons.access_time,
                                    myController: controller.exitTimeController,
                                    valid: (value) {
                                      if (controller.isExitTimeEnabled.value &&
                                          value!.isEmpty) {
                                        return 'يرجى إدخال وقت الخروج';
                                      }
                                      return null;
                                    },
                                  ),
                                )
                              : Container();
                        }),

                        const SizedBox(height: 10),
                        const Text(
                          "عرض التقرير:",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Obx(() {
                          return Wrap(
                            spacing: 10,
                            children: [
                              ChoiceChip(
                                selectedColor:
                                    AppColor.primaryColor.withOpacity(0.7),
                                label: const Text("التقرير"),
                                selected:
                                    controller.reportDisplayOption.value ==
                                        "التقرير فقط",
                                onSelected: (selected) {
                                  if (selected) {
                                    controller.reportDisplayOption.value =
                                        "التقرير فقط";
                                    controller.isCustomLessonEnabled.value =
                                        false;
                                    controller.isReportEnabled.value = true;
                                  }
                                },
                              ),
                              ChoiceChip(
                                selectedColor:
                                    AppColor.primaryColor.withOpacity(0.7),
                                label: const Text("الدرس"),
                                selected:
                                    controller.reportDisplayOption.value ==
                                        "الدرس فقط",
                                onSelected: (selected) {
                                  if (selected) {
                                    controller.reportDisplayOption.value =
                                        "الدرس فقط";
                                    controller.isCustomLessonEnabled.value =
                                        true;
                                    controller.isReportEnabled.value = false;
                                  }
                                },
                              ),
                              ChoiceChip(
                                selectedColor:
                                    AppColor.primaryColor.withOpacity(0.7),
                                label: const Text("الدرس والتقرير"),
                                selected:
                                    controller.reportDisplayOption.value ==
                                        "الدرس والتقرير",
                                onSelected: (selected) {
                                  if (selected) {
                                    controller.reportDisplayOption.value =
                                        "الدرس والتقرير";
                                    controller.isCustomLessonEnabled.value =
                                        true;
                                    controller.isReportEnabled.value = true;
                                  }
                                },
                              ),
                            ],
                          );
                        }),

                        const SizedBox(height: 10),

                        // إدخال الدروس (إذا كان مفعلاً)
                        Obx(() {
                          return controller.isCustomLessonEnabled.value
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "إدخال الدروس:",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 5),
                                      ...controller.lessonControllers
                                          .map((lessonController) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 5),
                                                child: CustomTextFormAuth(
                                                  hintText: "أدخل عنوان الدرس",
                                                  labelText: "عنوان الدرس",
                                                  icondata: Icons.book,
                                                  myController:
                                                      lessonController,
                                                  valid: (value) {
                                                    if (controller
                                                            .isCustomLessonEnabled
                                                            .value &&
                                                        value!.isEmpty) {
                                                      return 'يرجى إدخال اسم الدرس';
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              )),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: IconButton(
                                          icon: const Icon(Icons.add,
                                              color: Colors.green),
                                          onPressed: () {
                                            controller.addLessonField();
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Container();
                        }),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              }),
              // زر عرض التقرير
              Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (controller.dataReport.text.isEmpty) {
                      Get.snackbar('خطأ', 'الرجاء إدخال تاريخ صحيح',
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    if (controller.selectedSession.value.isEmpty) {
                      Get.snackbar('خطأ', 'الرجاء اختيار حلقة',
                          backgroundColor: Colors.red, colorText: Colors.white);
                      return;
                    }
                    await controller
                        .generateDailyReport(controller.dataReport.text);
                  },
                  icon: const Icon(Icons.analytics_outlined),
                  label: const Text('عرض التقرير'),
                ),
              ),

              const SizedBox(height: 20),
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.dailyReport.value.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا يوجد تقرير لعرضه',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Text(
                        controller.dailyReport.value,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (controller.dailyReport.value.isEmpty) {
                      Get.snackbar(
                        'خطأ',
                        'لا يوجد تقرير لإرساله',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 10,
                      );
                      return;
                    }
                    await _sendReportViaWhatsApp(controller.dailyReport.value);
                  },
                  icon: const Icon(
                    FontAwesomeIcons.whatsapp,
                    color: Colors.white,
                    size: 28,
                  ),
                  label: const Text(
                    'إرسال التقرير عبر الواتساب',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF25D366), // اللون الأخضر للواتساب
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5, // إضافة تأثير الظل
                    shadowColor: Colors.grey.shade400,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendReportViaWhatsApp(String report) async {
    String urlText = 'https://wa.me/?text=${Uri.encodeComponent(report)}';
    Uri url = Uri.parse(urlText);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      Get.snackbar('خطأ', 'لا يمكن إرسال التقرير عبر الواتساب');
    }
  }
}
