import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../data/subject_book_data.dart';
import '../data/model/subject_book_model.dart';
import '../../../sqldata/function/fun_storage.dart';

class SubjectBookController extends GetxController {
  final SubjectBookData subjectBookData;
  SubjectBookController(this.subjectBookData);

  var books = <SubjectBookModel>[].obs;
  var isLoading = false.obs;
  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final levelController = TextEditingController();
  final notesController = TextEditingController();
  String? selectedSubjectId;
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  @override
  void onInit() {
    super.onInit();
    fetchBooks();
  }

  Future<void> fetchBooks() async {
    isLoading.value = true;
    try {
      var response = await subjectBookData.getBooks();
      if (response['status'] == 'success') {
        books.assignAll(
          (response['data'] as List)
              .map((data) => SubjectBookModel.fromJson(data))
              .toList(),
        );

        // حفظ البيانات في اللوكل
        await FunStorage().saveDataWithCheck(
          "books",
          response['data'].cast<Map<String, dynamic>>(),
          ["id"],
        );
      } else {
        await fetchBooksFromLocal();
      }
    } catch (e) {
      print("Error fetching books: $e");
      await fetchBooksFromLocal();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchBooksFromLocal() async {
    var response = await subjectBookData.getBooksFromLocal();
    if (response.isNotEmpty) {
      books.assignAll(
        response.map((data) => SubjectBookModel.fromJson(data)).toList(),
      );
    } else {
      print("لا توجد بيانات كتب محفوظة في اللوكل.");
    }
  }

  Future<void> addBook() async {
    isLoading.value = true;
    try {
      var response = await subjectBookData.addBook(
        selectedSubjectId!,
        titleController.text,
        authorController.text,
        levelController.text,
        notesController.text,
      );
      if (response is Map && response['status'] == 'success') {
        fetchBooks();
        Get.snackbar('نجاح', 'تم إضافة الكتاب بنجاح.');
      } else {
        Get.snackbar('خطأ', 'فشل في إضافة الكتاب. حاول مرة أخرى.');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء إضافة الكتاب: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editBook(String id, String subjectId, String title,
      String author, String level, String notes) async {
    isLoading.value = true;
    try {
      var response = await subjectBookData.editBook(
          id, subjectId, title, author, level, notes);
      if (response is Map && response['status'] == 'success') {
        fetchBooks();
        Get.snackbar('نجاح', 'تم تعديل الكتاب بنجاح.');
      } else {
        Get.snackbar('خطأ', 'فشل في تعديل الكتاب. حاول مرة أخرى.');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تعديل الكتاب: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteBook(String id) async {
    isLoading.value = true;
    try {
      var response = await subjectBookData.deleteBook(id);
      if (response is Map && response['status'] == 'success') {
        fetchBooks();
        Get.snackbar('نجاح', 'تم حذف الكتاب بنجاح.');
      } else {
        Get.snackbar('خطأ', 'فشل في حذف الكتاب. حاول مرة أخرى.');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء حذف الكتاب: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
