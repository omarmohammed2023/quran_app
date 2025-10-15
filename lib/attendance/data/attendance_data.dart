import 'dart:convert';

import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';

import 'package:http/http.dart' as http;
import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import '../../sqldata/data/sqlift.dart';

class AttendanceData {
  final Crud crud;
  MyServices myServices = Get.find();
  AttendanceData(this.crud);

  final SqlDB sqlDB = SqlDB();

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
    List<Map<String, dynamic>> result = await mydb!.query("view_student_sessions");
    print(result);
    return result;
  }

  Future<List<Map<String, dynamic>>> getAttendanceFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("attendance") : [];
  }

  Future<bool> checkAttendance() async {
    Database? mydb = await sqlDB.db;
    var data = mydb != null ? await mydb.query("attendance", where: "is_synced=1") : [];
    return data.isNotEmpty;
  }

  Future postData(
    String studentId,
    String state,
    String schoolId,
    String sessionId,
    String dateDay,
    String notes,
  ) async {
    var response = await crud.postData(AppLink.addAttendance, {
      'studentId': studentId,
      'state': state,
      'school_id': schoolId,
      'dateDay': dateDay,
      'sessionId': sessionId,
      'notes': notes,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
      String id, String studentId, String state, String schoolId, String? dateDay, String? notes) async {
    var response = await crud.postData(AppLink.editAttendance, {
      'attendanceId': id,
      'studentId': studentId,
      'state': state,
      'schoolId': schoolId,
      'dateDay': dateDay,
      'notes': notes,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future getAttendances() async {
    var response = await crud.postData(AppLink.getAttendance, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString(),
      'role': myServices.sharedPreferences.getString("role").toString(),
      'teacher_id': myServices.sharedPreferences.getString("teacherId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  Future deleteAttendance(String stuId, String date) async {
    var response = await crud.postData(AppLink.deleteAttendance, {
      'studentId': stuId,
      'date': date,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future deleteAllAttendance(String sessionId, String date) async {
    var response = await crud.postData(AppLink.deleteAllAttendance, {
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

  Future<List<Map<dynamic, dynamic>>> getAttendanceBetweenDates(String studentId, String forDate, String toDate) async {
    List<Map<dynamic, dynamic>> result = await sqlDB.readData('''
    SELECT * FROM attendance
    WHERE student_id = '$studentId'
    AND date_day BETWEEN '$forDate' AND '$toDate'
    Order by date_day ASC
  ''');
    print(result);
    return result;
  }

  Future<Map<String, dynamic>?> postBatchData(List<Map<String, dynamic>> attendances) async {
    try {
      var response = await http.post(
        Uri.parse(AppLink.addAttendance), // تأكد من تعديل الرابط هنا ليكون المناسب للدفعات
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({"attendances": attendances}), // إرسال الدفعات كـ JSON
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
}
