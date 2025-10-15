import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';
import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import '../../plans/data/model/plans_model.dart';
import '../../sqldata/data/sqlift.dart';

class ReportData {
  final Crud crud;
  MyServices myServices = Get.find();
  ReportData(this.crud);

  final SqlDB sqlDB = SqlDB();
  Future<bool> checkIfReportExistsInDb({
    required String studentId,
    required String type,
    required String date,
  }) async {
    Database? mydb = await sqlDB.db;
    List<Map<String, dynamic>> result = await mydb!.query(
      'daily_report',
      where: 'student_id = ? AND type = ? AND date = ?',
      whereArgs: [studentId, type, date],
    );
    return result.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getStudentsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("student") : [];
  }

  Future<List<Map<String, dynamic>>> getSessionsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("session_create") : [];
  }

  Future<List<Map<String, dynamic>>> getAllSessionStudentFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("view_student_sessions") : [];
  }

  Future<int> deleteReportFromLocal(
    String studentId,
    String date,
    String type,
  ) async {
    Database? mydb = await sqlDB.db;
    return await mydb!.delete(
      "daily_report",
      where: "student_id = ? And date =? And type =?",
      whereArgs: [studentId, date, type],
    );
  }

  Future<bool> checkAttendanceByDateDay(String date, int sessionId) async {
    final db = await sqlDB.db;
    if (db == null) return false;

    final data = await db.query(
      'attendance',
      where: 'date_day = ? AND session_id = ?',
      whereArgs: [date, sessionId],
    );

    return data.isNotEmpty;
  }

  Future<bool> checkRepAsync() async {
    Database? mydb = await sqlDB.db;
    var data = mydb != null ? await mydb.query("daily_report", where: "is_synced=1") : [];
    return data.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getReportsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("daily_report") : [];
  }

  Future postData(
    String studentId,
    String type,
    String schoolId,
    String sessionId,
    String date,
    String startSurahId,
    String startAyah,
    String endSurahId,
    String endAyah,
    String notes,
  ) async {
    var response = await crud.postData(AppLink.addReport, {
      'student_id': studentId, // تعديل الاسم ليتوافق مع PHP
      'type': type, // النوع
      'school_id': schoolId, // رقم المدرسة
      'session_id': sessionId,
      'date': date,
      'start_surah_id': startSurahId,
      'start_ayah': startAyah,
      'end_surah_id': endSurahId,
      'end_ayah': endAyah,
      'notes': notes,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
    String id,
    String studentId,
    String type,
    String schoolId,
    String sessionId,
    String dateDay,
    String startSurahId,
    String startAyah,
    String endSurahId,
    String endAyah,
    String notes,
  ) async {
    var response = await crud.postData(AppLink.editReport, {
      'reportId': id,
      'studentId': studentId,
      'type': type,
      'school_id': schoolId,
      'sessionId': sessionId,
      'dateDay': dateDay,
      'start_surah_id': startSurahId,
      'start_ayah': startAyah,
      'end_surah_id': endSurahId,
      'end_ayah': endAyah,
      'notes': notes,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future getReports() async {
    var response = await crud.postData(AppLink.getReports, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString(),
      'role': myServices.sharedPreferences.getString("role").toString(),
      'teacher_id': myServices.sharedPreferences.getString("teacherId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  // حذف تقرير
  Future deleteReport(String stuId, String date, String type) async {
    var response = await crud.postData(AppLink.deleteReport, {
      'studentId': stuId,
      'date': date,
      'type': type,
    });

    return response.fold((l) => l, (r) => r);
  }

  // جلب التقارير بين تاريخين معينين
  Future<List<Map<dynamic, dynamic>>> getReportsBetweenDates(String studentId, String forDate, String toDate) async {
    List<Map<dynamic, dynamic>> result = await sqlDB.readData('''
    SELECT * FROM daily_report
    WHERE student_id = '$studentId'
    AND date BETWEEN '$forDate' AND '$toDate'
    ORDER BY date ASC
  ''');
    print("التقرير $result");
    return result;
  }

  Future<Map<String, dynamic>?> postBatchData(List<Map<String, dynamic>> reports, String link, String nameData) async {
    try {
      var response = await http.post(
        Uri.parse(link),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({nameData: reports}), // إرسال البيانات كـ JSON
      );

      print("Response Status: ${response.statusCode}");
      print("Raw Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        var jsonData = json.decode(utf8.decode(response.bodyBytes));

        if (jsonData is List) {
          print("⚠ تحذير: الاستجابة قائمة وليست كائن JSON!");
          return null;
        } else if (jsonData is Map<String, dynamic>) {
          print("✅ استجابة ناجحة: $jsonData");
          return jsonData;
        } else {
          print("❌ خطأ: نوع الاستجابة غير معروف!");
          return null;
        }
      } else {
        print("❌ فشل في الاستجابة من السيرفر");
        return null;
      }
    } catch (e) {
      print("❌ حدث خطأ أثناء الاتصال بالسيرفر: $e");
      return null;
    }
  }

  Future getPlansByData(String studentId, String date) async {
    var response = await crud.postData(AppLink.getPlansByData, {
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString(),
      'student_id': studentId,
      'date': date
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getPlans() async {
    var response = await crud.postData(AppLink.getPlan, {
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString(),
      'role': myServices.sharedPreferences.getString("role").toString(),
      'teacher_id': myServices.sharedPreferences.getString("teacherId").toString()
    });

    return response.fold((l) => l, (r) async {
      if ((r['status'] == 'success')) {
        List<dynamic> plansData = [];

        if (r.containsKey('plan')) {
          plansData.add(r['plan']);
        }

        if (r.containsKey('plans')) {
          plansData.addAll(r['plans']);
        }

        // تحويلها إلى كائنات خطة
        List<PlanMod> plans = plansData.map((e) => PlanMod.fromJson(e)).toList();

        // حفظها في قاعدة البيانات
        Database? mydb = await sqlDB.db;
        for (var plan in plans) {
          await mydb!.insert(
            'plans',
            plan.toJson(), // تأكد أن toJson ترجع Map متوافقة مع الأعمدة
            conflictAlgorithm: ConflictAlgorithm.replace, // لتحديث البيانات إذا كانت موجودة
          );
        }
      }

      return r;
    });
  }

  Future deleteAllReport(String sessionId, String date) async {
    var response = await crud.postData(AppLink.deleteAllReport, {
      'sessionId': sessionId,
      'date': date,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future<int> deleteAttendanceFromLocal(
    String studentId,
    String date,
  ) async {
    Database? mydb = await sqlDB.db;
    return await mydb!.delete(
      "attendance",
      where: "student_id = ? And date_day =?",
      whereArgs: [studentId, date],
    );
  }
}
//