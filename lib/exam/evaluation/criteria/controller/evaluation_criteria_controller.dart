import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/function/checkinternet.dart';
import 'package:system_quran/exam/evaluation/criteria/data/evaluation_criteria_data.dart';
import 'package:system_quran/sqldata/function/fun_storage.dart';

class EvaluationCriteriaController extends GetxController {
  final EvaluationCriteriaData evaluationCriteriaData =
      EvaluationCriteriaData();
  var isLoading = false.obs;
  var criteriaList = [].obs;
  InternetChecker internetChecker = Get.find();
  @override
  void onInit() {
    fetchCriteria();
    super.onInit();
  }

  Future<void> fetchCriteria() async {
    if (!internetChecker.isConnected.value) {
      fetchCriteriaFromLocal();
    } else {
      isLoading.value = true;
      try {
        var response = await evaluationCriteriaData.getCriteria();
        if (response != null &&
            response is Map<String, dynamic> &&
            response['status'] == 'success') {
          // استخراج البيانات من المفتاح "data"
          var data = response['data'] as List<dynamic>;
          criteriaList.value = data.cast<Map<String, dynamic>>();
          await FunStorage().saveDataWithCheck(
            "evaluation_criteria",
            criteriaList.cast<Map<String, dynamic>>(),
            ["criterion_id"],
          );
        } else {
          Get.snackbar("خطأ", "فشل في جلب معايير التقييم من السيرفر");
        }
      } catch (e) {
        print("Error fetching criteria: $e");
        await fetchCriteriaFromLocal();
      } finally {
        isLoading.value = false;
      }
    }
  }

  Future<void> fetchCriteriaFromLocal() async {
    var response = await evaluationCriteriaData.getCriteriaFromLocal();
    if (response.isNotEmpty) {
      criteriaList.value = response;
    } else {
      print("لا توجد بيانات معايير تقييم محفوظة في اللوكل.");
    }
  }

  Future<void> addCriterion(
      String description, double fullMark, double deductionValue) async {
    try {
      isLoading.value = true;
      var response = await evaluationCriteriaData.addCriterion(
          description, fullMark, deductionValue);
      if (response != null && response['status'] == 'success') {
        fetchCriteria();
        Get.snackbar("نجاح", "تمت إضافة معيار التقييم بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في إضافة معيار التقييم");
      }
    } catch (e) {
      print("Error adding criterion: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editCriterion(String criterionId, String description,
      double fullMark, double deductionValue) async {
    try {
      isLoading.value = true;
      var response = await evaluationCriteriaData.editCriterion(
          criterionId, description, fullMark, deductionValue);
      if (response != null && response['status'] == 'success') {
        await fetchCriteria();
        Get.snackbar("نجاح", "تم تعديل معيار التقييم بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في تعديل معيار التقييم");
      }
    } catch (e) {
      print("Error editing criterion: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteCriterion(String criterionId) async {
    try {
      isLoading.value = true;
      var response = await evaluationCriteriaData.deleteCriterion(criterionId);
      if (response != null && response['status'] == 'success') {
        fetchCriteria();
        Get.snackbar("نجاح", "تم حذف معيار التقييم بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في حذف معيار التقييم");
      }
    } catch (e) {
      print("Error deleting criterion: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
