import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/techer/view/widget/customtextformAuth.dart';
import '../controller/subject_controller.dart';
import '../data/subject_data.dart';

class SubjectScreen extends StatelessWidget {
  final SubjectController controller =
      Get.put(SubjectController(SubjectData(Crud())));

  SubjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text('إدارة الأقسام'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddSubjectDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        if (controller.subjects.isEmpty) {
          return const Center(
            child: Text(
              'لا توجد أقسام مضافة.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListView.separated(
            itemCount: controller.subjects.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final subject = controller.subjects[index];
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    // يمكن إضافة إجراء عند الضغط على العنصر
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColor.primaryColor,
                          child: Text(
                            (index + 1).toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                subject.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditSubjectDialog(
                                context,
                                subject.id,
                                subject.name,
                                subject.description,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _confirmDeleteSubject(context, subject.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  void _showAddSubjectDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة قسم جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextFormAuth(
              hintText: 'اسم القسم',
              labelText: 'اسم القسم',
              icondata: Icons.category,
              myController: nameController,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال اسم القسم';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            CustomTextFormAuth(
              hintText: 'الوصف',
              labelText: 'الوصف',
              icondata: Icons.description,
              myController: descriptionController,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال وصف القسم';
                }
                return null;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.addSubject(
                  nameController.text, descriptionController.text);
              Get.back();
              controller.update();
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showEditSubjectDialog(
      BuildContext context, String id, String name, String description) {
    final nameController = TextEditingController(text: name);
    final descriptionController = TextEditingController(text: description);

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل القسم'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextFormAuth(
              hintText: 'اسم القسم',
              labelText: 'اسم القسم',
              icondata: Icons.category,
              myController: nameController,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال اسم القسم';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            CustomTextFormAuth(
              hintText: 'الوصف',
              labelText: 'الوصف',
              icondata: Icons.description,
              myController: descriptionController,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال وصف القسم';
                }
                return null;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.editSubject(
                  id, nameController.text, descriptionController.text);
              Get.back();
              controller.update();
            },
            child: const Text('تعديل'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSubject(BuildContext context, String id) {
    Get.dialog(
      AlertDialog(
        title: const Text('تحذير'),
        content: const Text('هل أنت متأكد أنك تريد حذف هذا القسم؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.deleteSubject(id);
              Get.back();
              controller.update();
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
