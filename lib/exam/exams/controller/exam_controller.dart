import 'dart:math';

import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/function/checkinternet.dart';
import 'package:system_quran/exam/exams/data/exam_data.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';
import 'package:system_quran/sqldata/function/fun_storage.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:quran/quran.dart' as quran;
import 'package:workmanager/workmanager.dart';

import '../../../daily_report/data/model/surahs.dart';
import '../../evaluation/criteria/controller/evaluation_criteria_controller.dart';
import '../../../homePage/controller/homepage_controller.dart';
import '../../../linkapi.dart';
import '../../../main.dart';
import '../../types/controller/exam_type_controller.dart';

class ExamController extends GetxController {
  final ExamData examData = ExamData();
  SqlDB sqlDB = SqlDB();
  var isLoading = false.obs;
  var exams = [].obs;

  var students = [].obs;
  var studentsFilter = [].obs;
  var sessions = [].obs;
  RxString selectedSession = "".obs;
  RxString selectedSessionByViewerSession = "".obs;
  RxString selectedStudent = "".obs;
  var selectedFilterType = 'all'.obs;
  var selectedMonth = ''.obs;
  var filteredExams = <Map<String, dynamic>>[].obs;

  final startDateController = TextEditingController();
  final endDateController = TextEditingController();

  var examTypes = [].obs;
  var criteria = [].obs;
  var evaluationDetails = <Map<String, dynamic>>[].obs;
  var selectedSessionId = ''.obs;
  var selectedStudentId = ''.obs;
  var selectedExamTypeId = ''.obs;
  RxString selectedStartSurahId = ''.obs;
  RxString selectedCheckSurahId = ''.obs;
  var selectedEndSurahId = ''.obs;
  var selectedStartAyah = ''.obs;
  var selectedCheckAyah = ''.obs;
  var selectedEndAyah = ''.obs;
  InternetChecker internetChecker = Get.find();
  var examDate = TextEditingController();
  var examMonth = ''.obs;
  var ayatForList = <Map<String, String>>[].obs;
  var ayatToList = <Map<String, String>>[].obs;
  List<Map<String, dynamic>> questionsList = []; // قائمة الأسئلة المضافة
  int currentQuestionNumber = 1; // عداد لرقم السؤال
  List<Map<String, dynamic>> examResults = [];

  final List<String> months = [
    "يناير", // January
    "فبراير", // February
    "مارس", // March
    "أبريل", // April
    "مايو", // May
    "يونيو", // June
    "يوليو", // July
    "أغسطس", // August
    "سبتمبر", // September
    "أكتوبر", // October
    "نوفمبر", // November
    "ديسمبر" // December
  ];
  final isExamSending = false.obs; // لمنع التكرار
  final isExamBatchSending = false.obs;
  MyServices myServices = Get.find();

  RxList<Map<String, dynamic>> studentExams = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> sessionExams = <Map<String, dynamic>>[].obs;
  @override
  void onInit() async {
    await sendStoredExams();
    await fetchSessions();
    await fetchStudent();
    await fetchExams();
    await fetchExamTypes();
    await fetchCriteria();
    super.onInit();
    internetChecker.registerCallback(_handleInternetChange);
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶  الاتصال بالإنترنت متاح الآن في  الاختبارات  .");
      await sendStoredExams();
    } else {
      print("🚫  الاتصال بالإنترنت مفقود في شاشة  الاختبارات.");
    }
  }

  void applyFilters() {
    if (selectedFilterType.value == 'all') {
      filteredExams.assignAll(sessionExams);
      return;
    }

    if (selectedFilterType.value == 'date_range') {
      _filterByDateRange();
    }
  }

  void _filterByDateRange() {
    final startDateStr = startDateController.text;
    final endDateStr = endDateController.text;

    if (startDateStr.isEmpty || endDateStr.isEmpty) {
      filteredExams.clear();
      return;
    }

    try {
      final dateFormat =
          DateFormat('yyyy-MM-dd'); // تأكد من تطابق هذا التنسيق مع بياناتك
      final startDate = dateFormat.parse(startDateStr);
      final endDate = dateFormat
          .parse(endDateStr)
          .add(const Duration(days: 1)); // لتشمل اليوم الأخير

      filteredExams.assignAll(sessionExams.where((exam) {
        final examDateStr = exam['exam_date']?.toString() ?? '';
        if (examDateStr.isEmpty) return false;

        try {
          final examDate = dateFormat.parse(examDateStr);
          return examDate.isAtSameMomentAs(startDate) ||
              examDate.isAfter(startDate) && examDate.isBefore(endDate);
        } catch (e) {
          return false;
        }
      }).toList());
    } catch (e) {
      print('خطأ في تحليل التاريخ: $e');
      filteredExams.clear();
    }
  }

  void clearFiled({bool back = true}) {
    // selectedStudentId.value = '';
    selectedExamTypeId.value = '';
    examDate.clear();
    examResults.clear();
    examMonth.value = '';
    selectedStartSurahId.value = '';
    selectedCheckSurahId.value = '';
    selectedEndSurahId.value = '';
    selectedStartAyah.value = '';
    selectedCheckAyah.value = '';
    selectedEndAyah.value = '';
    questionsList.clear();
    currentQuestionNumber = 1;
    if (back) {
      Get.close(1);
    }

    // Get.off(() => ExamScreen(), transition: Transition.rightToLeft);
  }

  /// دالة تُرجع List<Map> بحيث يحتوي كل امتحان على قائمة أسئلته وتقييماتها
  Future<List<Map<String, dynamic>>> getStudentExamDetails() async {
    // 1) الامتحانات
    final exams = await sqlDB.readData('''
  SELECT 
    ex.*, 
    et.type_name,
    st.student_name
  FROM exams AS ex
  LEFT JOIN exam_types AS et ON ex.exam_type_id = et.exam_type_id
  LEFT JOIN student AS st ON ex.student_id = st.student_id
  WHERE ex.student_id = ${selectedStudent.value}
  ORDER BY ex.exam_id DESC
''');
    if (exams.isEmpty) {
      Get.snackbar('لا توجد بيانات', 'لم يتم العثور على اختبارات لهذا الطالب',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return [];
    }

    // 2) الأسئلة
    final questions = await sqlDB.readData('''
    SELECT q.*
    FROM exam_questions AS q
    WHERE q.exam_id IN (${exams.map((e) => e['exam_id']).join(',')})
  ''');

    // 3) التقييمات
    final evals = await sqlDB.readData('''
    SELECT ev.*, ec.description AS criterion_description ,ec.full_mark,ec.deduction_value
    FROM exam_evaluations AS ev
    LEFT JOIN evaluation_criteria AS ec ON ev.criterion_id = ec.criterion_id
    WHERE ev.exam_id IN (${exams.map((e) => e['exam_id']).join(',')})
  ''');

    // 4) دمج البيانات في بنية واحدة
    final List<Map<String, dynamic>> merged = [];

    for (final exam in exams) {
      final examQuestions =
          questions.where((q) => q['exam_id'] == exam['exam_id']).map((q) {
        final qEvaluations = evals
            .where((ev) =>
                ev['exam_id'] == exam['exam_id'] &&
                ev['question_number'] == q['question_id'])
            .toList();
        return {
          ...q,
          'evaluations': qEvaluations,
        };
      }).toList();

      merged.add({
        ...exam,
        'questions': examQuestions,
      });
    }

    // خزّنها لتستخدمها الواجهة إن أردت
    studentExams.value = merged; // RxList في الكونترولر
    return merged;
  }

  Future<void> fetchStudentsBySessionId(String sessionId) async {
    if (sessionId.isEmpty) {
      studentsFilter.clear();
      return;
    }

    final rows = await sqlDB.readData(
      '''
    SELECT student_id, student_name
    FROM view_student_sessions
    WHERE session_id = $sessionId
    ORDER BY student_name
    ''', // هنا نمرر القيمة بأمان
    );

    studentsFilter.assignAll(rows);
  }

  Future<List<Map<String, dynamic>>> getSessionExamDetails() async {
    final sessionId =
        selectedSessionByViewerSession.value; // عرّف selectedSession لديك
    if (sessionId.isEmpty) return [];

    /// ✳️  نحضر أوّلاً طلاب الحلقة
    final students = await sqlDB.readData('''
    SELECT student_id, student_name
    FROM view_student_sessions
    WHERE session_id = $sessionId
  ''');

    if (students.isEmpty) {
      Get.snackbar('لا توجد بيانات', 'لم يتم العثور على طلاب لهذه الحلقة',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return [];
    }

    // IDs بالشكل '1,2,3'
    final studentIds = students.map((e) => e['student_id']).join(',');

    /// ✳️  1) الاختبارات
    final exams = await sqlDB.readData('''
    SELECT ex.*, et.type_name, vs.student_name, vs.session_name
    FROM exams               AS ex
    LEFT JOIN exam_types     AS et  ON ex.exam_type_id = et.exam_type_id
    LEFT JOIN view_student_sessions AS vs ON vs.student_id = ex.student_id
    WHERE ex.student_id IN ($studentIds) AND vs.session_id = $sessionId
    ORDER BY ex.exam_id DESC
  ''');

    if (exams.isEmpty) {
      Get.snackbar(
          'لا توجد بيانات', 'لم يتم العثور على اختبارات لطلاب هذه الحلقة',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return [];
    }

    /// ✳️  2) الأسئلة
    final questions = await sqlDB.readData('''
    SELECT *
    FROM exam_questions
    WHERE exam_id IN (${exams.map((e) => e['exam_id']).join(',')})
  ''');

    /// ✳️  3) التقييمات
    final evals = await sqlDB.readData('''
    SELECT ev.*, ec.description AS criterion_description ,ec.full_mark,ec.deduction_value
    FROM exam_evaluations AS ev
    LEFT JOIN evaluation_criteria AS ec ON ev.criterion_id = ec.criterion_id
    WHERE ev.exam_id IN (${exams.map((e) => e['exam_id']).join(',')})
  ''');

    /// ✳️  4) الدمج
    final merged = <Map<String, dynamic>>[];
    for (final exam in exams) {
      final examQuestions =
          questions.where((q) => q['exam_id'] == exam['exam_id']).map((q) {
        final qEvaluations = evals
            .where((ev) =>
                ev['exam_id'] == exam['exam_id'] &&
                ev['question_number'] == q['question_id'])
            .toList();
        return {
          ...q,
          'evaluations': qEvaluations,
        };
      }).toList();

      merged.add({
        ...exam,
        'questions': examQuestions,
      });
    }

    // خزّنها في Rx لتستخدمها واجهة «حسب الحلقات»
    filteredExams.value = merged;
    sessionExams.value = merged;
    return merged;
  }

  Future<void> addExam() async {
    if (isExamSending.value) return;
    isExamSending.value = true;

    try {
      await _storeExamLocally(); // ⬅️ التخزين
      if (internetChecker.isConnected.value) {
        await sendStoredExams(); // ⬅️ إرسال فوري إن وُجد نت
      } else {
        Workmanager().registerPeriodicTask(
          // ⬅️ جدولة في الخلفية
          "send_exams_task",
          "send_exams",
          frequency: const Duration(minutes: 15),
          constraints: Constraints(networkType: NetworkType.connected),
          backoffPolicy: BackoffPolicy.exponential,
          backoffPolicyDelay: const Duration(minutes: 5),
        );
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isExamSending.value = false;
    }
  }

  Future<void> _storeExamLocally() async {
    final db = await sqlDB.db;
    if (db == null) {
      Get.snackbar('خطأ', 'فشل الاتصال بقاعدة البيانات',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      // بيانات الاختبار الأساسية
      final examData = {
        'student_id': selectedStudentId.value,
        'school_id': myServices.sharedPreferences.getString('schoolId'),
        'exam_type_id': selectedExamTypeId.value,
        'exam_date': examDate.text,
        'exam_month': examMonth.value,
        'start_surah_id': selectedStartSurahId.value,
        'start_ayah': selectedStartAyah.value,
        'end_surah_id': selectedEndSurahId.value,
        'end_ayah': selectedEndAyah.value,
        'is_synced': 1,
      };

      // 🔍 تحقق من وجود اختبار مطابق مسبقًا
      final existingExam = await db.query(
        'exams',
        where: '''
        student_id = ? AND 
        exam_type_id = ? AND 
        exam_date = ? AND 
        exam_month = ? AND 
        start_surah_id = ? AND 
        start_ayah = ? AND 
        end_surah_id = ? AND 
        end_ayah = ?
      ''',
        whereArgs: [
          examData['student_id'],
          examData['exam_type_id'],
          examData['exam_date'],
          examData['exam_month'],
          examData['start_surah_id'],
          examData['start_ayah'],
          examData['end_surah_id'],
          examData['end_ayah'],
        ],
      );

      if (existingExam.isNotEmpty) {
        Get.snackbar('مكرر', 'تم إضافة الاختبار من قبل',
            backgroundColor: const Color.fromARGB(255, 197, 88, 61),
            colorText: Colors.white);
        clearFiled();
        return;
      }

      // ✅ إذا لم يوجد، نُخزن البيانات
      await db.transaction((txn) async {
        final examId = await txn.insert('exams', examData);
        if (examId <= 0) throw 'لم يُحفظ الامتحان محليًا';

        for (final q in questionsList) {
          final questionId = await txn.insert('exam_questions', {
            'exam_id': examId,
            'question_number': q["question_number"],
            'surah_id': q['surah_id'],
            'ayah_number': q['ayah_number'],
            'school_id': examData['school_id'],
            'is_synced': 1,
          });

          for (final c in q['criteria_results'] ?? []) {
            await txn.insert('exam_evaluations', {
              'exam_id': examId,
              'question_number': questionId,
              'criterion_id': c['id'],
              'error_count': c['error_count'],
              'school_id': examData['school_id'],
              'is_synced': 1,
            });
          }
        }
      });

      Get.snackbar('نجاح', 'تم حفظ الاختبار محليًا',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      print('❌ خطأ أثناء التخزين: $e');
      rethrow;
    }
    clearFiled();
  }

  Future<void> sendStoredExams({int retry = 0}) async {
    if (isExamBatchSending.value) return;
    isExamBatchSending.value = true;

    final db = await sqlDB.db;
    final batchId = DateTime.now().millisecondsSinceEpoch;

    try {
      if (!internetChecker.isConnected.value) return;

      final unsyncedExams = await db!.query('exams', where: 'is_synced = 1');
      if (unsyncedExams.isEmpty) return;

      final payload = <Map<String, dynamic>>[];
      // String? studentId = selectedStudentId.value;
      for (final rawExam in unsyncedExams) {
        final exam = Map<String, dynamic>.from(rawExam);
        final examId = exam['exam_id'];
        // exam["student_id"] = studentId;

        final questions = await db.query('exam_questions',
            where: 'exam_id = ? AND is_synced = 1', whereArgs: [examId]);
        final qPayload = <Map<String, dynamic>>[];

        for (final q in questions) {
          final evals = await db.query('exam_evaluations',
              where: 'exam_id = ? AND question_number = ? AND is_synced = 1',
              whereArgs: [examId, q['question_id']]);

          qPayload.add({
            'question_number': q['question_number'],
            'surah_id': q['surah_id'],
            'ayah_number': q['ayah_number'],
            'criteria_results': evals
                .map((e) => {
                      'id': e['criterion_id'],
                      'error_count': e['error_count'],
                    })
                .toList(),
          });
        }

        payload.add({
          ...exam,
          'questions': qPayload,
          'batch_id': batchId,
        });
      }

      final response = await examData.addExamData(payload);

      if (response != null && response['status'] == 'success') {
        final savedExamsCount = response['saved_exams'] ?? 0;
        final List<int> examIds =
            payload.map<int>((e) => e['exam_id'] as int).toList();

        // نص شرط WHERE لاستخدامه في استعلام التحديث
        // مثل: exam_id IN (1,2,3)
        final String examIdsWhereClause = '(${examIds.join(',')})';

        await db.transaction((txn) async {
          // تحديث جدول الامتحانات حسب exam_id
          await txn.update('exams', {'is_synced': 0},
              where: 'exam_id IN $examIdsWhereClause');

          // تحديث جدول الأسئلة حسب exam_id
          await txn.update('exam_questions', {'is_synced': 0},
              where: 'exam_id IN $examIdsWhereClause');

          // تحديث جدول التقييمات حسب exam_id
          await txn.update('exam_evaluations', {'is_synced': 0},
              where: 'exam_id IN $examIdsWhereClause');
        });
        showNotification("ارسال ومزامنة الاختبارات ",
            'تم إرسال $savedExamsCount امتحانًا بنجاح');

        clearFiled(back: false);
      } else if (response != null && response['status'] == 'error') {
        Get.snackbar('مكرر', 'تم إرسال هذا الاختبار من قبل',
            backgroundColor: Colors.orange, colorText: Colors.white);
      } else {
        Get.snackbar('خطأ', 'فشل إرسال البيانات إلى السيرفر',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      print('❌ [Batch $batchId] $e');
      if (retry < 3) {
        await Future.delayed(Duration(seconds: 2));
        await sendStoredExams(retry: retry + 1);
      }
    } finally {
      isExamBatchSending.value = false;
    }
  }

  Future<void> fetchSessions() async {
    var response = await examData.getSessions();
    sessions.value = response;
  }

  Future<void> fetchStudent() async {
    var response = await examData.getStudentsFromLocal();
    students.value = response;
  }

  Future<void> fetchExams() async {
    var response = await examData.getExamsFromLocal();
    if (response.isNotEmpty) {
      exams.value = response;
    } else {
      print("لا توجد بيانات اختبارات محفوظة في اللوكل.");
    }
    isLoading.value = true;

    try {
      final response = await examData.getExams();

      // تحقّق من سلامة الاستجابة
      if (response is Map<String, dynamic> &&
          response['status'] == 'success' &&
          response['data'] is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>;

        /* ──────────────── 1) جدول exams ──────────────── */
        final rawExams = data['exams'];
        if (rawExams is List) {
          final List<Map<String, dynamic>> examsList =
              rawExams.whereType<Map<String, dynamic>>().toList();

          exams.value = examsList; // متغير Rx للواجهة
          await FunStorage().saveDataWithCheck(
            'exams',
            examsList,
            ['exam_id'],
          );
        }

        /* ───────────── 2) جدول exam_questions ───────────── */
        final rawQuestions = data['exam_questions'];
        if (rawQuestions is List) {
          final List<Map<String, dynamic>> questionsList =
              rawQuestions.whereType<Map<String, dynamic>>().toList();

          await FunStorage().saveDataWithCheck(
            'exam_questions',
            questionsList,
            ['question_id'], // غيّرها إلى id إذا كان هذا هو العمود الأساسي عندك
          );
        }

        /* ──────────── 3) جدول exam_evaluations ──────────── */
        final rawEvaluations = data['exam_evaluations'];
        if (rawEvaluations is List) {
          final List<Map<String, dynamic>> evaluationsList =
              rawEvaluations.whereType<Map<String, dynamic>>().toList();

          await FunStorage().saveDataWithCheck('exam_evaluations',
              evaluationsList, ['exam_id', 'question_number', 'criterion_id']);
        }
      } else {
        // Get.snackbar('خطأ', 'فشل في جلب الاختبارات من السيرفر');
      }
    } catch (e) {
      print('Error fetching exams: $e');
      // في حالة عدم الاتصال أو أي خطأ، حمّل البيانات من SQLite
      await fetchExamsFromLocal();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchExamsFromLocal() async {
    var response = await examData.getExamsFromLocal();
    if (response.isNotEmpty) {
      exams.value = response;
    } else {
      print("لا توجد بيانات اختبارات محفوظة في اللوكل.");
    }
  }

  Future<void> fetchExamTypes() async {
    // جلب أنواع الاختبارات
    var response = await examData.getExamTypes();
    if (response.isEmpty) {
      await ExamTypeController().fetchExamTypes();
    }
    response = await examData.getExamTypes();
    examTypes.value = response;
  }

  Future<void> fetchCriteria() async {
    // جلب معايير التقييم
    var response = await examData.getCriteria();
    if (response.isEmpty) {
      await EvaluationCriteriaController().fetchCriteria();
    }
    response = await examData.getCriteria();
    criteria.value = response;

    // تحديث evaluationDetails بناءً على المعايير
    evaluationDetails.value = criteria.map((criterion) {
      return {
        "criterion_id": criterion['criterion_id'],
        "description": criterion['description'] ?? '',
        "full_mark": criterion['full_mark'] ?? 0,
        "error_count": 0,
        "deduction_value": criterion['deduction_value'] ?? 0.0,
        "questions": [],
      };
    }).toList();
  }

  void addQuestionToCriterion(
      int criterionIndex, Map<String, dynamic> question) {
    if (criterionIndex >= 0 && criterionIndex < evaluationDetails.length) {
      if (evaluationDetails[criterionIndex]['questions'] == null) {
        evaluationDetails[criterionIndex]['questions'] = [];
      }
      evaluationDetails[criterionIndex]['questions'].add({
        'question_number': question['question_number'],
        'surah_id': question['surah_id'],
        'ayah_number': question['ayah_number'],
        'school_id': myServices.sharedPreferences.getString("schoolId"),
      });
      evaluationDetails.refresh(); // تحديث الـ observable
    }
  }

  void removeQuestionFromCriterion(int criterionIndex, int questionIndex) {
    if (criterionIndex >= 0 &&
        criterionIndex < evaluationDetails.length &&
        questionIndex >= 0 &&
        questionIndex <
            (evaluationDetails[criterionIndex]['questions']?.length ?? 0)) {
      evaluationDetails[criterionIndex]['questions'].removeAt(questionIndex);
      evaluationDetails.refresh();
    }
  }

  void updateEvaluationDetail(int index, String key, dynamic value) {
    var detail = evaluationDetails[index];
    detail[key] = value;

    // تحديث الخصم المحسوب بناءً على عدد الأخطاء وقيمة الخصم
    if (key == 'criterion_id' || key == 'error_count') {
      var criterion = criteria.firstWhere(
          (c) => c['criterion_id'].toString() == detail['criterion_id'],
          orElse: () => {});
      if (criterion != null) {
        double deductionValue = criterion['deduction_value'] ?? 0.0;
        detail['deduction'] =
            (int.tryParse(detail['error_count'].toString()) ?? 0) *
                deductionValue;
      }
    }

    evaluationDetails[index] = detail;
  }

  void removeEvaluationDetail(int index) {
    evaluationDetails.removeAt(index);
  }

  void increaseErrorCount(int index) {
    if (index >= 0 && index < evaluationDetails.length) {
      evaluationDetails[index]['error_count'] =
          (evaluationDetails[index]['error_count'] ?? 0) + 1;
      updateDeduction(index);
    }
  }

  void decreaseErrorCount(int index) {
    if (index >= 0 &&
        index < evaluationDetails.length &&
        (evaluationDetails[index]['error_count'] ?? 0) > 0) {
      evaluationDetails[index]['error_count'] =
          (evaluationDetails[index]['error_count'] ?? 0) - 1;
      updateDeduction(index);
    }
  }

  void updateDeduction(int index) {
    var detail = evaluationDetails[index];
    var criterion = criteria.firstWhere(
        (c) => c['criterion_id'].toString() == detail['criterion_id'],
        orElse: () => {});
    if (criterion != null) {
      double deductionValue = criterion['deduction_value'] ?? 0.0;
      detail['deduction'] =
          (int.tryParse(detail['error_count'].toString()) ?? 0) *
              deductionValue;
    }
    evaluationDetails[index] = detail;
  }

  void increaseErrorCountForQuestion(int criterionIndex, int questionId) {
    var criterion = evaluationDetails[criterionIndex];
    var questions = criterion['questions'] as List<Map<String, dynamic>>;
    var question = questions.firstWhere((q) => q['question_id'] == questionId,
        orElse: () => {});

    question['error_count'] = (question['error_count'] ?? 0) + 1;
    updateRemainingMarkForQuestion(criterionIndex, questionId);
  }

  void decreaseErrorCountForQuestion(int criterionIndex, int questionId) {
    var criterion = evaluationDetails[criterionIndex];
    var questions = criterion['questions'] as List<Map<String, dynamic>>;
    var question = questions.firstWhere((q) => q['question_id'] == questionId,
        orElse: () => {});

    if ((question['error_count'] ?? 0) > 0) {
      question['error_count'] = (question['error_count'] ?? 0) - 1;
      updateRemainingMarkForQuestion(criterionIndex, questionId);
    }
  }

  void updateRemainingMarkForQuestion(int criterionIndex, int questionId) {
    var criterion = evaluationDetails[criterionIndex];
    var questions = criterion['questions'] as List<Map<String, dynamic>>;
    var question = questions.firstWhere((q) => q['question_id'] == questionId,
        orElse: () => {});

    double fullMark = question['full_mark'] ?? 0.0;
    double deductionValue = question['deduction_value'] ?? 0.0;
    int errorCount = question['error_count'] ?? 0;

    question['remaining_mark'] =
        (fullMark - (errorCount * deductionValue)).clamp(0, fullMark);
  }

  Future<void> selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      controller.text = "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }

  void updateForAyatList(int surahNumber) {
    int totalAyat = quran.getVerseCount(surahNumber);

    ayatForList.value = List<Map<String, String>>.generate(
      totalAyat,
      (index) => {
        "number": "${index + 1}",
        "text": "${index + 1}. ${quran.getVerse(surahNumber, index + 1)}"
      },
    ).toList();

    selectedStartAyah.value =
        ayatForList.isNotEmpty ? ayatForList.first["number"]! : "";
  }

  void updateCheckAyatList(int surahNumber) {
    int totalAyat = quran.getVerseCount(surahNumber);

    ayatForList.value = List<Map<String, String>>.generate(
      totalAyat,
      (index) => {
        "number": "${index + 1}",
        "text": "${index + 1}. ${quran.getVerse(surahNumber, index + 1)}"
      },
    ).toList();

    selectedCheckAyah.value =
        ayatForList.isNotEmpty ? ayatForList.first["number"]! : "";
  }

  void updateToAyatList(int surahNumber) {
    int totalAyat = quran.getVerseCount(surahNumber);

    ayatToList.value = List<Map<String, String>>.generate(
      totalAyat,
      (index) => {
        "number": "${index + 1}",
        "text": "${index + 1}. ${quran.getVerse(surahNumber, index + 1)}"
      },
    ).toList();

    selectedEndAyah.value =
        ayatToList.isNotEmpty ? ayatToList.first["number"]! : "";
  }

  String getStudentNameById(String studentId) {
    var student = students.firstWhere(
      (s) => s['student_id'].toString() == studentId,
      orElse: () => null,
    );
    return student != null ? student['student_name'] : 'غير معروف';
  }

  Future<pw.Font?> loadArabicFont() async {
    try {
      final fontData =
          await rootBundle.load("assets/fonts/Amiri/Amiri-Regular.ttf");
      return pw.Font.ttf(fontData);
    } catch (e) {
      debugPrint('Font loading error: $e');
      return null;
    }
  }

  String getExamTypeNameById(String examTypeId) {
    var examType = examTypes.firstWhere(
      (e) => e['exam_type_id'].toString() == examTypeId,
      orElse: () => null,
    );
    return examType != null ? examType['type_name'] : 'غير معروف';
  }
  ////////////pdf////////////////

  Future<void> generateSessionExamPdfReport({
    required List<Map<String, dynamic>> sessionExams,
  }) async {
    try {
      // 1) Ensure we have data -------------------------------------------------
      if (sessionExams.isEmpty) {
        Get.snackbar(
          'تحذير',
          'لا توجد بيانات اختبارات للحلقة',
          // backgroundColor: PdfColors.orange,
        );
        return;
      }

      // 2) Load Arabic font ----------------------------------------------------
      final arabicFont = await _loadArabicFont();
      if (arabicFont == null) {
        Get.snackbar(
          'خطأ',
          'تعذر تحميل الخط العربي',
          // backgroundColor: PdfColors.red,
        );
        return;
      }

      // 3) Load logo -----------------------------------------------------------
      final logo = await _loadSchoolLogo();

      // 4) Build PDF -----------------------------------------------------------
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          // pageTheme: pw.PageTheme.withFont(base: arabicFont),
          textDirection: pw.TextDirection.rtl,
          build: (context) => [
            _buildSessionReportCoverPage(
              font: arabicFont,
              logo: logo,
              sessionName: sessionExams[0]["session_name"] ?? 'غير معروف',
            ),
            pw.SizedBox(height: 24),
            ...sessionExams.map((exam) => _buildExamCard(exam, arabicFont)),
          ],
        ),
      );
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        Get.snackbar("خطأ", "تعذر الوصول إلى التخزين",
            backgroundColor: Colors.red);
        return;
      }
      // 5) Save & open ---------------------------------------------------------
      final fileName = 'تقرير_حفظ.pdf';
      final file = File('${directory.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      await OpenFile.open(file.path);
      Get.back();
      Get.snackbar(
        'نجاح',
        'تم إنشاء التقرير بنجاح',
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل إنشاء التقرير: $e',
      );
    }
  }

/*───────────────────────────  Helpers  ───────────────────────────*/

  Future<pw.Font?> _loadArabicFont() async {
    try {
      final data =
          await rootBundle.load('assets/fonts/Amiri/Amiri-Regular.ttf');
      return pw.Font.ttf(data);
    } catch (e) {
      debugPrint('Font load error: $e');
      return null;
    }
  }

  Future<pw.MemoryImage> _loadSchoolLogo() async {
    Uint8List bytes;
    final prefs = HomepageController().myServices.sharedPreferences;
    final imageName = prefs.getString('schoolImage');

    if (imageName != null && imageName.isNotEmpty) {
      try {
        final res = await http
            .get(Uri.parse('${AppLink.apiImageRoute}images_school/$imageName'));
        if (res.statusCode == 200) {
          bytes = res.bodyBytes;
        } else {
          throw Exception('Status ${res.statusCode}');
        }
      } catch (_) {
        bytes = (await rootBundle.load('assets/images/logo.png'))
            .buffer
            .asUint8List();
      }
    } else {
      bytes = (await rootBundle.load('assets/images/logo.png'))
          .buffer
          .asUint8List();
    }
    return pw.MemoryImage(bytes);
  }

  pw.Widget _buildSessionReportCoverPage({
    required pw.Font font,
    required pw.MemoryImage logo,
    required String sessionName,
  }) {
    final schoolName = HomepageController()
            .myServices
            .sharedPreferences
            .getString('schoolNameAr') ??
        'اسم المدرسة غير محدد';

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue800, width: 2.5),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Session & school info -----------------------------------------
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('الحلقة: $sessionName',
                        style: pw.TextStyle(font: font)),
                    pw.Text('المدرسة: $schoolName',
                        style: pw.TextStyle(font: font)),
                  ],
                ),
              ),
              // Logo -----------------------------------------------------------
              pw.Expanded(
                flex: 2,
                child: pw.Center(
                  child: pw.ClipOval(
                    child: pw.Image(logo,
                        width: 80, height: 80, fit: pw.BoxFit.cover),
                  ),
                ),
              ),
              // Date -----------------------------------------------------------
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('التاريخ: ${_formatDate(DateTime.now())}',
                        style: pw.TextStyle(font: font)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'تقرير الاختبارات للحلقة',
            style: pw.TextStyle(
              font: font,
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.red800,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildExamCard(Map<String, dynamic> exam, pw.Font font) {
    final fromAyah =
        '${DataQuran.getSurahName(exam['start_surah_id'])}:${exam['start_ayah']}';
    final toAyah =
        '${DataQuran.getSurahName(exam['end_surah_id'])}:${exam['end_ayah']}';

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue800, width: 0.5),
        borderRadius: pw.BorderRadius.circular(6),
        color: PdfColors.white,
      ),
      child: pw.Column(
        children: [
          // Header Section
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey200,
              borderRadius:
                  const pw.BorderRadius.vertical(top: pw.Radius.circular(6)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  '${exam['student_name'] ?? 'غير محدد'}',
                  style: pw.TextStyle(
                    font: font,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 12,
                    color: PdfColors.black,
                  ),
                ),
                pw.Text(
                  '${exam['type_name'] ?? '-'} - ${exam['exam_date'] ?? '-'}',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 10,
                    color: PdfColors.black,
                  ),
                ),
                pw.Text(
                  'من $fromAyah إلى $toAyah',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 10,
                    color: PdfColors.black,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Questions Table
          pw.Table(
            columnWidths: {
              3: const pw.FlexColumnWidth(0.8), // رقم
              2: const pw.FlexColumnWidth(2.0), // الآية
              1: const pw.FlexColumnWidth(3.0), // المعايير والأخطاء
              0: const pw.FlexColumnWidth(1.0), // المجموع
            },
            border: pw.TableBorder(
              horizontalInside:
                  pw.BorderSide(color: PdfColors.grey200, width: 0.5),
              bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
            ),
            children: [
              // Table Header
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey50),
                children: [
                  _tableCell('المجموع', font,
                      isHeader: true, color: PdfColors.red),
                  _tableCell('التقييم', font,
                      isHeader: true, color: PdfColors.red),
                  _tableCell('السؤال', font,
                      isHeader: true, color: PdfColors.red),
                  _tableCell('رقم', font, isHeader: true, color: PdfColors.red),
                ],
              ),
              // Questions Data
              ..._buildCompactQuestionRows(
                  exam['questions'] as List<dynamic>?, font),
            ],
          ),
        ],
      ),
    );
  }

  List<pw.TableRow> _buildCompactQuestionRows(
      List<dynamic>? questions, pw.Font font) {
    if (questions == null || questions.isEmpty) {
      return [
        pw.TableRow(
          children: [
            _tableCell('لا توجد أسئلة', font, colspan: 4),
          ],
        )
      ];
    }

    return questions.map((question) {
      final evaluations = question['evaluations'] as List<dynamic>? ?? [];

      double totalScore = 0;
      final evaluationWidgets = <pw.Widget>[];

      for (var evaluation in evaluations) {
        double fullMark = (evaluation['full_mark'] ?? 10).toDouble();
        double deductionValue = (evaluation['deduction_value'] ?? 1).toDouble();
        int errors = evaluation['error_count'] ?? 0;

        // حساب الدرجة بعد الخصم
        double deductedScore = max(0, fullMark - (errors * deductionValue));
        totalScore += deductedScore;

        evaluationWidgets.add(
          pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text(
                '${evaluation['description'] ?? evaluation['criterion_description']}(${fullMark.toStringAsFixed(1)})',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 8,
                  height: 1.5,
                  color: PdfColors.blue800,
                ),
              ),
              pw.Text(
                deductedScore.toStringAsFixed(1),
                style: pw.TextStyle(
                  font: font,
                  fontSize: 8,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      }

      final evaluationCell = pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: evaluationWidgets,
        ),
      );

      return pw.TableRow(
        decoration: pw.BoxDecoration(
          color: PdfColors.white,
        ),
        children: [
          _tableCell(totalScore.toStringAsFixed(1), font,
              isHeader: false, color: PdfColors.red),
          evaluationCell,
          _tableCell(
              '${DataQuran.getSurahName(question['surah_id'])}:${question['ayah_number']}',
              font),
          _tableCell(question['question_number']?.toString() ?? '-', font),
        ],
      );
    }).toList();
  }

  List<pw.TableRow> _buildQuestionRows(List<dynamic>? questions, pw.Font font) {
    if (questions == null || questions.isEmpty) {
      return [
        pw.TableRow(
          children: [
            _tableCell('لا توجد بيانات', font, colspan: 8),
          ],
        )
      ];
    }

    return questions.map((question) {
      final evaluations = question['evaluations'] as List<dynamic>? ?? [];

      // نأخذ أول 3 معايير كحد أقصى (حسب هيكل البيانات)
      final criteria1 = evaluations.isNotEmpty ? evaluations[0] : null;
      final criteria2 = evaluations.length > 1 ? evaluations[1] : null;
      final criteria3 = evaluations.length > 2 ? evaluations[2] : null;

      return pw.TableRow(
        children: [
          _tableCell(question['question_number']?.toString() ?? '-', font),
          _tableCell(
              '${DataQuran.getSurahName(question['surah_id'])}:${question['ayah_number']}',
              font),
          _tableCell(criteria1?['criterion_description'] ?? '-', font),
          _tableCell(criteria1?['error_count']?.toString() ?? '0', font),
          _tableCell(criteria2?['criterion_description'] ?? '-', font),
          _tableCell(criteria2?['error_count']?.toString() ?? '0', font),
          _tableCell(criteria3?['criterion_description'] ?? '-', font),
          _tableCell(criteria3?['error_count']?.toString() ?? '0', font),
        ],
      );
    }).toList();
  }
}

List<pw.TableRow> _buildCompactQuestionRows(
    List<dynamic>? questions, pw.Font font) {
  if (questions == null || questions.isEmpty) {
    return [
      pw.TableRow(
        children: [
          _tableCell('لا توجد أسئلة', font, colspan: 3),
        ],
      )
    ];
  }

  return questions.expand((q) {
    final qTitle =
        'س${q['question_number']}: ${DataQuran.getSurahName(q['surah_id'])}:${q['ayah_number']}';
    final evaluations = q['evaluations'] as List<dynamic>? ?? [];

    if (evaluations.isEmpty) {
      return [
        pw.TableRow(
          children: [
            _tableCell(qTitle, font),
            _tableCell('لا توجد معايير', font, colspan: 2),
          ],
        )
      ];
    }

    return evaluations.map((ev) {
      final desc =
          (ev['criterion_description'] ?? '-').toString().replaceAll(' ', '');
      final val = (ev['error_count'] ?? ev['value'] ?? '-').toString();

      return pw.TableRow(
        children: [
          _tableCell(qTitle, font),
          _tableCell(desc, font),
          _tableCell(val, font),
        ],
      );
    });
  }).toList();
}

pw.Widget _tableCell(String text, pw.Font font,
    {bool isHeader = false, int colspan = 1, color = PdfColors.black}) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(4),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        color: color,
        font: font,
        fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        fontSize: isHeader ? 10 : 9,
      ),
      textAlign: pw.TextAlign.center,
    ),
  );
}

pw.Widget _boldText(String label, pw.Font font) => pw.Text(
      label,
      style: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold),
    );

String _formatDate(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
