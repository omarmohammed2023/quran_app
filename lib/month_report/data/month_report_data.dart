import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';
import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import '../../sqldata/data/sqlift.dart';

class MonthReportData {
  final Crud crud;
  MyServices myServices = Get.find();
  MonthReportData(this.crud);

  final SqlDB sqlDB = SqlDB();

  Future<List<Map<String, dynamic>>> getStudentsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("student") : [];
  }

  Future<List<Map<String, dynamic>>> getBooksFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("books") : [];
  }

  Future<List<Map<String, dynamic>>> getSessionsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("session_create") : [];
  }

  Future<bool> isDailyReportEmpty() async {
    Database? mydb = await sqlDB.db;
    final List<Map<String, dynamic>> result = await mydb!.query('daily_report');
    return result.isEmpty;
  }

  Future<List<Map<String, dynamic>>> getAllSessionStudentFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("view_student_sessions") : [];
  }

  Future<List<Map<String, dynamic>>> getAttendanceBetweenDates(
      String studentId, String forDate, String toDate) async {
    Database? mydb = await sqlDB.db; // تأكد من فتح قاعدة البيانات
    if (mydb == null) return [];

    List<Map<String, dynamic>> result = await mydb.rawQuery('''
      SELECT * FROM attendance
      WHERE student_id = ?
      AND date_day BETWEEN ? AND ?
      ORDER BY date_day ASC
    ''', [studentId, forDate, toDate]);

    print(result);
    return result;
  }

  Future<dynamic> getMonthlyAttendance(String studentId, String month) async {
    var response = await crud.postData(AppLink.getReportsMonth, {
      'studentId': studentId,
      'month': month,
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getMonthlyReport(String schoolID, String startDate,
      String endDate, String sessionID) async {
    var response = await crud.postData(AppLink.getReport, {
      'schoolID': schoolID,
      'startDate': startDate,
      'endDate': endDate,
      'sessionID': sessionID,
    });
    print('-------$response');

    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getDataMonthly() async {
    var response = await crud.postData(AppLink.getReportsMonth, {
      'schoolID': myServices.sharedPreferences.getString("schoolId"),
      'role': myServices.sharedPreferences.getString("role"),
      'teacher_id': myServices.sharedPreferences.getString("teacherId") ?? "",
    });

    return response.fold((l) => l, (r) => r);
  }

  Future<Map<String, dynamic>> getReportDetails(
      String startDate, String endDate, int studentId) async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return {};

    // متغيرات لتخزين البيانات
    List<Map<String, dynamic>> firstRecitation = [];
    List<Map<String, dynamic>> lastRecitation = [];
    List<Map<String, dynamic>> firstReview = [];
    List<Map<String, dynamic>> lastReview = [];

    // جلب أقل وأكبر تاريخ للحفظ
    final dateSave = await mydb.rawQuery('''
    SELECT MIN(date) AS min_date, MAX(date) AS max_date
    FROM daily_report
    WHERE date BETWEEN ? AND ?
      AND type = "1"  -- النوع "1" للحفظ
      AND student_id = ?
      AND school_id = ?
  ''', [
      startDate,
      endDate,
      studentId,
      myServices.sharedPreferences.getString("schoolId")
    ]);

    String? minDateSave =
        dateSave.isNotEmpty ? dateSave.first['min_date'] as String? : null;
    String? maxDateSave =
        dateSave.isNotEmpty ? dateSave.first['max_date'] as String? : null;

    // جلب أول وآخر تسميع للحفظ
    if (minDateSave != null) {
      final first = await mydb.rawQuery('''
      SELECT student_id, type, start_surah_id, start_ayah, end_surah_id, end_ayah
      FROM daily_report
      WHERE date = ?
        AND type = "1"
        AND student_id = ?
      LIMIT 1
    ''', [minDateSave, studentId]);
      firstRecitation.addAll(first);
    }

    if (maxDateSave != null) {
      final last = await mydb.rawQuery('''
      SELECT student_id, type, start_surah_id, start_ayah, end_surah_id, end_ayah
      FROM daily_report
      WHERE date = ?
        AND type = "1"
        AND student_id = ?
      ORDER BY date DESC
      LIMIT 1
    ''', [maxDateSave, studentId]);
      lastRecitation.addAll(last);
    }

    // جلب أقل وأكبر تاريخ للمراجعة
    final datesReview = await mydb.rawQuery('''
    SELECT MIN(date) AS min_date, MAX(date) AS max_date
    FROM daily_report
    WHERE date BETWEEN ? AND ?
      AND type = "2"  -- النوع "2" للمراجعة
      AND student_id = ?
      AND school_id = ?
  ''', [
      startDate,
      endDate,
      studentId,
      myServices.sharedPreferences.getString("schoolId")
    ]);

    String? minDateRe = datesReview.isNotEmpty
        ? datesReview.first['min_date'] as String?
        : null;
    String? maxDateRe = datesReview.isNotEmpty
        ? datesReview.first['max_date'] as String?
        : null;

    // جلب أول وآخر تسميع للمراجعة
    if (minDateRe != null) {
      final first = await mydb.rawQuery('''
      SELECT student_id, type, start_surah_id, start_ayah, end_surah_id, end_ayah
      FROM daily_report
      WHERE date = ?
        AND type = "2"
        AND student_id = ?
      LIMIT 1
    ''', [minDateRe, studentId]);
      firstReview.addAll(first);
    }

    if (maxDateRe != null) {
      final last = await mydb.rawQuery('''
      SELECT student_id, type, start_surah_id, start_ayah, end_surah_id, end_ayah
      FROM daily_report
      WHERE date = ?
        AND type = "2"
        AND student_id = ?
      ORDER BY date DESC
      LIMIT 1
    ''', [maxDateRe, studentId]);
      lastReview.addAll(last);
    }

    // إرجاع البيانات بالتنسيق المطلوب
    return {
      'firstRecitation': firstRecitation,
      'lastRecitation': lastRecitation,
      'firstReview': firstReview,
      'lastReview': lastReview,
    };
  }

  Future<Map<String, dynamic>> getMonthlyAttendanceReport(
      String studentId, String startDate, String endDate) async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return {};

    // جلب بيانات الحضور بين تاريخين
    List<Map<String, dynamic>> attendanceData = await mydb.rawQuery('''
    SELECT date_day, state
    FROM attendance
    WHERE student_id = ?
    AND date_day BETWEEN ? AND ?
    ORDER BY date_day ASC
  ''', [studentId, startDate, endDate]);

    List<Map<String, dynamic>> studentNameQuery = await mydb.rawQuery('''
    SELECT student_name
    FROM student
    WHERE student_id = ?
  ''', [studentId]);

    String studentName = studentNameQuery.isNotEmpty
        ? studentNameQuery.first['student_name']
        : '';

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
      "student_id": studentId,
      "student_name": studentName,
      "attendanceCount": attendanceCount,
      "absenceCount": absenceCount,
      "permissionCount": permissionCount,
      "lateCount": lateCount,
      "attendanceRate":
          attendanceRate.toStringAsFixed(0), // النسبة بصيغة رقمية 0.00%
    };
  }
}
