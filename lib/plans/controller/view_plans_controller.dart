import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:quran/quran.dart' as quran;
import '../../add_stu_to_session/data/model/data_view_model.dart';
import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/checkinternet.dart';
import '../../core/service/services.dart';
import '../../daily_report/data/daily_report_data.dart';
import '../../daily_report/sum_count_page.dart';
import '../../plans/data/plans_data.dart';
import '../../session/data/model/session_model.dart';
import '../../sqldata/data/sqlift.dart';
import '../../sqldata/function/fun_storage.dart';
import '../../student/data/model/student_model.dart';
import '../data/model/plans_model.dart';
import '../reports/utils/pdf_generator.dart';

class ViewPlansController extends GetxController {
  // === التبعيات ===
  final PlanData planData;
  final SqlDB sqlDB = SqlDB();
  final ReportData reportData;
  final MyServices myServices = Get.find();
  final InternetChecker internetChecker = Get.find<InternetChecker>();

  // === حالة التحميل ===
  final RxBool isLoading = false.obs;
  StatusRequest statusRequest = StatusRequest.none;

  // === قوائم البيانات ===
  final RxList<PlanMod> plansListByStudent = <PlanMod>[].obs;
  final RxList<PlanMod> plansListBySession = <PlanMod>[].obs;
  final RxList<StudentModel> students = <StudentModel>[].obs;
  final RxList<StudentModel> selectedStudentsReport = <StudentModel>[].obs;
  final RxList<SessionModel> sessions = <SessionModel>[].obs;
  final RxList<ViewStudentSessionModel> allStudentsSession = <ViewStudentSessionModel>[].obs;

  // === المتغيرات المحددة ===
  final RxString selectedStudent = "".obs;
  final RxString selectSessionReport = "".obs;
  final RxString selectedEntity = "".obs;
  final RxString selectedSessionByReport = "".obs;
  final RxString selectedStudentByReport = "".obs;
  final RxString typeReportPdf = "".obs;

  // === وحدات التحكم بالنصوص ===
  final TextEditingController startDateControllerPDf = TextEditingController();
  final TextEditingController endDateControllerPDF = TextEditingController();
  final TextEditingController startDateRepSession = TextEditingController();
  final TextEditingController endDateRepSession = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  // === بيانات إضافية ===
  List<PlanMod> allPlans = [];

  ViewPlansController(this.planData) : reportData = ReportData(Crud());

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  // ===== دوال التهيئة =====
  Future<void> _initializeData() async {
    await getPlansFromServer();
    await syncPlans();
  }

  Future<void> syncPlans() async {
    await planData.uploadLocalPlans();
    await planData.downloadServerPlans();
  }

  Future<void> getPlansFromServer() async {
    var localPlans = await planData.getPlansFromLocal();
    if (localPlans.isEmpty) {
      print('📥 قاعدة البيانات المحلية فارغة، سيتم تحميل الخطط من السيرفر لأول مرة...');
      if (await hasNetworkConnection()) {
        var response = await planData.getPlans();
        if (response is Map && response['status'] == 'success') {
          List<dynamic> plansData = response['plans'];

          // تحديث القائمة في الواجهة
          allPlans.assignAll(plansData.map((e) => PlanMod.fromJson(e)).toList());

          // حفظ الخطط محليًا
          await FunStorage().saveDataWithCheck(
            "plans",
            allPlans.map((plan) => plan.toJson()).toList(),
            ["id", "student_id"],
          );

          print('✅ تم تحميل ${plansData.length} خطة من السيرفر وحفظها محليًا.');
        } else {
          print('❌ فشل في تحميل الخطط من السيرفر.');
        }
      } else {
        print('🚫 لا يوجد إنترنت لتحميل الخطط لأول مرة.');
      }
    } else {
      print('✅ توجد بيانات محلية. سيتم استخدام البيانات المحلية.');
      allPlans.assignAll(localPlans.map((e) => PlanMod.fromJson(e)).toList());
    }

    var localAllStudentsSession = await reportData.getAllSessionStudentFromLocal();
    allStudentsSession.assignAll(
      localAllStudentsSession.map((data) => ViewStudentSessionModel.fromJson(data)).toList(),
    );

    var localStudents = await reportData.getStudentsFromLocal();
    students.assignAll(
      localStudents.map((data) => StudentModel.fromJson(data)).toList(),
    );

    var localSession = await reportData.getSessionsFromLocal();
    sessions.assignAll(
      localSession.map((data) => SessionModel.fromJson(data)).toList(),
    );
  }

  // ===== دوال جلب الخطط =====
  Future<void> getPlansForSingleStudent(String studentId) async {
    isLoading.value = true;
    await fetchPlansFromLocal(studentId: studentId);
    isLoading.value = false;
    update();
  }

  Future<void> getPlansForSessionStudents(String sessionId) async {
    isLoading.value = true;

    List<ViewStudentSessionModel> students = await getStudentsForSession(sessionId);
    List<String> studentIds = students.map((s) => s.studentId.toString()).toList();
    List<PlanMod> allPlans = [];
    if (internetChecker.isConnected.value) {
      await _fetchPlansFromServerForSession(studentIds, allPlans);
    } else {
      await _fetchPlansFromLocalForSession(studentIds, allPlans);
    }
    plansListBySession.assignAll(allPlans);
    isLoading.value = false;
    update();
  }

  Future<void> _fetchPlansFromServerForSession(List<String> studentIds, List<PlanMod> allPlans) async {
    var response = await planData.getPlans();
    if (response is Map && response['status'] == 'success') {
      List<dynamic> plansData = response['plans'];

      for (var sid in studentIds) {
        var filtered = plansData.where((data) => data['student_id'].toString() == sid).toList();
        var filteredByDate = _filterPlansByDate(filtered);
        allPlans.addAll(filteredByDate.map((e) => PlanMod.fromJson(e)).toList());

        // await _savePlansToLocal(filtered);
      }
    }
  }

  Future<void> _fetchPlansFromLocalForSession(List<String> studentIds, List<PlanMod> allPlans) async {
    for (var sid in studentIds) {
      var localPlans = await fetchPlansFromLocal(
        studentId: sid,
        returnOnly: true,
        startDate: startDateRepSession.text,
        endDate: endDateRepSession.text,
      );
      allPlans.addAll(localPlans);
    }
  }

  List<dynamic> _filterPlansByDate(List<dynamic> plans) {
    String? startDate = startDateRepSession.text.isNotEmpty ? startDateRepSession.text : null;
    String? endDate = endDateRepSession.text.isNotEmpty ? endDateRepSession.text : null;

    return plans.where((e) {
      final planStart = e['start_date']?.toString();
      final planEnd = e['end_date']?.toString();
      if (startDate != null && endDate != null && planStart != null && planEnd != null) {
        return (planStart.compareTo(startDate) >= 0 && planStart.compareTo(endDate) <= 0) ||
            (planEnd.compareTo(startDate) >= 0 && planEnd.compareTo(endDate) <= 0);
      }
      return true;
    }).toList();
  }

  // ===== دوال الجلب الأساسية =====

  List<dynamic> _filterPlans(List<dynamic> plansData, {String? studentId, String? sessionId}) {
    return plansData.where((data) {
      final matchesStudent = studentId == null || data['student_id'].toString() == studentId;
      final matchesSession = sessionId == null || data['session_id'].toString() == sessionId;
      return matchesStudent && matchesSession;
    }).toList();
  }

  // Future<void> _savePlansToLocal(List<dynamic> plans) async {
  //   List<Map<String, dynamic>> filteredMaps = plans.map((e) => Map<String, dynamic>.from(e)).toList();
  //   FunStorage funStorage = FunStorage();
  //   await funStorage.saveDataWithCheck("plans", filteredMaps, ["student_id","school_id"]);
  // }

  Future<List<PlanMod>> fetchPlansFromLocal({
    String? studentId,
    String? sessionId,
    List<String>? studentsId,
    String? startDate,
    String? endDate,
    bool? isSession,
    bool returnOnly = false,
  }) async {
    try {
      String whereClause = _buildWhereClause(
        studentId: studentId,
        sessionId: sessionId,
        studentsId: studentsId,
        startDate: startDate,
        endDate: endDate,
      );

      var localData = await sqlDB.readData(
        "SELECT * FROM plans $whereClause ORDER BY start_date DESC",
      );

      List<PlanMod> result = localData.map<PlanMod>((data) => PlanMod.fromJson(data as Map<String, dynamic>)).toList();

      if (!returnOnly) {
        _handleLocalPlansResult(result);
      }

      return result;
    } catch (e) {
      if (!returnOnly) {
        _showErrorSnackbar("حدث خطأ أثناء جلب الخطط: $e");
      }
      return [];
    }
  }

  String _buildWhereClause({
    String? studentId,
    String? sessionId,
    List<String>? studentsId,
    String? startDate,
    String? endDate,
  }) {
    List<String> whereClauses = [];

    if (studentId != null) {
      whereClauses.add("student_id = '$studentId'");
    } else if (sessionId != null) {
      whereClauses.add("session_id = '$sessionId'");
    } else if (studentsId != null) {
      whereClauses.add("student_id IN (${studentsId.map((id) => "'$id'").join(',')})");
    }

    if (startDate != null && endDate != null) {
      whereClauses.add(
          "((start_date >= '$startDate' AND start_date <= '$endDate') OR (end_date >= '$startDate' AND end_date <= '$endDate'))");
    }

    return whereClauses.isNotEmpty ? "WHERE ${whereClauses.join(' AND ')}" : "";
  }

  void _handleLocalPlansResult(List<PlanMod> result) {
    if (result.isNotEmpty) {
      Get.snackbar(
        "نجاح",
        "تم تحميل الخطط من البيانات المحلية.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      plansListByStudent.assignAll(result);
    } else {
      Get.snackbar(
        "ملاحظة",
        "لا توجد خطط متاحة.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // ===== دوال المساعدة =====
  Future<List<ViewStudentSessionModel>> getStudentsForSession(String sessionId) async {
    return allStudentsSession.where((data) => data.sessionId == sessionId).toList();
  }

  Future<List<PlanMod>> fetchPlansFromLocalBySession({List<String>? studentsId}) async {
    try {
      if (studentsId == null || studentsId.isEmpty) return [];

      allPlans = [];
      List<PlanMod> localPlans2 = [];

      for (var sid in studentsId) {
        localPlans2 = await fetchPlansFromLocal(
          studentId: sid,
          returnOnly: true,
          startDate: startDateRepSession.text,
          endDate: endDateRepSession.text,
        );
      }
      allPlans.addAll(localPlans2);

      return allPlans;
    } catch (e) {
      print("Error in fetchPlansFromLocalBySession: $e");
      return [];
    }
  }

  Future<List<PlanMod>> getPlansForSessionStudentsReport(String sessionId, String startDate, String endDate) async {
    List<ViewStudentSessionModel> students = await getStudentsForSession(sessionId);
    List<String> studentIds = students.map((s) => s.studentId.toString()).toList();

    List<PlanMod> allPlans = [];

    for (var sid in studentIds) {
      final plans = await fetchPlansFromLocal(
        studentId: sid,
        startDate: startDate,
        endDate: endDate,
        returnOnly: true,
      );
      allPlans.addAll(plans);
    }

    return allPlans;
  }

  // ===== دوال الواجهة =====
  Future<void> selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(Duration(days: 365 * 2)),
      locale: const Locale('ar', ''),
    );
    if (pickedDate != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
    }
  }

  // ===== دوالت التقارير =====
  void createReportPdf() async {
    if (startDateControllerPDf.text.isEmpty && endDateControllerPDF.text.isEmpty) {
      _showErrorSnackbar("يرجى ملء جميع الحقول");
      return;
    }

    isLoading.value = true;
    update();

    try {
      List<PlanMod> plansForReport = await _getPlansForReport();
      await _generatePdfReport(plansForReport);
    } finally {
      isLoading.value = false;
      update();
      Get.back();
    }
  }

  Future<List<PlanMod>> _getPlansForReport() async {
    if (typeReportPdf.value == 'student') {
      return await fetchPlansFromLocal(
        studentId: selectedStudentByReport.value,
        startDate: startDateControllerPDf.text,
        endDate: endDateControllerPDF.text,
        returnOnly: true,
      );
    } else {
      return await getPlansForSessionStudentsReport(
        selectedSessionByReport.value,
        startDateControllerPDf.text,
        endDateControllerPDF.text,
      );
    }
  }

  Future<void> _generatePdfReport(List<PlanMod> plansForReport) async {
    final filteredPlans = _filterPlansForReport(plansForReport);
    final data = _prepareReportData(filteredPlans);
    final headers = _getReportHeaders();

    await PDFGenerator.generateReport(
      title: typeReportPdf.value == 'student' ? 'تقرير فردي' : 'تقرير جماعي',
      data: data,
      headers: headers,
      reportType: typeReportPdf.value == 'student' ? 'فردي' : 'جماعي',
      entityName: _getEntityName(),
      startDate: startDateControllerPDf.text,
      endDate: endDateControllerPDF.text,
    );
  }

  List<PlanMod> _filterPlansForReport(List<PlanMod> plans) {
    return plans
        .where((plan) =>
            plan.startDate != null &&
            plan.endDate != null &&
            (plan.startDate!.compareTo(startDateControllerPDf.text) >= 0 &&
                    plan.startDate!.compareTo(endDateControllerPDF.text) <= 0 ||
                plan.endDate!.compareTo(startDateControllerPDf.text) >= 0 &&
                    plan.endDate!.compareTo(endDateControllerPDF.text) <= 0))
        .toList();
  }

  List<Map<String, dynamic>> _prepareReportData(List<PlanMod> plans) {
    return plans
        .map((plan) => {
              'اسم الطالب': students.firstWhere((s) => s.studentId == plan.studentId).studentName,
              'من تاريخ': plan.startDate,
              'إلى تاريخ': plan.endDate,
              'نوع': plan.planType == "0" ? "حفظ" : "مراجعة",
              'من السورة': quran.getSurahNameArabic(int.parse(plan.fromSura ?? "1")),
              'من الآية': plan.fromAyah,
              'إلى السورة': quran.getSurahNameArabic(int.parse(plan.toSura ?? "1")),
              'إلى الآية': plan.toAyah,
              "المقدار": QuranPageCalculator.calculateMemorization(
                fromSurah: plan.fromSura ?? "1",
                fromAyah: plan.fromAyah ?? "1",
                toSurah: plan.toSura ?? "1",
                toAyah: plan.toAyah ?? "1",
              ),
              'ملاحظات': plan.notes ?? '',
            })
        .toList();
  }

  List<String> _getReportHeaders() {
    return typeReportPdf.value == 'student'
        ? [
            'من تاريخ',
            'إلى تاريخ',
            'نوع',
            'من السورة',
            'من الآية',
            'إلى السورة',
            'إلى الآية',
            'المقدار',
            'ملاحظات',
          ]
        : [
            'اسم الطالب',
            'من تاريخ',
            'إلى تاريخ',
            'نوع',
            'من السورة',
            'من الآية',
            'إلى السورة',
            'إلى الآية',
            'المقدار',
            'ملاحظات',
          ];
  }

  String _getEntityName() {
    return typeReportPdf.value == 'student'
        ? students.firstWhere((s) => s.studentId == selectedStudentByReport.value).studentName
        : sessions.firstWhere((s) => s.sessionId == selectedSessionByReport.value).sessionName;
  }

  // ===== دوال المساعدة العامة =====
  void _showErrorSnackbar(String message) {
    if (!Get.isSnackbarOpen) {
      Get.snackbar(
        "خطأ",
        message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void confirmAndDeletePlan(String planId) {
    // تنفيذ منطق حذف الخطة
  }
}
