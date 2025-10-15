import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/class/crud.dart';
import '../../../core/service/services.dart';
import '../../../linkapi.dart';
import '../../../sqldata/data/sqlift.dart';

class SessionLessonData {
  final Crud crud;
  MyServices services = Get.find();
  final SqlDB sqlDB = SqlDB();

  SessionLessonData(this.crud);

  // جلب الحلقات من السيرفر
  Future getSessions() async {
    var response = await crud.postData(AppLink.getSession, {
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => null, (r) => r['data']);
  }

  // جلب الحلقات من اللوكل
  Future<List<Map<String, dynamic>>> getSessionsFromLocal() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      return await mydb.query("session_create");
    }
    return [];
  }

  // جلب الكتب من السيرفر
  Future getBooks() async {
    var response = await crud.postData(AppLink.getBook, {
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => null, (r) => r['data']);
  }

  // جلب الكتب من اللوكل
  Future<List<Map<String, dynamic>>> getBooksFromLocal() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      return await mydb.query("books");
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getLessonsFromLocal() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      return await mydb.query("lessons");
    }
    return [];
  }

  // جلب الدروس
  Future getLessons(String sessionId) async {
    var response = await crud.postData(AppLink.getLesson, {
      'sessionId': sessionId.isEmpty ? 0 : sessionId,
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => null, (r) => r['data']);
  }

  // إضافة درس
  Future addLesson(String sessionId, String bookId, String title,
      String content, String lessonDate, String notes) async {
    var response = await crud.postData(AppLink.addLesson, {
      'sessionId': sessionId,
      'bookId': bookId,
      'lessonDate': lessonDate,
      'lessonTitle': title,
      'content': content,
      'notes': notes,
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => null, (r) => r);
  }

  Future editLesson(String lessonId, String sessionId, String title,
      String content, String notes, String lessonDate) async {
    var response = await crud.postData(AppLink.editLesson, {
      'id': lessonId,
      'sessionId': sessionId,
      'lessonTitle': title,
      'content': content,
      'notes': notes,
      'lessonDate': lessonDate,
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => null, (r) => r);
  }

  // حذف درس
  Future deleteLesson(String lessonId) async {
    var response = await crud.postData(AppLink.deleteLesson, {
      'lessonId': lessonId,
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => null, (r) => r);
  }
}
