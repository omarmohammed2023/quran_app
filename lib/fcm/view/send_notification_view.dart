import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../controller/notification_controller.dart';
import '../data/notification_data.dart';

class SendNotificationView extends StatelessWidget {
  SendNotificationView({super.key});

  final NotificationController controller = Get.put(NotificationController());
  final TextEditingController titleController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxList<String> selectedParents = <String>[].obs;
  final String? currentRole = Get.find<NotificationController>()
      .myServices
      .sharedPreferences
      .getString("role");
  final RxString managerTargetType = 'sessions'.obs; // Default to sessions

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentRole == "teacher") {
        controller.loadLocalSessions();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('📢 إرسال إشعار'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "📝 أدخل تفاصيل الإشعار",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColor.primaryColor2),
                ),
                const SizedBox(height: 20),
                _buildTargetInfo(),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'عنوان الإشعار',
                    prefixIcon: Icon(Icons.title, color: AppColor.primaryColor),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: bodyController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'محتوى الإشعار',
                    prefixIcon:
                        Icon(Icons.message, color: AppColor.primaryColor),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 25),
                Obx(() => SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: isLoading.value ? null : _sendNotification,
                        icon: isLoading.value
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(
                                Icons.send,
                                size: 24,
                                color: Colors.white,
                              ),
                        label: Text(
                          isLoading.value ? "جارٍ الإرسال..." : "إرسال الإشعار",
                          style: const TextStyle(
                              fontSize: 18, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendNotification() async {
    if (titleController.text.trim().isEmpty ||
        bodyController.text.trim().isEmpty) {
      Get.snackbar('⚠️ تحذير', 'يرجى إدخال العنوان والمحتوى',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (currentRole == "teacher" && controller.selectedSession.value.isEmpty) {
      Get.snackbar('⚠️ تحذير', 'يرجى اختيار الحلقة أولاً',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isLoading.value = true;

    final sharedPrefs = controller.myServices.sharedPreferences;
    final role = sharedPrefs.getString("role") ?? "";
    String? userId;
    final sessionId = controller.selectedSession.value;
    final schoolId =
        int.tryParse(sharedPrefs.getString("schoolId") ?? "0") ?? 0;

    switch (role) {
      case "teacher":
        userId = sharedPrefs.getString("teacherId");
        break;
      case "manager":
        userId = sharedPrefs.getString("managerId");
        break;
      case "Admin":
        userId = sharedPrefs.getString("adminId");
        break;
      default:
        userId = null;
    }

    if (userId == null) {
      Get.snackbar('❌ خطأ', '⚠️ لا يمكن تحديد معرف المستخدم لهذا الدور.',
          snackPosition: SnackPosition.BOTTOM);
      isLoading.value = false;
      return;
    }

    List<String> excludedTokens = [];
    if (managerTargetType.value == 'sessions') {
      excludedTokens = controller.parentsWithTokens
          .where((parent) {
            final parentId = parent['PARENT_ID'];
            return !selectedParents.contains(parentId.toString()) &&
                parent['fcm_token'] != null;
          })
          .map((parent) => parent['fcm_token'] as String)
          .toList();
    } else if (managerTargetType.value == 'teachers') {
      excludedTokens = controller.teachersWithTokens
          .where((teacher) {
            final teacherId = teacher['id'];
            return !selectedParents.contains(teacherId.toString()) &&
                teacher['fcm_token'] != null;
          })
          .map((teacher) => teacher['fcm_token'] as String)
          .toList();
    }

    final response = await ApiService.sendNotification(
      target: managerTargetType.value == "teachers" ? "teachers" : "parents",
      role: role,
      userId: userId,
      schoolId: schoolId,
      sessionId: sessionId,
      title: titleController.text.trim(),
      body: bodyController.text.trim(),
      excludedTokens: excludedTokens,
    );

    isLoading.value = false;

    Get.snackbar(
      response['status'] == 'success' ? '✅ تم الإرسال' : '❌ فشل',
      "${response['sent']}\n ${response['message']}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: response['status'] == 'success'
          ? Colors.green.shade100
          : Colors.red.shade100,
      colorText: Colors.black,
      icon: Icon(
        response['status'] == 'success' ? Icons.check_circle : Icons.error,
        color: response['status'] == 'success' ? Colors.green : Colors.red,
      ),
      duration: const Duration(seconds: 3),
    );
  }

  Widget _buildParentsList() {
    return Obx(() {
      if (controller.isLoadingParents.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.parentsWithTokens.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            'لا يوجد أولياء أمور لديهم توكنات في هذه الحلقة',
            style: TextStyle(color: Colors.red),
          ),
        );
      }

      final allSelected =
          selectedParents.length == controller.parentsWithTokens.length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'أولياء الأمور: (اختر من سيرسل لهم)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextButton.icon(
            onPressed: () {
              if (allSelected) {
                selectedParents.clear();
              } else {
                selectedParents.assignAll(controller.parentsWithTokens
                    .map((p) => p['PARENT_ID'].toString()));
              }
            },
            icon: Icon(allSelected ? Icons.close : Icons.select_all),
            label: Text(allSelected ? 'إلغاء تحديد الكل' : 'تحديد الكل'),
          ),
          const SizedBox(height: 8),
          ...controller.parentsWithTokens.map((parent) {
            final String parentId = parent['PARENT_ID']?.toString() ?? '';
            final String parentName = parent['parent_name'] ?? '';
            final String studentName = parent['student_name'] ?? '';

            return CheckboxListTile(
              value: selectedParents.contains(parentId),
              onChanged: (bool? value) {
                if (value != null) {
                  if (value) {
                    selectedParents.add(parentId);
                  } else {
                    selectedParents.remove(parentId);
                  }
                }
              },
              title: Text(parentName),
              subtitle: Text('الطالب: $studentName'),
              secondary:
                  const Icon(Icons.notifications_active, color: Colors.green),
            );
          }),
          const SizedBox(height: 8),
          Obx(() => Text(
                'العدد المحدد: ${selectedParents.length} من ${controller.parentsWithTokens.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              )),
        ],
      );
    });
  }

  Widget _buildTargetInfo() {
    switch (currentRole) {
      case "Admin":
        return const Text(
          "سيتم إرسال الإشعار لجميع المستخدمين في النظام",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        );
      case "manager":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => CustomDropdown(
                  label: "اختر الهدف",
                  selectedItem: managerTargetType.value,
                  items: [
                    DropdownMenuItem(
                      value: 'sessions',
                      child: Text('الحلقات'),
                    ),
                    DropdownMenuItem(
                      value: 'teachers',
                      child: Text('المدرسين'),
                    ),
                  ],
                  onChanged: (newValue) {
                    managerTargetType.value = newValue!;
                    if (newValue == 'sessions') {
                      controller.loadLocalSessions();
                    } else if (newValue == 'teachers') {
                      controller.loadTeachersWithTokens();
                    }
                  },
                )),
            const SizedBox(height: 8),
            Obx(() {
              if (managerTargetType.value == 'sessions') {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => CustomDropdown(
                          label: "اسم الحلقة",
                          selectedItem: controller.selectedSession.value.isEmpty
                              ? null
                              : controller.selectedSession.value,
                          items: controller.sessions.map((session) {
                            return DropdownMenuItem<String>(
                              value: session.sessionId,
                              child: Text(session.sessionName),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            controller.selectedSession.value = newValue!;
                            controller.loadParentsWithTokens(newValue);
                            selectedParents.clear(); // Clear selections
                          },
                        )),
                    const SizedBox(height: 8),
                    const Text(
                      "سيتم إرسال الإشعار لأولياء أمور الطلاب في هذه الحلقة",
                      style: TextStyle(
                          color: Colors.blue, fontWeight: FontWeight.bold),
                    ),
                    Obx(() => controller.selectedSession.value.isNotEmpty
                        ? _buildParentsList()
                        : const SizedBox()),
                  ],
                );
              } else if (managerTargetType.value == 'teachers') {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "سيتم إرسال الإشعار للمدرسين الذين لديهم توكنات",
                      style: TextStyle(
                          color: Colors.blue, fontWeight: FontWeight.bold),
                    ),
                    Obx(() {
                      if (controller.isLoadingTeachers.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (controller.teachersWithTokens.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            'لا يوجد مدرسين لديهم توكنات',
                            style: TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      return Column(
                        children: controller.teachersWithTokens.map((teacher) {
                          final String teacherId =
                              teacher['id']?.toString() ?? '';
                          final String teacherName = teacher['tech_name'] ?? '';

                          return CheckboxListTile(
                            value: selectedParents.contains(teacherId),
                            onChanged: (bool? value) {
                              if (value != null) {
                                if (value) {
                                  selectedParents.add(teacherId);
                                } else {
                                  selectedParents.remove(teacherId);
                                }
                              }
                            },
                            title: Text(teacherName),
                            secondary:
                                const Icon(Icons.person, color: Colors.green),
                          );
                        }).toList(),
                      );
                    }),
                  ],
                );
              } else {
                return const SizedBox();
              }
            }),
          ],
        );
      case "teacher":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => CustomDropdown(
                  label: "اسم الحلقة",
                  selectedItem: controller.selectedSession.value.isEmpty
                      ? null
                      : controller.selectedSession.value,
                  items: controller.sessions.map((session) {
                    return DropdownMenuItem<String>(
                      value: session.sessionId,
                      child: Text(session.sessionName),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    controller.selectedSession.value = newValue!;
                    controller.loadParentsWithTokens(newValue);
                    selectedParents.clear(); // مسح الاختيارات عند تغيير الحلقة
                  },
                )),
            const SizedBox(height: 8),
            const Text(
              "سيتم إرسال الإشعار لأولياء أمور الطلاب في هذه الحلقة",
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            Obx(() => controller.selectedSession.value.isNotEmpty
                ? _buildParentsList()
                : const SizedBox()),
          ],
        );
      default:
        return const SizedBox();
    }
  }
}
