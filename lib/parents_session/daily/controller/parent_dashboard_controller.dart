import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/function/get_name_day_from_date.dart';
import '../../../core/class/crud.dart';
import '../../../core/service/services.dart';
import 'package:quran/quran.dart' as quran;
import '../../../attendance/data/model/attendance_model.dart';
import '../../../daily_report/data/model/daily_report.dart';
import '../../../daily_report/sum_count_page.dart';
import '../../../sqldata/data/sqlift.dart';
import '../data/parent_dashboard_data.dart';

class ParentDashboardController extends GetxController {
  final ParentDashboardData dashboardData;
  final MyServices myServices = Get.find();
  final SqlDB sqlDB = SqlDB();

  // الحالة
  var isLoading = true.obs;

  // المتغيرات
  RxString selectedStudent = "".obs;
  RxString selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now()).obs;
  TextEditingController dateController = TextEditingController();

  // البيانات
  var todayAttendanceStatus = "".obs;
  var todayAttendanceNotes = "".obs;
  var todayReport = <DailyReportModel>[].obs;
  var lastFiveAttendance = <AttendanceModel>[].obs;
  var lastFiveReports = <DailyReportModel>[].obs;

  ParentDashboardController() : dashboardData = ParentDashboardData(Get.put(Crud()));

  @override
  void onInit() {
    super.onInit();
    dateController.text = formatDateWithDay(selectedDate.value);
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      String? firstStudentId = await getFirstStudentId();
      if (firstStudentId != null) {
        selectedStudent.value = firstStudentId;
        await loadStudentData(firstStudentId);
      }
    } catch (_) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تحميل البيانات الأولية');
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> getFirstStudentId() async {
    String studentsJson = myServices.sharedPreferences.getString('students') ?? "[]";
    List<dynamic> students = jsonDecode(studentsJson);
    return students.isNotEmpty ? students.first['student_id'].toString() : null;
  }

  Future<void> loadStudentData(String studentId) async {
    isLoading.value = true;
    try {
      var response = await dashboardData.getStudentData(studentId: studentId);

      if (response['status'] == 'success') {
        // تحديث بيانات الحضور
        lastFiveAttendance.assignAll((response['attendance'] as List).map((e) => AttendanceModel.fromJson(e)).toList());

        // تحديث بيانات التقارير
        lastFiveReports.assignAll((response['reports'] as List).map((e) => DailyReportModel.fromJson(e)).toList());

        // حفظ البيانات محلياً
        await _saveLocalData(studentId, response);

        // تحديث بيانات اليوم
        _updateTodayData(studentId);
      }
    } catch (_) {
      await _loadLocalData(studentId);
      Get.snackbar('تحذير', 'تم تحميل البيانات المحفوظة محلياً');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _saveLocalData(String studentId, Map<String, dynamic> data) async {
    Database? db = await sqlDB.db;

    // حفظ بيانات الحضور
    await db!.delete('attendance', where: 'student_id = ?', whereArgs: [studentId]);
    for (var item in data['attendance']) {
      await db.insert('attendance', item);
    }

    // حفظ بيانات التقارير
    await db.delete('daily_report', where: 'student_id = ?', whereArgs: [studentId]);
    for (var item in data['reports']) {
      await db.insert('daily_report', item);
    }
  }

  Future<void> _loadLocalData(String studentId) async {
    Database? db = await sqlDB.db;

    // جلب بيانات الحضور المحفوظة
    var attendanceData = await db!
        .query('attendance', where: 'student_id = ?', whereArgs: [studentId], orderBy: 'date_day DESC', limit: 5);
    lastFiveAttendance.assignAll(attendanceData.map((e) => AttendanceModel.fromJson(e)).toList());

    // جلب بيانات التقارير المحفوظة
    var reportsData =
        await db.query('daily_report', where: 'student_id = ?', whereArgs: [studentId], orderBy: 'date DESC', limit: 5);
    lastFiveReports.assignAll(reportsData.map((e) => DailyReportModel.fromJson(e)).toList());

    _updateTodayData(studentId);
  }

  void _updateTodayData(String studentId) {
    final date = selectedDate.value;

    // تحديث حالة الحضور اليومي
    todayAttendanceStatus.value = lastFiveAttendance
        .firstWhere(
          (a) => a.dateDay == date && a.studentId == studentId,
          orElse: () => AttendanceModel(
            id: '',
            studentId: '',
            dateDay: '',
            state: '0',
            notes: '',
            schoolId: '',
            sessionId: '',
          ),
        )
        .state;
    todayAttendanceNotes.value = lastFiveAttendance
        .firstWhere(
          (a) => a.dateDay == date && a.studentId == studentId,
          orElse: () => AttendanceModel(
            id: '',
            studentId: '',
            dateDay: '',
            state: '0',
            notes: '',
            schoolId: '',
            sessionId: '',
          ),
        )
        .notes;

    // تحديث تقرير اليوم
    todayReport.assignAll(lastFiveReports.where((r) => r.date == date).toList());
  }

  String reportEvaluationText(String evaluation) {
    switch (evaluation) {
      case '1':
        return 'ضعيف';
      case '2':
        return 'مقبول';
      case '3':
        return 'جيد';
      case '4':
        return 'جيد جدًا';
      case '5':
        return 'ممتاز';
      default:
        return 'لا يوجد تقييم';
    }
  }

  Future<void> selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      selectedDate.value = DateFormat('yyyy-MM-dd').format(pickedDate);
      dateController.text = formatDateWithDay(selectedDate.value);
      if (selectedStudent.value.isNotEmpty) {
        _updateTodayData(selectedStudent.value);
      }
    }
  }

  String getAttendanceStatus(String state) {
    switch (state) {
      case '1':
        return 'حاضر';
      case '2':
        return 'غائب';
      case '3':
        return 'متأخر';
      case '4':
        return 'مستأذن';
      default:
        return 'لا يوجد حضور';
    }
  }

  String calculateMemorizationAmountFromReport(DailyReportModel report) {
    String memorizationAmount = QuranPageCalculator.calculateMemorization(
      fromSurah: report.startSurahId,
      fromAyah: report.startAyah,
      toSurah: report.endSurahId,
      toAyah: report.endAyah,
    );
    return memorizationAmount;
  }
}
