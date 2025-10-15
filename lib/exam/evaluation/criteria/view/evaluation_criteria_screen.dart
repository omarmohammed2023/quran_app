import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/exam/evaluation/criteria/controller/evaluation_criteria_controller.dart';
import 'package:system_quran/core/constant/color.dart';

class EvaluationCriteriaScreen extends StatelessWidget {
  final EvaluationCriteriaController controller =
      Get.put(EvaluationCriteriaController());

  EvaluationCriteriaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("معايير التقييم"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddCriterionDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.criteriaList.isEmpty) {
          return const Center(child: Text("لا توجد معايير تقييم."));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: controller.criteriaList.length,
          itemBuilder: (context, index) {
            final criterion = controller.criteriaList[index];
            return _buildCriterionCard(
              context,
              criterion['criterion_id'].toString(),
              criterion['description'],
              criterion['full_mark'].toString(),
              criterion['deduction_value'].toString(),
            );
          },
        );
      }),
    );
  }

  Widget _buildCriterionCard(BuildContext context, String criterionId,
      String description, String fullMark, String deductionValue) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColor.primaryColor,
          child: const Icon(
            Icons.checklist,
            color: Colors.white,
          ),
        ),
        title: Text(
          description,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          "العلامة الكاملة: ${double.tryParse(fullMark)?.toStringAsFixed(2) ?? fullMark} | قيمة الخصم: ${double.tryParse(deductionValue)?.toStringAsFixed(2) ?? deductionValue}",
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditCriterionDialog(
                  context, criterionId, description, fullMark, deductionValue),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () =>
                  _showDeleteConfirmationDialog(context, criterionId),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCriterionDialog(BuildContext context) {
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController fullMarkController = TextEditingController();
    final TextEditingController deductionValueController =
        TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text("إضافة معيار تقييم"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "الوصف"),
            ),
            TextField(
              controller: fullMarkController,
              decoration: const InputDecoration(labelText: "العلامة الكاملة"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: deductionValueController,
              decoration: const InputDecoration(labelText: "قيمة الخصم"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.addCriterion(
                descriptionController.text,
                double.parse(fullMarkController.text),
                double.parse(deductionValueController.text),
              );
              Get.back();
            },
            child: const Text("إضافة"),
          ),
        ],
      ),
    );
  }

  void _showEditCriterionDialog(BuildContext context, String criterionId,
      String description, String fullMark, String deductionValue) {
    final TextEditingController descriptionController =
        TextEditingController(text: description);
    final TextEditingController fullMarkController =
        TextEditingController(text: fullMark);
    final TextEditingController deductionValueController =
        TextEditingController(text: deductionValue);

    Get.dialog(
      AlertDialog(
        title: const Text("تعديل معيار تقييم"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "الوصف"),
            ),
            TextField(
              controller: fullMarkController,
              decoration: const InputDecoration(labelText: "العلامة الكاملة"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: deductionValueController,
              decoration: const InputDecoration(labelText: "قيمة الخصم"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.editCriterion(
                criterionId,
                descriptionController.text,
                double.parse(fullMarkController.text),
                double.parse(deductionValueController.text),
              );
              Get.back();
            },
            child: const Text("تعديل"),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, String criterionId) {
    Get.dialog(
      AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل أنت متأكد من حذف هذا المعيار؟"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              controller.deleteCriterion(criterionId);
              Get.back();
            },
            child: const Text("حذف"),
          ),
        ],
      ),
    );
  }
}
