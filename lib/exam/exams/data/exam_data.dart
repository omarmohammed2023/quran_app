import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/linkapi.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

class ExamData {
  final Crud crud = Crud();
  final SqlDB sqlDB = SqlDB();
  MyServices services = Get.find();

  Future getExams() async {
    var response = await crud.postData(AppLink.getExams, {
      "schoolId": services.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => null, (r) => r);
  }

  Future<List<Map<String, dynamic>>> getExamsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("exams") : [];
  }

  Future<dynamic> addExamData(List<Map<String, dynamic>> examData) async {
    try {
      // لا تقم بترميز questions هنا
      var response = await crud.postData2(AppLink.addExams, examData);
      return response.fold((l) => l, (r) => r);
    } catch (e) {
      print("Error in addExam: ${e.toString()}");
      return {'status': 'error', 'message': e.toString()};
    }
  }
  // Future addExam(
  //   String studentId,
  //   String schoolId,
  //   String examTypeId,
  //   String examDate,
  //   String examMonth,
  //   String startSurahId,
  //   String startAyah,
  //   String endSurahId,
  //   String endAyah,
  //   List<Map<String, dynamic>>
  //       questions, // تغيير الاسم من evaluationDetails إلى questions
  // ) async {
  //   var response = await crud.postData(AppLink.addExams, {
  //     "student_id": studentId,
  //     "school_id": schoolId,
  //     "exam_type_id": examTypeId,
  //     "exam_date": examDate,
  //     "exam_month": examMonth,
  //     "start_surah_id": startSurahId,
  //     "start_ayah": startAyah,
  //     "end_surah_id": endSurahId,
  //     "end_ayah": endAyah,
  //     "questions": jsonEncode(questions), // تحويل القائمة إلى JSON
  //   });
  //   return response.fold((l) => null, (r) => r);
  // }

  Future deleteExam(String examId) async {
    var response = await crud.postData(AppLink.deleteExams, {
      "exam_id": examId,
    });
    return response.fold((l) => null, (r) => r);
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("session_create") : [];
  }

  Future<List<Map<String, dynamic>>> getStudentsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("student") : [];
  }

  Future<List<Map<String, dynamic>>> getStudentsBySessionId(
      String sessionId) async {
    Database? mydb = await sqlDB.db;
    return mydb != null
        ? await mydb.query(
            "view_student_sessions",
            where: "session_id = ?",
            whereArgs: [sessionId],
          )
        : [];
  }

  Future<List<Map<String, dynamic>>> getExamTypes() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("exam_types") : [];
  }

  Future<List<Map<String, dynamic>>> getCriteria() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("evaluation_criteria") : [];
  }
}
