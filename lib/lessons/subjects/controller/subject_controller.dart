import 'package:get/get.dart';
import '../data/subject_data.dart';
import '../data/model/subject_model.dart';
import '../../../sqldata/function/fun_storage.dart';

class SubjectController extends GetxController {
  final SubjectData subjectData;
  SubjectController(this.subjectData);

  var subjects = <SubjectModel>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSubjects();
  }

  Future<void> fetchSubjects() async {
    isLoading.value = true;
    try {
      var response = await subjectData.getSubjects();
      if (response['status'] == 'success') {
        subjects.assignAll(
          (response['data'] as List)
              .map((data) => SubjectModel.fromJson(data))
              .toList(),
        );

        // حفظ البيانات في اللوكل
        await FunStorage().saveDataWithCheck(
          "subjects",
          response['data'].cast<Map<String, dynamic>>(),
          ["id"],
        );
      } else {
        await fetchSubjectsFromLocal();
      }
    } catch (e) {
      print("Error fetching subjects: $e");
      await fetchSubjectsFromLocal();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSubjectsFromLocal() async {
    var response = await subjectData.getSubjectsFromLocal();
    if (response.isNotEmpty) {
      subjects.assignAll(
        response.map((data) => SubjectModel.fromJson(data)).toList(),
      );
    } else {
      print("لا توجد بيانات أقسام محفوظة في اللوكل.");
    }
  }

  Future<void> addSubject(String name, String description) async {
    isLoading.value = true; // بدء التحميل
    try {
      var response = await subjectData.addSubject(name, description);
      if (response is Map && response['status'] == 'success') {
        fetchSubjects();
        Get.snackbar('نجاح', 'تم إضافة القسم بنجاح.');
      } else {
        Get.snackbar('خطأ', 'فشل في إضافة القسم. حاول مرة أخرى.');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء إضافة القسم: $e');
    } finally {
      isLoading.value = false; // انتهاء التحميل
    }
  }

  Future<void> editSubject(String id, String name, String description) async {
    isLoading.value = true; // بدء التحميل
    try {
      var response = await subjectData.editSubject(id, name, description);
      if (response is Map && response['status'] == 'success') {
        fetchSubjects();
        Get.snackbar('نجاح', 'تم تعديل القسم بنجاح.');
      } else {
        Get.snackbar('خطأ', 'فشل في تعديل القسم. حاول مرة أخرى.');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تعديل القسم: $e');
    } finally {
      isLoading.value = false; // انتهاء التحميل
    }
  }

  Future<void> deleteSubject(String id) async {
    isLoading.value = true; // بدء التحميل
    try {
      var response = await subjectData.deleteSubject(id);
      if (response is Map && response['status'] == 'success') {
        subjects.clear(); // مسح القائمة الحالية
        fetchSubjects();
        Get.snackbar('نجاح', 'تم حذف القسم بنجاح.');
      } else {
        Get.snackbar('خطأ', 'فشل في حذف القسم. حاول مرة أخرى.');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء حذف القسم: $e');
    } finally {
      isLoading.value = false; // انتهاء التحميل
    }
  }
}
