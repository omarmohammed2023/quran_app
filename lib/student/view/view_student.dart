import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/statusrequest.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:flutter/services.dart'; // لإضافة ميزة النسخ إلى الحافظة
import '../../linkapi.dart';
import '../../parents_session/attendance_stu/view/attend_stu_screen.dart.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../controller/student_controller.dart';
import '../data/model/data_student.dart';
import 'details_data_stuedet.dart';
import 'loading_dialog.dart';

class ViewStudents extends StatelessWidget {
  final controller = Get.put(StudentController());
  ViewStudents({super.key}); // التأكد من وجود الـ Controller

  @override
  Widget build(BuildContext context) {
    // controller.getDataStudent();
    return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primaryColor.withOpacity(0.8),
          title: const Text("عرض بيانات الطلاب"),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) async {
                // عرض شاشة التحميل فوراً
                LoadingDialog.show();

                try {
                  final controller = Get.find<StudentController>();
                  List<DataStudentModel> studentsToPrint = [];

                  switch (value) {
                    case 'all':
                      studentsToPrint =
                          await controller.filterStudentsPrint('all');
                      break;

                    case 'session':
                      if (controller.selectedSession.value.isEmpty) {
                        LoadingDialog.hide();
                        Get.snackbar("تنبيه", "يرجى اختيار حلقة أولاً");
                        return;
                      }
                      studentsToPrint = await controller.filterStudentsPrint(
                        'session',
                        sessionId: controller.selectedSession.value,
                      );
                      break;

                    case 'by_class':
                      // إخفاء مؤقت لدائرة التحميل لفتح نافذة الاختيار
                      LoadingDialog.hide();

                      String? selectedClassId = await showDialog<String>(
                        context: Get.context!,
                        builder: (context) {
                          return AlertDialog(
                            title: const Text("اختر الصف",
                                textAlign: TextAlign.center),
                            content: SizedBox(
                              width: double.maxFinite,
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: controller.classes.length,
                                itemBuilder: (context, index) {
                                  final classItem = controller.classes[index];
                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: ListTile(
                                      title: Text(classItem.name,
                                          textAlign: TextAlign.center),
                                      onTap: () =>
                                          Navigator.pop(context, classItem.id),
                                    ),
                                  );
                                },
                              ),
                            ),
                            actionsAlignment: MainAxisAlignment.center,
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("إلغاء"),
                              ),
                            ],
                          );
                        },
                      );

                      if (selectedClassId != null) {
                        LoadingDialog.show();
                        studentsToPrint = await controller.filterStudentsPrint(
                          'by_class',
                          classId: selectedClassId,
                        );
                      } else {
                        return;
                      }
                      break;
                  }

                  if (studentsToPrint.isNotEmpty) {
                    await controller.generateStudentDataPdfReport(
                      value.toString(),
                      studentsToPrint,
                    );
                  } else {
                    LoadingDialog.hide();
                    Get.snackbar("تنبيه", "لم يتم العثور على طلاب");
                  }
                } catch (e) {
                  LoadingDialog.hide();
                  Get.snackbar(
                      "خطأ", "حدث خطأ أثناء المعالجة: ${e.toString()}");
                } finally {
                  LoadingDialog.hide();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'all',
                  child: Row(
                    children: [
                      Icon(Icons.print, color: Colors.black54),
                      SizedBox(width: 8),
                      Text("طباعة كل الطلاب"),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'session',
                  child: Row(
                    children: [
                      Icon(Icons.print, color: Colors.black54),
                      SizedBox(width: 8),
                      Text("طباعة طلاب الحلقة المختارة"),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'by_class',
                  child: Row(
                    children: [
                      Icon(Icons.print, color: Colors.black54),
                      SizedBox(width: 8),
                      Text("طباعة طلاب حسب الصف"),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(children: [
              const Text(
                'أختيار الحلقة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Obx(() {
                return CustomDropdown(
                    label: "اسم الحلقة",
                    selectedItem: controller.selectedSession.value.isEmpty
                        ? null
                        : controller.selectedSession.value,
                    items: controller.session.map((stu) {
                      return DropdownMenuItem<String>(
                        value: stu.sessionId,
                        child: Text(stu.sessionName),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        controller.selectedSession.value = newValue;
                        controller.filterStudentsBySession(newValue);
                        controller.getDataStudent();
                      }
                    });
              }),
              const SizedBox(height: 10),
              Obx(() {
                if (controller.filteredStudents.isNotEmpty) {
                  return ElevatedButton.icon(
                    onPressed: () {
                      String studentNames = controller.filteredStudents
                          .asMap()
                          .entries
                          .map((entry) =>
                              "${entry.key + 1}. ${entry.value.studentName}")
                          .join('\n'); // دمج أسماء الطلاب مع الترقيم
                      Clipboard.setData(ClipboardData(
                          text: studentNames)); // نسخ النص إلى الحافظة
                      Get.snackbar(
                        "تم النسخ",
                        "تم نسخ أسماء الطلاب إلى الحافظة",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text("نسخ أسماء الطلاب"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox(); // إذا لم يتم اختيار أي حلقة، لا يظهر الزر
                }
              }),
              const SizedBox(height: 10),
              GetBuilder<StudentController>(builder: (controller) {
                return controller.statusRequest == StatusRequest.loading
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 50,
                          ),
                          Container(
                            padding: const EdgeInsets.all(
                                20), // إضافة padding حول المؤشر
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.primaryColor.withOpacity(0.2),
                                  blurRadius: 15,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: CircularProgressIndicator(
                              color: AppColor.primaryColor,
                              strokeWidth: 10,
                              backgroundColor:
                                  AppColor.primaryColor.withOpacity(0.2),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'جاري التحميل...',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ],
                      )
                    : controller.filteredStudents.isNotEmpty
                        ? Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(10),
                              itemCount: controller.filteredStudents.length,
                              itemBuilder: (context, index) {
                                var student =
                                    controller.filteredStudents[index];
                                return GestureDetector(
                                  onTap: () {
                                    Get.to(() => StudentDetailDataScreen(
                                        student: student));
                                  },
                                  child: Card(
                                    elevation: 5,
                                    margin: const EdgeInsets.only(bottom: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(15),
                                      leading: CircleAvatar(
                                        radius: 40,
                                        backgroundColor: Colors.white,
                                        backgroundImage: student.studentImage
                                                .toString()
                                                .isNotEmpty
                                            ? CachedNetworkImageProvider(
                                                "${AppLink.apiImageRoute}${controller.myServices.sharedPreferences.getString("schoolName")}/${student.studentImage}",
                                              )
                                            : const AssetImage(
                                                    "assets/images/logo.png")
                                                as ImageProvider,
                                      ),
                                      title: Text(
                                        student.studentName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                              "الحلقة: ${student.sessionName}"),
                                          Text(
                                              "العمر: ${calculateAge(student.dateOfBirth)} "),
                                        ],
                                      ),
                                      trailing: const Icon(
                                        Icons.arrow_forward_ios,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        : const Center(
                            child: Text(
                              'لا توجد بيانات طلاب مرتبطة.',
                              style:
                                  TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                          );
              }),
            ])));
  }
}
