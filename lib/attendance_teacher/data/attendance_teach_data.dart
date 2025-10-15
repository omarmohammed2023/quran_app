import 'dart:convert';

import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';

import 'package:http/http.dart' as http;
import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import '../../sqldata/data/sqlift.dart';

class TeacherAttendanceData {
  final Crud crud;
  MyServices myServices = Get.find();
  TeacherAttendanceData(this.crud);

  final SqlDB sqlDB = SqlDB();

  Future<List<Map<String, dynamic>>> getTeachersFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("teacher") : [];
  }

  Future<List<Map<String, dynamic>>> getTeacherAttendanceFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("teacher_attendance") : [];
  }

  Future<Map<String, dynamic>?> postTeacherAttendanceData(
      List<Map<String, dynamic>> attendances) async {
    try {
      var response = await http.post(
        Uri.parse(AppLink.addTeacherAttendance), // تعديل الرابط للدفعات
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({"attendance": attendances}), // إرسال البيانات كـ JSON
      );

      print("Response Status:  ${response.statusCode}");
      print("Raw Response Body:  ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        var jsonData = json.decode(utf8.decode(response.bodyBytes));

        if (jsonData is List) {
          print("⚠ تحذير: الاستجابة قائمة وليست كائن JSON!");
          return null;
        } else if (jsonData is Map<String, dynamic>) {
          print("✅ استجابة ناجحة:  $jsonData");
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
      print("❌ حدث خطأ أثناء الاتصال بالسيرفر:  $e");
      return null;
    }
  }

  // Future postTeacherAttendanceData(
  //   String teacherId,
  //   String state,
  //   String schoolId,
  //   String dateDay,
  //   String notes,
  // ) async {
  //   var response = await crud.postData(AppLink.addTeacherAttendance, {
  //     'teacherId': teacherId,
  //     'state': state,
  //     'school_id': schoolId,
  //     'dateDay': dateDay,
  //     'notes': notes,
  //   });

  //   return response.fold((l) => l, (r) => r);
  // }

  Future editTeacherAttendanceData(String id, String teacherId, String state,
      String schoolId, String dateDay, String notes) async {
    var response = await crud.postData(AppLink.editTeacherAttendance, {
      'attendanceId': id,
      'teacherId': teacherId,
      'state': state,
      'schoolId': schoolId,
      'dateDay': dateDay,
      'notes': notes,
    });

    return response.fold((l) => l, (r) => r);
  }

  // دالة لجلب جميع بيانات تحضير المدرسين من خلال API
  Future getTeacherAttendances() async {
    var response = await crud.postData(AppLink.getTeacherAttendance, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  // دالة لحذف بيانات تحضير المدرس عبر API
  Future deleteTeacherAttendance(String id) async {
    var response = await crud.postData(AppLink.deleteTeacherAttendance, {
      'id': id,
    });

    return response.fold((l) => l, (r) => r);
  }

  // دالة لجلب بيانات تحضير المدرسين بين تواريخ محددة
  Future<List<Map<dynamic, dynamic>>> getTeacherAttendanceBetweenDates(
      String teacherId, String forDate, String toDate) async {
    Database? mydb = await sqlDB.db;
    List<Map<dynamic, dynamic>> result = await mydb!.rawQuery(
      '''
      SELECT * FROM teacher_attendance
    WHERE teacher_id = ?
    AND date_day BETWEEN ? AND ?
    ORDER BY date_day ASC
    ''',
      [teacherId, forDate, toDate],
    );
    print(result);
    return result;
  }

  Future<Map<String, dynamic>> getMonthlyTeacherAttendanceReport(
      String teacherId, String startDate, String endDate) async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return {};

    // جلب بيانات الحضور للمدرس بين تاريخين
    List<Map<String, dynamic>> attendanceData = await mydb.rawQuery('''
    SELECT date_day, state
    FROM teacher_attendance
    WHERE teacher_id = ?
    AND date_day BETWEEN ? AND ?
    ORDER BY date_day ASC
  ''', [teacherId, startDate, endDate]);

    List<Map<String, dynamic>> teacherNameQuery = await mydb.rawQuery('''
    SELECT tech_name
    FROM teacher
    WHERE id = ?
  ''', [teacherId]);

    String teacherName =
        teacherNameQuery.isNotEmpty ? teacherNameQuery.first['tech_name'] : '';

    int attendanceCount = 0;
    int absenceCount = 0;
    int permissionCount = 0;
    int lateCount = 0;

    // تصنيف الحضور
    for (var record in attendanceData) {
      String status = record['state'] ?? '';
      switch (status) {
        case '1':
          attendanceCount++;
          break;
        case '2':
          absenceCount++;
          break;
        case '4':
          permissionCount++;
          break;
        case '3':
          lateCount++;
          break;
      }
    }

    // حساب إجمالي الأيام
    int totalDays =
        attendanceCount + absenceCount + permissionCount + lateCount;

    // حساب نسبة الحضور
    double attendanceRate =
        totalDays > 0 ? (attendanceCount / totalDays) * 100 : 0.0;

    // إرجاع التقرير في تنسيق مناسب
    return {
      "teacher_id": teacherId,
      "teacher_name": teacherName,
      "attendanceCount": attendanceCount,
      "absenceCount": absenceCount,
      "permissionCount": permissionCount,
      "lateCount": lateCount,
      "attendanceRate": attendanceRate.toStringAsFixed(0), // كنسبة 0%
    };
  }
}
