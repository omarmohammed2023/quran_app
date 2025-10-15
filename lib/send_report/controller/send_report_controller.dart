import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/function/set_today_date.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/month_report/data/month_report_data.dart';
import 'package:system_quran/session/data/model/session_model.dart';
import 'package:system_quran/student/data/model/student_model.dart';
import '../../add_stu_to_session/data/model/data_view_model.dart';
import '../../core/class/crud.dart';
import '../../daily_report/data/model/surahs.dart';
import '../../daily_report/data/model/type_daily_report.dart';
import '../../sqldata/data/sqlift.dart';
import 'package:system_quran/lessons/session_lessons/data/session_lesson_data.dart';
import 'package:system_quran/lessons/session_lessons/data/model/session_lesson_model.dart';

class SendReportController extends GetxController {
  final MyServices myServices = Get.find();
  final SqlDB sqlDB = SqlDB();
  final MonthReportData monthReportData;
  final SessionLessonData sessionLessonData = SessionLessonData(Crud());
  SendReportController(this.monthReportData);
  var reportDisplayOption = "التقرير فقط".obs;

  TextEditingController dataReport = TextEditingController();
  var dailyReport = ''.obs;
  var isLoading = false.obs;
  RxString selectedSession = "".obs;
  RxBool isReportEnabled = true.obs;
  var sessions = <SessionModel>[].obs;

  // الحقول الجديدة
  var isExitTimeEnabled = false.obs;
  TextEditingController exitTimeController = TextEditingController();

  var isCustomLessonEnabled = false.obs;
  var lessonControllers = <TextEditingController>[].obs;

  void addLessonField() {
    lessonControllers.add(TextEditingController());
  }

  void removeLessonField(int index) {
    lessonControllers.removeAt(index);
  }

  List<String> getEnteredLessons() {
    return lessonControllers.map((c) => c.text).where((t) => t.isNotEmpty).toList();
  }

  var students = <StudentModel>[].obs;
  var allStudentsSession = <ViewStudentSessionModel>[].obs;
  var stuSession = <ViewStudentSessionModel>[].obs;
  List<TypeDailyReportModel> reportType = [
    TypeDailyReportModel(id: "1", type: "حفظ"),
    TypeDailyReportModel(id: "2", type: "مراجعه"),
  ];

  @override
  void onInit() {
    dataReport.text = setTodayDate();
    _loadLocalData();
    super.onInit();
  }

  // تحميل البيانات المحلية
  Future<void> _loadLocalData() async {
    students.assignAll(
      (await monthReportData.getStudentsFromLocal()).map((data) => StudentModel.fromJson(data)).toList(),
    );

    sessions.assignAll(
      (await monthReportData.getSessionsFromLocal()).map((data) => SessionModel.fromJson(data)).toList(),
    );

    allStudentsSession.assignAll(
      (await monthReportData.getAllSessionStudentFromLocal())
          .map((data) => ViewStudentSessionModel.fromJson(data))
          .toSet()
          .toList(),
    );
  }

  // دالة لجلب طلاب الحلقة المحددة
  Future<List<ViewStudentSessionModel>> getStudentsForSession(String sessionId) async {
    return allStudentsSession.where((data) => data.sessionId == sessionId).toList();
  }

  Future<void> generateDailyReport(String date) async {
    try {
      isLoading.value = true;

      // جلب طلاب الحلقة المحددة
      stuSession.assignAll(await getStudentsForSession(selectedSession.value));

      // جلب اسم الحلقة المختارة
      String sessionName = sessions
          .firstWhere((session) => session.sessionId == selectedSession.value,
              orElse: () => SessionModel(
                  sessionId: '',
                  sessionName: 'غير معروف',
                  sessionDataCreate: '',
                  sessionLocation: '',
                  sessionDataStudy: '',
                  sessionType: '',
                  sessionTypeCat: '',
                  schoolID: ''))
          .sessionName;

      // جلب الدروس من جدول الدروس
      List<SessionLessonModel> lessons = await _fetchLessonsForSession(date);

      // جلب أسماء الكتب المرتبطة بالدروس
      Map<String, String> bookTitles = await _fetchBookTitles();

      // تصنيف الطلاب بناءً على الحضور والغياب
      List<String> presentStudents = [];
      List<String> absentStudents = [];
      List<String> lateStudents = [];
      List<String> excusedStudents = [];
      List<String> didNotListenStudents = [];
      List<String> noReportStudents = [];

      for (var student in stuSession) {
        var attendance = await getAttendanceForDate(date, student.studentId);
        var dailyReport = await getDailyReportForDate(date, student.studentId);

        String studentWithNotes = student.studentName;
        if (attendance['notes'] != null && attendance['notes'].toString().trim().isNotEmpty) {
          studentWithNotes += " (${attendance['notes']})";
        }

        if (attendance.isNotEmpty) {
          switch (attendance['state']) {
            case '1':
              presentStudents.add(studentWithNotes);
              break;
            case '2':
              absentStudents.add(studentWithNotes);
              break;
            case '3':
              lateStudents.add(studentWithNotes);
              break;
            case '4':
              excusedStudents.add(studentWithNotes);
              break;
          }
        }

        if (dailyReport.isEmpty && attendance['state'] != '2' && attendance['state'] != '4') {
          noReportStudents.add(student.studentName);
        }
      }

      didNotListenStudents.addAll(noReportStudents);

      String report = '''
🔘 **متابعة الطلاب لحلقة $sessionName** 🔘

📅   التاريخ :  $date
🕑   اليوم :   ${getDayName(DateTime.parse(date).weekday)}
${isExitTimeEnabled.value ? "🕓 تم الخروج الساعة : ${exitTimeController.text}" : ""}
🛑 **الغياب** 🛑
${absentStudents.isEmpty ? 'لا يوجد' : _formatListWithNumbers(absentStudents)}

✅ **الحاضرين** ✅
${presentStudents.isEmpty ? 'لا يوجد' : _formatListWithNumbers(presentStudents)}

🕒 **المتأخرين** 🕒
${lateStudents.isEmpty ? 'لا يوجد' : _formatListWithNumbers(lateStudents)}

📝 **المستأذنين** 📝
${excusedStudents.isEmpty ? 'لا يوجد' : _formatListWithNumbers(excusedStudents)}
 ${reportDisplayOption.value != "الدرس فقط" && didNotListenStudents.isNotEmpty ? "🚫 **الطلاب الذين لم يسمعوا** 🚫\n${_formatListWithNumbers(didNotListenStudents)}" : ""}
${lessons.isNotEmpty ? "ــــــــــ 🌟الدروس والمواضيع المأخوذة🌟ـــــــــ" : ""}
''';
      if (lessons.isNotEmpty) {
        report += _formatListWithNumbers(
          lessons.map((lesson) {
            String bookTitle = bookTitles[lesson.bookId.toString()] ?? "غير معروف";
            return "📖 ${lesson.lessonTitle ?? 'عنوان غير متوفر'} من كتاب $bookTitle /n ${lesson.content ?? ""}";
          }).toList(),
        );
      } else {
        // report += "لا توجد دروس مسجلة لهذا اليوم.";
      }

      // إضافة الدروس اليدوية إذا كانت مفعلة
      if (isCustomLessonEnabled.value) {
        List<String> enteredLessons = getEnteredLessons();
        if (enteredLessons.isNotEmpty) {
          report += "\n🌟 دروس ومواضيع أخرى 🌟\n";
          report += _formatListWithNumbers(enteredLessons);
        }
      }
      report += reportDisplayOption.value != "الدرس فقط" ? "\n\nــــــــــ 🌟التقارير🌟ـــــــــ\n\n" : "";
      report += reportDisplayOption.value != "الدرس فقط" ? await _generateDailyReports(date, stuSession) : "";

      report += "\n🌟تم اصدار التقرير عبر تطبيق حلقتي🌟\nوفقكم الله وسدد خطاكم ...... 🌹";

      dailyReport.value = report;
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء إنشاء التقرير: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, String>> _fetchBookTitles() async {
    try {
      var books = await sessionLessonData.getBooksFromLocal();
      return Map.fromEntries(
        books.map((book) => MapEntry(book['id'].toString(), book['title'])),
      );
    } catch (e) {
      print("Error fetching book titles: $e");
      return {};
    }
  }

  Future<List<SessionLessonModel>> _fetchLessonsForSession(String date) async {
    try {
      var localLessons = await sessionLessonData.getLessonsFromLocal();
      return localLessons
          .map((data) => SessionLessonModel.fromJson(data))
          .where((lesson) => lesson.sessionId == selectedSession.value && lesson.lessonDate == date)
          .toList();
    } catch (e) {
      print("Error fetching lessons from local: $e");
    }

    return [];
  }

// دالة لترقيم القوائم
  String _formatListWithNumbers(List<String> list) {
    return list.asMap().entries.map((entry) {
      int index = entry.key + 1;
      return '$index. ${entry.value}';
    }).join('\n');
  }

  Future<String> _generateDailyReports(String date, List<ViewStudentSessionModel> students) async {
    String reports = '';

    for (var student in students) {
      var dailyReports = await getDailyReportForDate(date, student.studentId);
      if (dailyReports.isNotEmpty) {
        // إضافة اسم الطالب مع تنسيق بسيط
        reports += ' 🌟${student.studentName}:\n';

        // عرض تقارير الطالب
        for (var dailyReport in dailyReports) {
          String reportType = getTypeName(dailyReport['type']);
          String from = '${getSurahName(dailyReport['start_surah_id'])} - ${dailyReport['start_ayah']}';
          String to = '${getSurahName(dailyReport['end_surah_id'])} - ${dailyReport['end_ayah']}';
          String notes = dailyReport['notes']?.toString().trim() ?? '';
          String evaluation = dailyReport['evaluation']?.toString().trim() ?? '';

          reports += '    -${reportType == "حفظ" ? "حفظ" : "مراجعة"}:\n';
          reports += '        من: $from\n';
          reports += '        إلى: $to\n';
          if (evaluation.isNotEmpty) {
            reports += '        التقييم: ${reportEvaluationText(evaluation)}\n';
          }

          if (notes.isNotEmpty) {
            reports += '        ملاحظات: $notes\n';
          }
        }

        // فصل بين طالب وآخر
        reports += '────────────────────\n';
      }
    }

    return reports.isEmpty ? 'لا يوجد تقارير لهذا اليوم' : reports;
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
        return 'جيد جداً';
      case '5':
        return 'ممتاز';
      default:
        return 'لا يوجد تقييم';
    }
  }

  // دالة لجلب بيانات الحضور والغياب ليوم معين لطالب محدد
  Future<Map<String, dynamic>> getAttendanceForDate(String date, String studentId) async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return {};

    List<Map<String, dynamic>> attendanceData = await mydb.rawQuery('''
    SELECT 
      student.student_name, 
      attendance.state,
      attendance.notes 
    FROM 
      attendance 
    JOIN 
      student ON attendance.student_id = student.student_id 
    WHERE 
      attendance.date_day = ? 
      AND attendance.student_id = ?
  ''', [date, studentId]);

    return attendanceData.isNotEmpty ? attendanceData.first : {};
  }

  // دالة لجلب التقرير اليومي للحفظ والمراجعة لطالب محدد
  // دالة لجلب التقرير اليومي للحفظ والمراجعة لطالب محدد
  Future<List<Map<String, dynamic>>> getDailyReportForDate(String date, String studentId) async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return [];

    List<Map<String, dynamic>> dailyReportData = await mydb.rawQuery('''
    SELECT 
      student.student_name, 
      daily_report.type, 
      daily_report.start_surah_id, 
      daily_report.start_ayah, 
      daily_report.end_surah_id, 
      daily_report.end_ayah, 
      daily_report.evaluation, 
      daily_report.notes 
    FROM 
      daily_report 
    JOIN 
      student ON daily_report.student_id = student.student_id 
    WHERE 
      daily_report.date = ?
      AND daily_report.student_id = ?
  ''', [date, studentId]);

    return dailyReportData;
  }

  // دالة مساعدة للحصول على اسم اليوم
  String getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'الاثنين';
      case 2:
        return 'الثلاثاء';
      case 3:
        return 'الأربعاء';
      case 4:
        return 'الخميس';
      case 5:
        return 'الجمعة';
      case 6:
        return 'السبت';
      case 7:
        return 'الأحد';
      default:
        return '';
    }
  }

  // دالة للحصول على اسم السورة
  String getSurahName(int? surahId) {
    return DataQuran.surahs.firstWhere(
      (surah) => surah['id'].toString() == surahId.toString(),
      orElse: () => {"name": "غير معروفة"},
    )['name'];
  }

  // دالة للحصول على نوع التقرير
  String getTypeName(String? typeID) {
    return reportType
        .firstWhere(
          (typ) => typ.id == typeID.toString(),
          orElse: () => TypeDailyReportModel(id: "", type: ""),
        )
        .type;
  }

  Future<void> selectDate(BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text = "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }
}
