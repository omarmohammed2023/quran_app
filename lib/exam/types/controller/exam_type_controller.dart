import 'package:get/get.dart';
import 'package:system_quran/core/function/checkinternet.dart';
import 'package:system_quran/exam/types/data/exam_type_data.dart';
import 'package:system_quran/sqldata/function/fun_storage.dart';

class ExamTypeController extends GetxController {
  final ExamTypeData examTypeData = ExamTypeData();
  InternetChecker internetChecker = Get.find();
  var isLoading = false.obs;
  var examTypes = [].obs;

  @override
  void onInit() {
    fetchExamTypes();
    super.onInit();
  }

  Future<void> fetchExamTypes() async {
    if (!internetChecker.isConnected.value) {
      fetchExamTypesFromLocal();
    } else {
      isLoading.value = true;
      try {
        var response = await examTypeData.getExamTypes();
        if (response != null &&
            response is Map<String, dynamic> &&
            response['status'] == 'success') {
          // استخراج البيانات من المفتاح "data"
          var data = response['data'] as List<dynamic>;
          examTypes.value = data.cast<Map<String, dynamic>>();
          await FunStorage().saveDataWithCheck(
            "exam_types",
            examTypes.cast<Map<String, dynamic>>(),
            ["exam_type_id"],
          );
        } else {
          Get.snackbar("خطأ", "فشل في جلب أنواع الاختبارات من السيرفر");
        }
      } catch (e) {
        print("Error fetching exam types: $e");
        await fetchExamTypesFromLocal();
      } finally {
        isLoading.value = false;
      }
    }
  }

  Future<void> fetchExamTypesFromLocal() async {
    var response = await examTypeData.getExamTypesFromLocal();
    if (response.isNotEmpty) {
      examTypes.value = response;
    } else {
      print("لا توجد بيانات أنواع اختبارات محفوظة في اللوكل.");
    }
  }

  Future<void> addExamType(String typeName) async {
    try {
      isLoading.value = true;
      var response = await examTypeData.addExamType(typeName);
      if (response != null && response['status'] == 'success') {
        fetchExamTypes(); // تحديث القائمة بعد الإضافة
        Get.snackbar("نجاح", "تمت إضافة نوع الاختبار بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في إضافة نوع الاختبار");
      }
    } catch (e) {
      print("Error adding exam type: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editExamType(String examTypeId, String typeName) async {
    try {
      isLoading.value = true;
      var response = await examTypeData.editExamType(examTypeId, typeName);
      if (response != null && response['status'] == 'success') {
        fetchExamTypes(); // تحديث القائمة بعد التعديل
        Get.snackbar("نجاح", "تم تعديل نوع الاختبار بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في تعديل نوع الاختبار");
      }
    } catch (e) {
      print("Error editing exam type: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteExamType(String examTypeId) async {
    try {
      isLoading.value = true;
      var response = await examTypeData.deleteExamType(examTypeId);
      if (response != null && response['status'] == 'success') {
        fetchExamTypes(); // تحديث القائمة بعد الحذف
        Get.snackbar("نجاح", "تم حذف نوع الاختبار بنجاح");
      } else {
        Get.snackbar("خطأ", "فشل في حذف نوع الاختبار");
      }
    } catch (e) {
      print("Error deleting exam type: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
