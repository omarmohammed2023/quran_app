import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/session/data/model/session_model.dart';
import 'package:system_quran/sqldata/function/fun_storage.dart';
import '../../../core/function/set_today_date.dart';
import '../../../main.dart';
import '../data/session_lesson_data.dart';
import '../data/model/session_lesson_model.dart';
import '../../../core/function/checkinternet.dart';
import 'package:workmanager/workmanager.dart';

class SessionLessonController extends GetxController {
  final SessionLessonData sessionLessonData;

  SessionLessonController(this.sessionLessonData);

  var isLoadingSessions = false.obs;
  var isLoadingLessons = false.obs;
  var isBooksLoading = false.obs;
  var isAddingLesson = false.obs;
  var isSendingLesson = false.obs;

  GlobalKey<FormState> formState = GlobalKey<FormState>();
  var sessions = <SessionModel>[].obs;
  var lessons = <SessionLessonModel>[].obs;
  var books = [].obs;
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final notesController = TextEditingController();
  final dataController = TextEditingController();
  RxString selectedBookId = "".obs;
  InternetChecker internetChecker = Get.find<InternetChecker>();
  RxString selectedSessionId = "".obs;

  @override
  void onInit() async {
    dataController.text = setTodayDate();
    super.onInit();
    await sendStoredLessons();
    fetchSessions();
    fetchBooks();
    fetchLessons();
    internetChecker.registerCallback(_handleInternetChange);
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة الدروس .");
      await sendStoredLessons();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة الدرس.");
    }
  }

  Future<void> fetchSessions() async {
    isLoadingSessions.value = true;
    try {
      var response = await sessionLessonData.getSessions();
      if (response is List) {
        sessions.assignAll(
          response.map((data) => SessionModel.fromJson(data)).toList(),
        );

        // حفظ البيانات في اللوكل
        await FunStorage().saveDataWithCheck(
          "session_create",
          response.cast<Map<String, dynamic>>(),
          ["session_id"],
        );
      } else {
        await fetchSessionsFromLocal();
      }
    } catch (e) {
      print("Error fetching sessions: $e");
      await fetchSessionsFromLocal();
    } finally {
      isLoadingSessions.value = false;
    }
  }

  Future<void> fetchSessionsFromLocal() async {
    var response = await sessionLessonData.getSessionsFromLocal();
    if (response.isNotEmpty) {
      sessions.assignAll(
        response.map((data) => SessionModel.fromJson(data)).toList(),
      );
    } else {
      print("لا توجد بيانات حلقات محفوظة في اللوكل.");
    }
  }

  // دالة لجلب الكتب
  Future<void> fetchBooks() async {
    isBooksLoading.value = true;
    try {
      var response = await sessionLessonData.getBooks();
      if (response is List) {
        books.value = response;

        // حفظ البيانات في اللوكل
        await FunStorage().saveDataWithCheck(
          "books",
          response.cast<Map<String, dynamic>>(),
          ["id"],
        );
      } else {
        await fetchBooksFromLocal();
      }
    } catch (e) {
      print("Error fetching books: $e");
      await fetchBooksFromLocal();
    } finally {
      isBooksLoading.value = false;
    }
  }

  // دالة لجلب الكتب من اللوكل
  Future<void> fetchBooksFromLocal() async {
    var response = await sessionLessonData.getBooksFromLocal();
    if (response.isNotEmpty) {
      books.value = response;
    } else {
      print("لا توجد بيانات كتب محفوظة في اللوكل.");
    }
  }

  // دالة لجلب الدروس
  Future<void> fetchLessons() async {
    if (selectedSessionId.value.isEmpty) return;
    isLoadingLessons.value = true;
    try {
      var response =
          await sessionLessonData.getLessons(selectedSessionId.value);
      if (response is List) {
        lessons.assignAll(
          response
              .map((data) => SessionLessonModel.fromJson(data))
              .where((lesson) => lesson.sessionId == selectedSessionId.value)
              .toList(),
        );

        // ✅ حفظ البيانات في اللوكل دون حذف الدروس السابقة
        await FunStorage().saveDataWithCheck(
          "lessons",
          response.cast<Map<String, dynamic>>(),
          ["id"],
        );
      } else {
        await fetchLessonsFromLocal();
      }
    } catch (e) {
      print("Error fetching lessons: $e");
      await fetchLessonsFromLocal();
    } finally {
      isLoadingLessons.value = false;
    }
  }

  // دالة لجلب الدروس من اللوكل
  Future<void> fetchLessonsFromLocal() async {
    var response = await sessionLessonData.getLessonsFromLocal();
    if (response.isNotEmpty) {
      lessons.assignAll(
        response
            .map((data) => SessionLessonModel.fromJson(data))
            .where((lesson) => lesson.sessionId == selectedSessionId.value)
            .toList(),
      );
    } else {
      print("لا توجد بيانات تسميعات محفوظة في اللوكل.");
    }
  }

  // دالة لإضافة درس
  Future<void> addLesson() async {
    if (!formState.currentState!.validate()) {
      Get.snackbar(
        "تنبيه",
        "يرجى التأكد من تعبئة الحقول المطلوبة.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isAddingLesson.value = true;

    try {
      // إعداد بيانات الدرس
      var lessonData = {
        "session_id": selectedSessionId.value,
        "book_id": selectedBookId.value, // تحويل RxString إلى String
        "lesson_title": titleController.text,
        "content": contentController.text,
        "notes": notesController.text,
        "lesson_date": dataController.text,
        "school_id":
            sessionLessonData.services.sharedPreferences.getString("schoolId"),
        "is_synced": 1, // 1 = غير متزامن
      };

      // التحقق من وجود درس بنفس اليوم ونفس الكتاب
      Database? mydb = await sessionLessonData.sqlDB.db;
      if (mydb != null) {
        var existingLesson = await mydb.query(
          "lessons",
          where: "lesson_date = ? AND book_id = ? AND session_id = ?",
          whereArgs: [
            lessonData["lesson_date"],
            lessonData["book_id"], // تحويل RxString إلى String
            lessonData["session_id"], // تحويل RxString إلى String
          ],
        );

        if (existingLesson.isNotEmpty) {
          Get.snackbar(
            "تنبيه",
            "تم إدخال درس لهذا اليوم من نفس الكتاب مسبقًا.",
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          return;
        }
      }

      // حفظ الدرس في اللوكل
      await _storeLessonLocally(lessonData);

      // إذا لم يكن هناك اتصال بالإنترنت، تسجيل المهمة في الخلفية
      if (internetChecker.isConnected.value == false) {
        Workmanager().registerPeriodicTask(
          "sync_lessons_task", // معرف المهمة
          "sync_lessons",
          frequency: const Duration(minutes: 15),
          constraints: Constraints(networkType: NetworkType.connected),
          backoffPolicy: BackoffPolicy.exponential,
          backoffPolicyDelay: const Duration(minutes: 5),
        );
        print("تم تسجيل المهمه في الخلفية");
      } else {
        // إرسال الدروس المخزنة إلى السيرفر
        await sendStoredLessons();
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء معالجة البيانات: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print(e);
    } finally {
      clearFields();
      isAddingLesson.value = false;
      update();
    }
  }

  Future<void> _storeLessonLocally(Map<String, dynamic> lessonData) async {
    Database? mydb = await sessionLessonData.sqlDB.db;

    try {
      await mydb!.insert("lessons", lessonData,
          conflictAlgorithm: ConflictAlgorithm.replace);
      Get.snackbar(
        "نجاح",
        "تم حفظ الدرس محليًا بنجاح.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      clearFields();
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء حفظ الدرس محليًا: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print(e);
    }
  }

  Future<void> sendStoredLessons({int retryCount = 0}) async {
    if (isSendingLesson.value) {
      print("⛔ عملية إرسال أخرى جارية - يتم تجاهل الطلب");
      return;
    }

    isSendingLesson.value = true;

    Database? mydb = await sessionLessonData.sqlDB.db;

    try {
      if (!internetChecker.isConnected.value) {
        print("🌐 لا يوجد اتصال بالإنترنت");
        _scheduleRetry(retryCount);
        return;
      }

      List<Map<String, dynamic>> storedLessons = await mydb!.query(
        "lessons",
        where: "is_synced = 1",
      );

      if (storedLessons.isEmpty) {
        print("✅ لا توجد دروس غير متزامنة");
        return;
      }

      int successCount = 0;
      int failureCount = 0;

      for (var lesson in storedLessons) {
        try {
          // إرسال كل درس بشكل منفصل
          var response = await sessionLessonData.addLesson(
            lesson["session_id"].toString(),
            lesson["book_id"].toString(),
            lesson["lesson_title"].toString(),
            lesson["content"].toString(),
            lesson["lesson_date"].toString(),
            lesson["notes"].toString(),
          );

          if (response != null && response['status'] == 'success') {
            // تحديث الحقل `is_synced` إلى 1 إذا تم الإرسال بنجاح
            await mydb.update(
              "lessons",
              {"is_synced": 0},
              where: "id = ?",
              whereArgs: [lesson["id"]],
            );
            successCount++;
            print("تمت مزامنة الدرس بنجاح: ${lesson["id"]}");
          } else {
            failureCount++;
            print("فشل في مزامنة الدرس: ${lesson["id"]}");
          }
        } catch (e) {
          failureCount++;
          print("🔴 خطأ أثناء إرسال الدرس: $e");
        }
      }

      // عرض إشعار عند انتهاء المزامنة
      showNotification(
        "مزامنة الدروس",
        "تمت مزامنة $successCount درس${failureCount != 0 ? "\nفشل $failureCount درس" : ""}",
      );

      // عرض Snackbar فقط إذا كان السياق جاهزًا ولا يوجد Snackbar مفتوح
      if (Get.context != null && !Get.isSnackbarOpen) {
        Get.snackbar(
          "نجاح",
          "تمت مزامنة جميع الدروس بنجاح.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("🔴 خطأ أثناء مزامنة الدروس: $e");
      _scheduleRetry(retryCount);
    } finally {
      isSendingLesson.value = false;
      update();
    }
  }

  void _scheduleRetry(int retryCount) {
    if (retryCount < 5) {
      int delay = (5 * (retryCount + 1));
      Future.delayed(Duration(seconds: delay), () {
        sendStoredLessons(retryCount: retryCount + 1);
      });
    } else {
      print("⚠️ تم تجاوز الحد الأقصى من المحاولات.");
    }
  }

  // دالة لتعديل درس
  Future<void> editLesson(String lessonId, String title, String content,
      String notes, String lessonDate, String sessionId) async {
    if (internetChecker.isConnected.value == false) {
      print("🚫 لا يوجد اتصال بالإنترنت");
      // استخدام Future.delayed للسماح بعرض Snackbar بعد إغلاق الشاشة المنبثقة
      Get.back();
      Future.delayed(Duration(milliseconds: 300), () {
        Get.snackbar(
          "تنبيه",
          "لا يوجد اتصال بالإنترنت.",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      });
      return;
    }
    try {
      isAddingLesson.value = true;
      var response = await sessionLessonData.editLesson(
        lessonId,
        sessionId,
        title,
        content,
        notes,
        lessonDate,
      );
      if (response != null && response['status'] == 'success') {
        Get.snackbar('نجاح', 'تم تعديل الدرس بنجاح',
            backgroundColor: Get.theme.primaryColor,
            colorText: Get.theme.cardColor);
        fetchLessons(); // تحديث قائمة الدروس
      } else {
        Get.snackbar('خطأ', 'فشل في تعديل الدرس. حاول مرة أخرى.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      print("Error editing lesson: $e");
      Get.snackbar('خطأ', 'حدث خطأ أثناء تعديل الدرس',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      Get.back(); // إغلاق الشاشة المنبثقة
      isAddingLesson.value = false;
    }
  }

  // دالة لحذف درس
  Future<void> deleteLesson(String lessonId) async {
    if (internetChecker.isConnected.value == false) {
      print("🚫 لا يوجد اتصال بالإنترنت");
      // استخدام Future.delayed للسماح بعرض Snackbar بعد إغلاق الشاشة المنبثقة
      Get.back();
      Future.delayed(Duration(milliseconds: 300), () {
        Get.snackbar(
          "تنبيه",
          "لا يوجد اتصال بالإنترنت.",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      });
      return;
    }
    try {
      isAddingLesson.value = true;
      var response = await sessionLessonData.deleteLesson(lessonId);
      if (response != null && response['status'] == 'success') {
        Get.snackbar('نجاح', 'تم حذف الدرس بنجاح',
            backgroundColor: Get.theme.primaryColor,
            colorText: Get.theme.cardColor);
        fetchLessons(); // تحديث قائمة الدروس
      } else {
        Get.snackbar('خطأ', 'فشل في حذف الدرس. حاول مرة أخرى.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      print("Error deleting lesson: $e");
      Get.snackbar('خطأ', 'حدث خطأ أثناء حذف الدرس',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isAddingLesson.value = false;
    }
  }

  Future<void> selectDate(
      BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text =
          "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }

  void clearFields() {
    titleController.clear();
    contentController.clear();
    notesController.clear();
    dataController.clear();
    selectedBookId.value = "";
    selectedSessionId.value = "";
  }
}
