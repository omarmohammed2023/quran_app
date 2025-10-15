import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/exam/types/controller/exam_type_controller.dart';
import 'package:system_quran/core/constant/color.dart';

class ExamTypeScreen extends StatelessWidget {
  final ExamTypeController controller = Get.put(ExamTypeController());

  ExamTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("أنواع الاختبارات"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddExamTypeDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.examTypes.isEmpty) {
          return const Center(child: Text("لا توجد أنواع اختبارات."));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: controller.examTypes.length,
          itemBuilder: (context, index) {
            final examType = controller.examTypes[index];
            return _buildExamTypeCard(
              context,
              examType['exam_type_id'].toString(),
              examType['type_name'],
            );
          },
        );
      }),
    );
  }

  Widget _buildExamTypeCard(
      BuildContext context, String examTypeId, String typeName) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColor.primaryColor,
        child: const Icon(
          Icons.quiz,
          color: Colors.white,
        ),
      ),
      title: Text(
        typeName.isNotEmpty ? typeName : "اسم غير متوفر",
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: () => _showEditExamTypeDialog(
              context,
              examTypeId,
              typeName,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _showDeleteConfirmationDialog(
              context,
              examTypeId,
            ),
          ),
        ],
      ),
      onTap: () {
        // Add any onTap functionality if needed
      },
    );
  }

  void _showAddExamTypeDialog(BuildContext context) {
    final TextEditingController typeNameController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text("إضافة نوع اختبار"),
        content: TextField(
          controller: typeNameController,
          decoration: const InputDecoration(labelText: "اسم النوع"),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.addExamType(typeNameController.text);
              Get.back();
            },
            child: const Text("إضافة"),
          ),
        ],
      ),
    );
  }

  void _showEditExamTypeDialog(
      BuildContext context, String examTypeId, String currentName) {
    final TextEditingController typeNameController =
        TextEditingController(text: currentName);
    Get.dialog(
      AlertDialog(
        title: const Text("تعديل نوع اختبار"),
        content: TextField(
          controller: typeNameController,
          decoration: const InputDecoration(labelText: "اسم النوع"),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.editExamType(examTypeId, typeNameController.text);
              Get.back();
            },
            child: const Text("تعديل"),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, String examTypeId) {
    Get.dialog(
      AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل أنت متأكد من حذف هذا النوع؟"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.deleteExamType(examTypeId);
              Get.back();
            },
            child: const Text("حذف"),
          ),
        ],
      ),
    );
  }
}
