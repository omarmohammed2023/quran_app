import 'dart:async';
import 'dart:io';
// import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/daily_report/data/model/evaluation.dart';
import 'package:system_quran/plans/controller/plans_controller.dart';
import 'package:system_quran/plans/data/model/plans_model.dart';
import 'package:system_quran/plans/data/plans_data.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quran/quran.dart' as quran;
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/session/data/model/session_model.dart';
import 'package:system_quran/sqldata/function/fun_storage.dart';
import 'package:workmanager/workmanager.dart';
import '../../add_stu_to_session/data/model/data_view_model.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../core/function/check_subscription_status.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/get_name_name_day.dart';
import '../../core/function/set_today_date.dart';
import '../../core/service/image_storage_service.dart';
import '../../homePage/controller/homepage_controller.dart';
import '../../linkapi.dart';
import '../../main.dart';
import '../../sqldata/data/sqlift.dart';
import '../../student/data/model/student_model.dart';
import '../data/daily_report_data.dart';
import '../data/model/daily_report.dart';
import '../data/model/report_table_model.dart';
import '../data/model/surahs.dart';
import '../data/model/type_daily_report.dart';
import '../sum_count_page.dart';

class StudentDailyReportController extends GetxController {
  final ReportData reportData;
  final SqlDB sqlDB = SqlDB();
  StudentDailyReportController(this.reportData);
////////////////config//////////////////////
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  StatusRequest statusRequest = StatusRequest.none;
  MyServices myServices = Get.find();
  var selectedForSurahName = ''.obs;
  var selectedToSurahName = ''.obs;
  var useSearchableDropdown = true.obs;
  var sortFromBaqara = true.obs;

  final InternetChecker internetChecker = Get.find<InternetChecker>();
  ///////////text editing//////////////
  var dateController = TextEditingController();
  var dateControllerEdit = TextEditingController();
  var dateFromController = TextEditingController();
  var dateToController = TextEditingController();
  var notesController = TextEditingController();
  var startSurahIdController = TextEditingController();
  var startAyahController = TextEditingController();
  var endSurahIdController = TextEditingController();
  var endAyahController = TextEditingController();
  bool isSyncing = false;
  bool lastConnectionStatus = false;
  RxBool isReportSending = false.obs;
  RxBool hasConInter = false.obs;
//////////////////String////////////////////
  var selectedStudent = "".obs;
  var selectedForSurah = "".obs;
  var selectedToSurah = "".obs;
  var selectedToAia = "".obs;
  var selectedForAia = "".obs;
  RxString reportTypeSelected = "".obs;
  var selectedSession = "".obs;
  var ayatForList = <Map<String, String>>[].obs;
  // var ayatForListTest = <String>[].obs;
  var ayatToList = <Map<String, String>>[].obs;
  RxString selectSelectedStudentsReport = ''.obs;
  RxString selectedStudentsEndReport = ''.obs;
  RxString selectSessionEdit = ''.obs;
  RxString selectedEvaluation = '0'.obs;
  RxString selectSessionReport = ''.obs;
  RxString selectSessionEndReport = ''.obs;
////////////////data List//////////////////////

  var dailyReports = <DailyReportModel>[].obs;
  var planStudent = <PlanMod>[].obs;
  var dailyEndReports = <Map<String, dynamic>>[].obs;
  var tempReports = <ReportModel>[].obs;
  var selectedStudentsReport = [].obs;
  var isLoading = false.obs;
//////////////////////////////////////
  var sessions = <SessionModel>[].obs;
  var students = <StudentModel>[].obs;
  var allStudentsSession = <ViewStudentSessionModel>[].obs;
  var dailyReportList = <DailyReportModel>[].obs;
  RxBool isRepNOTAsync = false.obs;
  RxBool isNotAttenByDateDay = false.obs;
  RxBool isHasConnected = false.obs;
  List<TypeDailyReportModel> reportType = [
    TypeDailyReportModel(id: "1", type: "حفظ"),
    TypeDailyReportModel(id: "2", type: "مراجعه"),
    // TypeDailyReportModel(id: "3", type: "تلقين"),
    // TypeDailyReportModel(id: "4", type: "سرد"),
  ];
  List<EvaluationReportModel> evalReport = [
    EvaluationReportModel(id: "0", value: "بدون تقييم"),
    EvaluationReportModel(id: "1", value: "ضعيف"),
    EvaluationReportModel(id: "2", value: "مقبول"),
    EvaluationReportModel(id: "3", value: "جيد"),
    EvaluationReportModel(id: "4", value: "جيد جدًا"),
    EvaluationReportModel(id: "5", value: "ممتاز"),
  ];
  final Map<String, Color> evaluationColors = {
    "0": Colors.grey, // بدون تقييم
    "1": Colors.red, // ضعيف
    "2": Colors.orange, // مقبول
    "3": Colors.blue, // جيد
    "4": Colors.teal, // جيد جدًا
    "5": Colors.green, // ممتاز
  };

  var showStudentPlan = false.obs;
  var studentPlan = ''.obs;
  RxBool isLoadingPlan = false.obs;
  RxBool hasPlan = false.obs;
  PlanController planController = PlanController(PlanData(Crud()));
// في الـ Controller
  // في الـ Controller
  RxBool isMultiSelectMode = false.obs;
  RxList<String> selectedStudentsIds = <String>[].obs;
  // 🔹 تحميل القيم المخزنة
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    useSearchableDropdown.value = prefs.getBool("useSearchableDropdown") ?? true;
    sortFromBaqara.value = prefs.getBool("sortFromBaqara") ?? true;
    useChipEvaluation.value = prefs.getBool("useChipEvaluation") ?? true;
  }

  var isSurahGridVisible = false.obs;
  RxBool useChipEvaluation = true.obs; // الافتراضي خانات

  void toggleEvaluationType() async {
    useChipEvaluation.value = !useChipEvaluation.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("useChipEvaluation", useChipEvaluation.value);
  }

  Future<void> toggleDropdownType() async {
    useSearchableDropdown.value = !useSearchableDropdown.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("useSearchableDropdown", useSearchableDropdown.value);
  }

  // 🔹 تبديل الترتيب وحفظه
  Future<void> toggleSort() async {
    sortFromBaqara.value = !sortFromBaqara.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("sortFromBaqara", sortFromBaqara.value);
  }

  void toggleSelectionMode() {
    isMultiSelectMode.toggle();
    if (!isMultiSelectMode.value) {
      selectedStudentsIds.clear();
    }
  }

  // الطريقة الآمنة للتعامل مع النوعين
  void toggleStudentSelection(dynamic student) {
    String studentId;

    if (student is StudentModel) {
      studentId = student.studentId;
    } else if (student is ViewStudentSessionModel) {
      studentId = student.studentId; // أو أي خاصية تحتوي على ID
    } else {
      throw ArgumentError('نوع غير معروف للطالب');
    }

    if (selectedStudentsIds.contains(studentId)) {
      selectedStudentsIds.remove(studentId);
    } else {
      selectedStudentsIds.add(studentId);
    }
  }

  String formatPlanText(PlanMod plan) {
    // التأكد من وجود قيم صحيحة للسور والآيات
    int fromSuraNum = int.tryParse(plan.fromSura ?? '') ?? 0;
    int toSuraNum = int.tryParse(plan.toSura ?? '') ?? 0;

    // التحقق من صحة رقم السورة لتفادي الخطأ إذا كان 0
    String fromSurahName = fromSuraNum > 0 ? quran.getSurahNameArabic(fromSuraNum) : 'غير معروفة';
    String toSurahName = toSuraNum > 0 ? quran.getSurahNameArabic(toSuraNum) : 'غير معروفة';

    String planTypeText = (plan.planType == '0') ? 'حفظ' : 'مراجعة';

    return '''         _____________________
            📘 خطة الطالب:
- 📌 النوع: $planTypeText
- 📖 من: سورة $fromSurahName، آية ${plan.fromAyah ?? '؟'} 
- 📖 إلى: سورة$toSurahName، آية ${plan.toAyah ?? '؟'}
- 🗓️ المدة: من ${plan.startDate ?? '؟'} إلى ${plan.endDate ?? '؟'}
''';
  }

  Future<void> fetchStudentPlan() async {
    isLoadingPlan.value = true;
    showStudentPlan.value = false;
    hasPlan.value = false;
    studentPlan.value = '';

    if (internetChecker.isConnected.value) {
      var response = await reportData.getPlansByData(
        selectSelectedStudentsReport.value,
        dateController.text,
      );

      if (response is Map && (response['status'] == 'found' || response['status'] == 'success')) {
        List<dynamic> plansData = [];

        if (response.containsKey('plan')) {
          plansData.add(response['plan']);
        }

        if (response.containsKey('plans')) {
          plansData.addAll(response['plans']);
        }

        List<PlanMod> plans = plansData.map((e) => PlanMod.fromJson(e)).toList();

        if (plans.isNotEmpty) {
          planStudent.assignAll(plans);
          hasPlan.value = true;
        } else {
          hasPlan.value = false;
        }
      } else {
        hasPlan.value = false;
      }
    } else {
      final studentId = selectSelectedStudentsReport.value;
      final date = dateController.text;
      Database? mydb = await sqlDB.db;

      // ✅ تعديل طريقة التعامل مع النتيجة
      final List<Map<String, dynamic>> result = await mydb!.query(
        'plans',
        where: 'student_id = ? AND ? BETWEEN start_date AND end_date',
        whereArgs: [studentId, date],
      );

      if (result.isNotEmpty) {
        // ✅ التأكد من أن النتيجة يتم تحويلها بشكل صحيح
        final plans = result.map((data) => PlanMod.fromJson(data)).toList();
        planStudent.assignAll(plans);
        hasPlan.value = true;
      } else {
        hasPlan.value = false;
      }
    }

    isLoadingPlan.value = false;
  }

  @override
  void onInit() async {
    print("SurahCountByPage :${quran.getSurahCountByPage(604)}");
    print("SurahCountByPage :${quran.getSurahPages(11)}");
    print("SurahCount :${quran.getPageData(604)}");
    isHasConnected.value = internetChecker.isHasConnected();
    checkSubscriptionStatus();
    loadSettings();
    super.onInit();
    dateController.text = setTodayDate();
    dateToController.text = setTodayDate();
    getStudents();
    await reportData.getPlans();
    checkRepAsync();

    internetChecker.registerCallback(_handleInternetChange);
  }

  void checkRepAsync() async {
    isRepNOTAsync.value = await reportData.checkRepAsync();
  }

  void checkAttendanceByDateDay(String date, int sessionId) async {
    isNotAttenByDateDay.value = await reportData.checkAttendanceByDateDay(date, sessionId);
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة التقارير .");
      await sendStoredReports();
      hasConInter.value = true;
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة التقارير.");
      hasConInter.value = false;
    }
  }

  Future<void> addReport() async {
    if (tempReports.isEmpty) {
      Get.snackbar(
        "تنبيه",
        "يرجى التأكد من تعبئة الحقول المطلوبة.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }
    if (isLoading.value) return; // التحقق من أن عملية الإرسال لا تعمل بالفعل
    isLoading.value = true;

    try {
      // إضافة التقارير إلى قاعدة البيانات المحلية أولاً
      await _storeReportLocally(tempReports, false); // isSynced = false (غير متزامن)
      if (!internetChecker.isConnected.value) {
        print("تم تسجيل مهمه في الخلفية للتقارير");
        Workmanager().registerPeriodicTask(
          "send_reports_task", // معرف المهمة
          "send_reports",
          frequency: const Duration(minutes: 15),
          constraints: Constraints(networkType: NetworkType.connected),
          backoffPolicy: BackoffPolicy.exponential,
          backoffPolicyDelay: const Duration(minutes: 5), //
        );
      } else {
        await sendStoredReports();
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء معالجة البيانات: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print(e);
    } finally {
      clearControllers();
      isLoading.value = false;
      update();
    }
  }

  Future<void> _storeReportLocally(List<ReportModel> reports, bool isSynced) async {
    Database? mydb = await sqlDB.db;

    int success = 0;
    int noSuccess = 0;

    List<ReportModel> itemsToRemove = []; // قائمة مؤقتة لتخزين العناصر المراد حذفها

    for (var report in reports) {
      String reportDate = dateController.text;

      var existingReports = await mydb!.query(
        "daily_report",
        where: "student_id = ? AND date = ? AND type = ?",
        whereArgs: [report.studentId, reportDate, report.type],
      );

      if (existingReports.isNotEmpty) {
        Get.snackbar(
          "تنبيه",
          "تم إضافة تقرير الطلاب لهذا اليوم مسبقًا.",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
      }
      // إعداد بيانات التقرير
      var reportData = {
        "student_id": report.studentId,
        "date": reportDate,
        "type": report.type,
        "session_id": report.sessionId,
        "school_id": myServices.sharedPreferences.getString("schoolId"),
        "notes": report.notes ?? "",
        "start_surah_id": report.startSurahId,
        "start_ayah": report.startAyah,
        "end_surah_id": report.endSurahId,
        "end_ayah": report.endAyah,
        "evaluation": evalReport.firstWhere((e) => e.value == report.evaluation).id,
        "is_synced": isSynced ? 0 : 1, // 0 = متزامن, 1 = غير متزامن
      };

      try {
        await mydb.insert("daily_report", reportData);
        itemsToRemove.add(report); // إضافة التقرير إلى القائمة المؤقتة
        success++;
      } catch (e) {
        noSuccess++;
      }
    }

    // حذف العناصر من القائمة المؤقتة بعد التكرار
    tempReports.removeWhere((report) => itemsToRemove.contains(report));

    // عرض نتيجة العملية
    String message;
    if (success > 0 && noSuccess > 0) {
      message = "تم إضافة $success تقريرًا بنجاح. فشل إضافة $noSuccess تقريرًا.";
    } else if (success > 0) {
      message = "تم إضافة جميع التقارير بنجاح.";
    } else {
      message = " فشلت عملية الإضافة لجميع التقارير.";
    }

    if (!Get.isSnackbarOpen) {
      Get.snackbar(
        'نجاح',
        message,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> sendStoredReports({int retryCount = 0}) async {
    // 1. قفل مزدوج لمنع التنفيذ المتزامن
    if (isReportSending.value) {
      print("⛔ عملية إرسال تقارير أخرى جارية - يتم تجاهل الطلب");
      return;
    }
    isReportSending.value = true;

    int lastSyncTime = myServices.sharedPreferences.getInt("lastSyncTime2") ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - lastSyncTime < 10000) {
      print("⛔ محاولة متقاربة، تجاهل");
      isReportSending.value = false;
      return;
    }
    myServices.sharedPreferences.setInt("lastSyncTime2", DateTime.now().millisecondsSinceEpoch);

    // 2. إنشاء معرف فريد للدفعة
    final batchId = DateTime.now().millisecondsSinceEpoch;
    print("🆔 بدء دفعة تقارير جديدة (ID: $batchId)");

    Database? mydb = await sqlDB.db;
    try {
      if (!internetChecker.isConnected.value) {
        print("🌐 [Batch $batchId] لا يوجد اتصال بالإنترنت");
        scheduleRetry(retryCount);
        return;
      }

      if (mydb == null) {
        throw Exception("⚠️ [Batch $batchId] فشل في الاتصال بقاعدة البيانات");
      }

      List<Map<String, dynamic>> storedReports = await mydb.query(
        "daily_report",
        where: "is_synced = 1",
      );

      if (storedReports.isEmpty) {
        print("✅ [Batch $batchId] لا توجد تقارير غير متزامنة");
        return;
      }

      // 3. إعداد البيانات مع منع التكرار
      List<Map<String, dynamic>> reportsToSend = storedReports.map((report) {
        return {
          'id': report['id'].toString(),
          'student_id': report['student_id'].toString(),
          'type': report['type'].toString(),
          'school_id': report['school_id'].toString(),
          'session_id': report['session_id'].toString(),
          'date': report['date'].toString(),
          'start_surah_id': report['start_surah_id'].toString(),
          'start_ayah': report['start_ayah'].toString(),
          'end_surah_id': report['end_surah_id'].toString(),
          'end_ayah': report['end_ayah'].toString(),
          'evaluation': report['evaluation'].toString(),
          'notes': report['notes']?.toString() ?? '',
          'batch_id': batchId.toString(), // إضافة معرف الدفعة
        };
      }).toList();

      print("📤 [Batch $batchId] جاهز للإرسال: ${reportsToSend.length} تقرير");

      var response = await reportData
          .postBatchData(reportsToSend, AppLink.addReport, "reports")
          .timeout(const Duration(seconds: 30));

      if (response is! Map<String, dynamic>) {
        throw Exception("⚠️ [Batch $batchId] نوع الاستجابة غير متوقع");
      }

      if (response['status'] == 'success' && response['results'] is List) {
        int successCount = 0;
        int failureCount = 0;
        final processedIds = <int>[];

        await mydb.transaction((txn) async {
          for (var result in response['results']) {
            try {
              if (result is! Map<String, dynamic> || result['id'] == null) {
                failureCount++;
                continue;
              }

              final reportId = int.tryParse(result['id'].toString());
              if (reportId == null || processedIds.contains(reportId)) {
                failureCount++;
                continue;
              }

              processedIds.add(reportId);

              if (result['status'] == 'success' ||
                  (result['status'] == 'failure' && result['message']?.contains('موجود مسبقاً') == true)) {
                final updated = await txn.update(
                  "daily_report",
                  {'is_synced': 0},
                  where: "id = ? AND is_synced = 1", // قفل تحديث مزدوج
                  whereArgs: [reportId],
                );

                if (updated > 0) {
                  successCount++;
                } else {
                  failureCount++;
                  print("⚠️ [Batch $batchId] لم يتم تحديث التقرير $reportId");
                }
              } else {
                failureCount++;
              }
            } catch (e) {
              failureCount++;
              print("🔴 [Batch $batchId] خطأ في معالجة التقرير: $e");
            }
          }
        });
        showNotification(
          "مزامنة التقارير",
          "تمت مزامنة $successCount تقرير${failureCount != 0 ? "\nفشل $failureCount تقرير" : ""}",
        );

        // 5. إعادة المحاولة للفاشلين
        if (failureCount > 0 && retryCount < 3) {
          print("🔄 [Batch $batchId] إعادة محاولة للفاشلين (المحاولة: ${retryCount + 1})");
          await Future.delayed(const Duration(seconds: 2));
          await sendStoredReports(retryCount: retryCount + 1);
        }
      } else {
        throw Exception("⚠️ [Batch $batchId] فشل في المزامنة: ${response['message']}");
      }
    } on TimeoutException {
      print("⏰ [Batch $batchId] انتهى وقت الانتظار للاتصال بالخادم");
      showNotification("انتهت المهلة", "تم تجاوز وقت انتظار مزامنة التقارير");
      scheduleRetry(retryCount);
    } catch (e) {
      print("🔴 [Batch $batchId] خطأ غير متوقع: $e");
      scheduleRetry(retryCount);
    } finally {
      isLoading.value = false;
      isReportSending.value = false;
      update();
      print("🏁 [Batch $batchId] انتهت عملية مزامنة التقارير");
    }
  }

// جدولة إعادة المحاولة في حالة الفشل
  void scheduleRetry(int retryCount) {
    if (retryCount < 5) {
      int delay = (5 * (retryCount + 1)); // تأخير متزايد (5 ثواني * رقم المحاولة)
      Future.delayed(Duration(seconds: delay), () {
        sendStoredReports(retryCount: retryCount + 1);
      });
    } else {
      print("⚠️ تم تجاوز الحد الأقصى من المحاولات.");
    }
  }

  Future<void> syncDataFromServer() async {
    try {
      await sendStoredReports();
      var response = await reportData.getReports();

      if (response is Map && response['status'] == 'success') {
        // التحقق من dataSession
        var sessionData = response['dataSession'];
        if (sessionData != null && sessionData is List) {
          sessions.assignAll(
            sessionData.map((dataSess) => SessionModel.fromJson(dataSess)).toList(),
          );
          await FunStorage().saveDataWithCheck(
            "session_create",
            sessionData.cast<Map<String, dynamic>>(),
            ["session_id"],
          );
        }

        // التحقق من dataStudent
        var studentData = response['dataStudent'];
        if (studentData != null && studentData is List) {
          students.assignAll(
            studentData.map((dataStu) => StudentModel.fromJson(dataStu)).toList(),
          );
          await FunStorage().saveDataWithCheck(
            "student",
            studentData.cast<Map<String, dynamic>>(),
            ["student_id"],
          );
        }

        // التحقق من dataStudentAll
        var studentSessionData = response['dataStudentAll'];
        if (studentSessionData != null && studentSessionData is List) {
          allStudentsSession.assignAll(
            studentSessionData.map((data) => ViewStudentSessionModel.fromJson(data)).toList(),
          );
          await FunStorage().saveDataWithCheck(
            "view_student_sessions",
            studentSessionData.cast<Map<String, dynamic>>(),
            ["session_id", "student_id"],
          );
        }

        // التحقق من dailyReport
        var dailyReport = response['dailyReport'];
        if (dailyReport != null && dailyReport is List) {
          dailyReportList.assignAll(
            dailyReport.map((data) => DailyReportModel.fromJson(data)).toList(),
          );
          await FunStorage().saveDataWithCheck(
            "daily_report",
            dailyReport.cast<Map<String, dynamic>>(),
            ["student_id", "date", "type"],
          );
        }

        // إشعار النجاح
        if (!Get.isSnackbarOpen) {
          print(
            "تم تحديث البيانات من الخادم.",
          );
        }
      } else {
        // إشعار الخطأ في حالة عدم وجود بيانات صحيحة
        if (!Get.isSnackbarOpen) {
          print(
            "لم يتم تحديث البيانات من الخادم.",
          );
        }
      }
    } catch (e) {
      // التعامل مع أي خطأ أثناء العملية
      print("Error syncing data: $e");
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء مزامنة البيانات: $e",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> addReportToTempList(String studentID, {bool isBulk = false}) async {
    if (!formState.currentState!.validate()) {
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "تنبيه",
          "يرجى التأكد من تعبئة الحقول المطلوبة.",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
      return;
    }

    String memorizationAmount = QuranPageCalculator.calculateMemorization(
      fromSurah: selectedForSurah.value,
      fromAyah: selectedForAia.value,
      toSurah: selectedToSurah.value,
      toAyah: selectedToAia.value,
    );
    print("مقدار التسميع: $memorizationAmount");
    var studentName = selectedStudentsReport.firstWhere((stu) => stu.studentId == studentID).studentName;
    // جلب اسم السورة (من)
    var startSurahName =
        DataQuran.surahs.firstWhere((surah) => surah["id"].toString() == selectedForSurah.value)["name"];
    // جلب اسم السورة (إلى)
    var endSurahName = DataQuran.surahs.firstWhere((surah) => surah["id"].toString() == selectedToSurah.value)["name"];
    // جلب نوع التقرير
    var reportTypeName = reportType.firstWhere((type) => type.id == reportTypeSelected.value).type;
    // التحقق إذا كان يوجد تقرير بنفس النوع لنفس الطالب في القائمة المؤقتة
    bool reportExistsInTemp =
        tempReports.any((report) => report.studentId == studentID && report.type == reportTypeSelected.value);
    bool continueProcess = true;

// التحقق إذا كان التقرير موجود مسبقًا في القائمة المؤقتة
    if (reportExistsInTemp) {
      Get.showSnackbar(
        GetSnackBar(
          title: "تنبيه",
          message: "يوجد تقرير بنفس النوع لهذا الطالب مسبقاً في القائمة المؤقتة",
          backgroundColor: Colors.orange[800]!,
          duration: const Duration(seconds: 4),
          mainButton: TextButton(
            onPressed: () {
              Get.back(); // إغلاق الـ snackbar
              // يمكنك إضافة أي إجراء إضافي هنا إذا أردت
            },
            child: const Text(
              "حسناً",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          borderRadius: 8,
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      );

      continueProcess = true;
    }

    if (continueProcess) {
      final reportExistsInDb = await reportData.checkIfReportExistsInDb(
        studentId: studentID,
        type: reportTypeSelected.value,
        date: dateController.text,
      );

      if (reportExistsInDb) {
        final result = await Get.defaultDialog<bool>(
          title: "تنبيه",
          middleText: "يوجد تقرير محفوظ مسبقًا لهذا الطالب في قاعدة البيانات. هل تريد الاستمرار؟",
          textConfirm: "استمرار",
          textCancel: "إلغاء",
          confirmTextColor: Colors.white,
          cancelTextColor: Colors.red,
          onConfirm: () => Get.back(result: true),
          onCancel: () => Get.back(result: false),
        );

        if (result == false) {
          continueProcess = false;
        }
      }
    }

    if (!continueProcess) {
      return; // المستخدم ألغى العملية
    }

    // إنشاء التقرير
    var report = ReportModel(
      sessionId: selectSessionReport.value,
      studentId: studentID,
      studentName: studentName,
      type: reportTypeSelected.value,
      typeName: reportTypeName,
      startSurahId: selectedForSurah.value,
      startSurahName: startSurahName,
      endSurahId: selectedToSurah.value,
      endSurahName: endSurahName,
      startAyah: selectedForAia.value,
      endAyah: selectedToAia.value,
      evaluation: evalReport.firstWhere((d) => d.id == selectedEvaluation.value).value,
      notes: notesController.text,
      memorizationAmount: memorizationAmount, // حفظ مقدار التسميع
    );

    // إضافة التقرير إلى القائمة المؤقتة
    tempReports.add(report);
    if (isBulk) {
      clearFields();
    } else {
      selectedStudentsIds.clear();
    }

    if (!Get.isSnackbarOpen) {
      Get.snackbar("تمت الإضافة", "تم إضافة التقرير إلى القائمة بنجاح.");
    }
  }

  void updateForAyatList(int surahNumber) {
    int totalAyat = quran.getVerseCount(surahNumber);

    ayatForList.value = List<Map<String, String>>.generate(
      totalAyat,
      (index) => {"number": "${index + 1}", "text": "${index + 1}. ${quran.getVerse(surahNumber, index + 1)}"},
    ).toList();

    selectedForAia.value = ayatForList.isNotEmpty ? ayatForList.first["number"]! : "";
  }

  void updateToAyatList(int surahNumber) {
    int totalAyat = quran.getVerseCount(surahNumber);

    ayatToList.value = List<Map<String, String>>.generate(
      totalAyat,
      (index) => {"number": "${index + 1}", "text": "${index + 1}. ${quran.getVerse(surahNumber, index + 1)}"},
    ).toList();

    selectedToAia.value = ayatToList.isNotEmpty ? ayatToList.first["number"]! : "";
    // selectedToAia.value = ayatToList.isNotEmpty ? ayatToList.first : "";
  }

  void getStudentsBySessionId(String sessionId) {
    try {
      var studentsList = allStudentsSession.where((studentSession) => studentSession.sessionId == sessionId).toList();

      selectedStudentsReport.assignAll(studentsList);
    } catch (e) {}
  }

  void getStudentsBySessionIdByEndReport(String sessionId) {
    try {
      var studentsList = allStudentsSession.where((studentSession) => studentSession.sessionId == sessionId).toList();

      selectedStudentsReport.assignAll(studentsList);
    } catch (e) {}
  }

  Future<void> getStudents() async {
    var localStudents = await reportData.getStudentsFromLocal();
    students.assignAll(
      localStudents.map((data) => StudentModel.fromJson(data)).toList(),
    );
    var localSessions = await reportData.getSessionsFromLocal();
    sessions.assignAll(
      localSessions.map((data) => SessionModel.fromJson(data)).toList(),
    );
    var localAllStudentsSession = await reportData.getAllSessionStudentFromLocal();
    allStudentsSession.assignAll(
      localAllStudentsSession.map((data) => ViewStudentSessionModel.fromJson(data)).toList(),
    );
    var localDailyReport = await reportData.getReportsFromLocal();
    dailyReportList.assignAll(
      localDailyReport.map((data) => DailyReportModel.fromJson(data)).toList(),
    );

    // إذا كان الجهاز متصلًا، اجلب البيانات من الخادم
    if (internetChecker.isConnected.value) {
      await syncDataFromServer();
    }

    update();
  }

  Future<void> getReportsFromLocal() async {
    var localReports = await reportData.getReportsFromLocal();
    dailyReports.assignAll(
      localReports.map((data) => DailyReportModel.fromJson(data)).toList(),
    );

    update();
  }

  Future<void> getReportsBetweenDates() async {
    // جلب البيانات من المصدر
    var reports = await reportData.getReportsBetweenDates(
        selectedStudentsEndReport.value, dateFromController.text, dateToController.text);
    dailyEndReports.value = reports.map(
      (record) {
        return {
          'id': record['id'],
          'student_id': record['student_id'], // معرّف الطالب
          'date': record['date'],
          'type': record['type'],
          'start_surah_id': record['start_surah_id'], // بداية السورة
          'start_ayah': record['start_ayah'], // بداية الآية
          'end_surah_id': record['end_surah_id'], // نهاية السورة
          'end_ayah': record['end_ayah'], // نهاية الآية
          'evaluation': record['evaluation'].toString(),
          'notes': record['notes'], // الملاحظات
        };
      },
    ).toList();

    update();
  }

  double calculateStudentEvaluationPercent() {
    if (dailyEndReports.isEmpty) return 0;

    int total = 0;
    int count = 0;

    for (var report in dailyEndReports) {
      int eval = int.tryParse(report['evaluation'].toString()) ?? 0;
      if (eval > 0) {
        total += eval;
        count++;
      }
    }

    if (count == 0) return 0;

    double percent = (total / (count * 5)) * 100;
    return percent;
  }

  String getStudentEvaluationSummary() {
    double percent = calculateStudentEvaluationPercent();

    if (percent >= 90) return "ممتاز";
    if (percent >= 75) return "جيد جدًا";
    if (percent >= 60) return "جيد";
    if (percent >= 40) return "مقبول";
    if (percent > 0) return "ضعيف";
    return "لا يوجد تقييم";
  }

  void clearControllers() {
    notesController.clear();
    startSurahIdController.clear();
    startAyahController.clear();
    endSurahIdController.clear();
    endAyahController.clear();
    update();
  }

  Future<void> selectDate(BuildContext context, TextEditingController controller) async {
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

  void clearFields() {
    selectSelectedStudentsReport.value = '';
    reportTypeSelected.value = '';
    selectedForSurah.value = '';
    selectedStudent.value = "";
    selectedForAia.value = "";
    selectedToSurah.value = "";
    selectedForSurahName.value = "";
    selectedToSurahName.value = "";
    selectedToAia.value = '';
    selectedEvaluation.value = "";
    notesController.clear();
    update();
  }

  void editReportFromTempList(int reportId) async {
    try {
      var reportToEdit = tempReports.elementAt(reportId);
      selectSelectedStudentsReport.value = reportToEdit.studentId;
      reportTypeSelected.value = reportToEdit.type == "حفظ" ? "1" : "2";
      selectedForSurah.value = reportToEdit.startSurahId;
      selectedToSurah.value = reportToEdit.endSurahId;
      selectedForAia.value = reportToEdit.startAyah.toString();
      selectedToAia.value = reportToEdit.endAyah.toString();
      notesController.text = reportToEdit.notes ?? "";
      selectedEvaluation.value = reportToEdit.evaluation;
      selectedForSurahName.value = reportToEdit.startSurahName;
      selectedToSurahName.value = reportToEdit.endSurahName;
      selectedEvaluation.value = evalReport.firstWhere((d) => d.value == reportToEdit.evaluation).id;
      selectSessionReport.value = reportToEdit.sessionId;

      Get.snackbar(
        "تم تحميل البيانات",
        "تم تحميل البيانات بنجاح للتعديل.",
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء تحميل البيانات: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteStudent(String stuId, String date, String type) async {
    bool isConn = await checkInternet();
    if (!isConn) {
      Get.snackbar(
        'خطأ',
        "يجب توفر الاتصال بالإنترنت لحذف الطالب.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    bool confirmDelete = await Get.defaultDialog<bool>(
          title: "تحذير",
          middleText: "هل تريد الاستمرار في حذف الطالب؟",
          textConfirm: "موافق",
          textCancel: "إلغاء",
          confirmTextColor: Colors.white,
          cancelTextColor: Colors.red,
          onConfirm: () => Get.back(result: true), // إرجاع true عند التأكيد
          onCancel: () => Get.back(result: false), // إرجاع false عند الإلغاء
        ) ??
        false; // القيمة الافتراضية false في حالة الإغلاق بدون اختيار

    if (!confirmDelete) return;

    Get.dialog(
      const Center(
        child: CircularProgressIndicator(),
      ),
      barrierDismissible: false,
    );

    try {
      var response = await reportData.deleteReport(stuId, date, type);
      Get.back();

      if (response is Map && response['status'] == 'success') {
        await reportData.deleteReportFromLocal(stuId, date, type);
        Get.defaultDialog(
          title: "نجاح",
          middleText: "تم حذف التقرير بنجاح!",
          textConfirm: "موافق",
          confirmTextColor: Colors.white,
          backgroundColor: Colors.green,
          onConfirm: () {
            Get.back();
          },
        );
        await getReportsBetweenDates();
      } else {
        Get.snackbar(
          "خطأ",
          "لم يتم حذف الطالب. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.back(); // إغلاق مؤشر التحميل في حالة الخطأ
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء محاولة الحذف. يرجى المحاولة مرة أخرى.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteReport(String date) async {
    try {
      // عرض دائرة التحميل
      Get.dialog(
        WillPopScope(
          onWillPop: () async => false,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );

      bool hasSyncedRecords = await checkSyncedRecords(date);

      if (hasSyncedRecords) {
        if (internetChecker.isConnected.value == false) {
          Get.back();
          Get.snackbar(
            "ملاحظة",
            "يجب الاتصال بالإنترنت لحذف التقارير المتزامنة",
            backgroundColor: AppColor.primaryColor,
            colorText: Colors.white,
          );
          return;
        } else {
          bool deletionResult = await deleteSyncedRecords(date);

          Get.back();

          if (deletionResult) {
            Get.snackbar(
              "نجاح",
              "تم حذف التقارير المتزامنة بنجاح",
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            await getStudents();
          } else {
            Get.snackbar(
              "تحذير",
              "لم يتم العثور على تقارير متزامنة للحذف",
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
          }
        }
      } else {
        bool deletionResult = await deleteLocalRecords(date);
        Get.back();

        if (deletionResult) {
          Get.snackbar(
            "نجاح",
            "تم حذف التقارير المحلية بنجاح",
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await getStudents();
        } else {
          Get.snackbar(
            "تحذير",
            "لم يتم العثور على تقارير محلية للحذف",
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.back();
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء عملية الحذف: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print("خطأ في عملية الحذف: $e");
    }
  }

  Future<bool> checkSyncedRecords(String date) async {
    Database? mydb = await sqlDB.db;
    final result = await mydb!.query(
      "daily_report",
      where: "date = ? AND session_id = ? AND is_synced = 0",
      whereArgs: [date, selectSessionReport.value],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> deleteSyncedRecords(String date) async {
    try {
      final response = await reportData.deleteAllReport(
        selectSessionReport.value,
        date,
      );

      if (response['status'] != 'success') {
        throw Exception("فشل حذف من السيرفر");
      }

      return await deleteLocalRecords(date);
    } catch (e) {
      print("خطأ في حذف السجلات المتزامنة: $e");
      return false;
    }
  }

  Future<bool> deleteLocalRecords(String date) async {
    try {
      Database? mydb = await sqlDB.db;
      final deleted = await mydb!.delete(
        "daily_report",
        where: "date = ? AND session_id = ?",
        whereArgs: [date, selectSessionReport.value],
      );
      return deleted > 0;
    } catch (e) {
      print("خطأ في حذف السجلات المحلية: $e");
      return false;
    }
  }

  // في ملف الـ Controller
  Future<void> shareMemorizationReport() async {
    if (dailyEndReports.isEmpty) {
      Get.snackbar("تحذير", "لا توجد بيانات لعرضها", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    String reportText = generateMemorizationReportText();

    try {
      final whatsappUrl = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(reportText)}");
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء المشاركة: ${e.toString()}",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  String generateMemorizationReportText() {
    String reportText = "📖 *تقرير حفظ ومراجعة الطالب*\n\n";

    var student = selectedStudentsReport.firstWhere(
      (stu) => stu.studentId == selectedStudentsEndReport.value,
      orElse: () => null,
    );

    if (student != null) {
      reportText += "👤 *الاسم:* ${student.studentName}\n";
      reportText +=
          "📅 *الفترة:* ${formatDateForWhatsApp(dateFromController.text)} ➔ ${formatDateForWhatsApp(dateToController.text)}\n";
      reportText += "────────────────────────\n";
    }

    final recordsByDate = <String, List<Map<String, dynamic>>>{};
    for (var record in dailyEndReports) {
      final date = record['date'];
      if (!recordsByDate.containsKey(date)) {
        recordsByDate[date] = [];
      }
      recordsByDate[date]!.add(record);
    }

    final sortedDates = recordsByDate.keys.toList()..sort((a, b) => a.compareTo(b));

    int memorizationDays = 0;
    int reviewDays = 0;

    for (var date in sortedDates) {
      final records = recordsByDate[date]!;
      final dateTime = DateTime.parse(date);
      final dayName = DateFormat('EEEE', 'ar').format(dateTime);

      // استخدام دالة التنسيق الجديدة
      final formattedDate = formatDateForWhatsApp(date);

      reportText += "🗓️ *$dayName - $formattedDate*\n";

      for (var record in records) {
        final typeText = record['type'] == '1' ? '📗 حفظ' : '📘 مراجعة';
        if (record['type'] == '1') memorizationDays++;
        if (record['type'] == '2') reviewDays++;

        reportText += "$typeText:\n";
        reportText +=
            "  - البداية: ${getSurahName(record['start_surah_id'])} - آية ${toEasternArabic(record['start_ayah'])}\n";
        reportText +=
            "  - النهاية: ${getSurahName(record['end_surah_id'])} - آية ${toEasternArabic(record['end_ayah'])}\n";

        if (record['notes'] != null && record['notes'].isNotEmpty) {
          reportText += "  📝 ملاحظة: _${record['notes']}_\n";
        }
      }
      reportText += "\n";
    }

    reportText += "📊 *الإحصائيات*\n";
    reportText += "✅ أيام الحفظ: ${toEasternArabic(memorizationDays)}\n";
    reportText += "🔄 أيام المراجعة: ${toEasternArabic(reviewDays)}\n";
    reportText += "📈 المجموع: ${toEasternArabic(memorizationDays + reviewDays)} يوم\n\n";

    reportText += "\n📤 تم إنشاء هذا التقرير تلقائيًا عبر تطبيق حلقتي.\n";
    return reportText;
  }

// دالة جديدة لمنع تحويل التاريخ إلى رابط
  String formatDateForWhatsApp(String date) {
    final parts = date.split('-');
    if (parts.length != 3) return date;

    // إضافة مسافة غير مرئية (Zero-Width Joiner) بين أجزاء التاريخ
    const zwj = '‍'; // Zero-Width Joiner character
    return '${parts[0]}$zwj-${parts[1]}$zwj-${parts[2]}';

    // أو استخدام الأرقام العربية الشرقية
    // return '${_toEasternArabic(parts[0])}-${_toEasternArabic(parts[1])}-${_toEasternArabic(parts[2])}';
  }

// تحويل الأرقام إلى العربية الشرقية (اختياري)
  String toEasternArabic(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().replaceAllMapped(
          RegExp(r'\d'),
          (match) => arabicDigits[int.parse(match.group(0)!)],
        );
  }

  pw.Widget buildMemorizationReportHeader(pw.Font arabicFont, student) {
    return pw.Column(
      children: [
        pw.Text(
          'تقرير حفظ ومراجعة',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            font: arabicFont,
          ),
        ),
        pw.Divider(),
      ],
    );
  }

  String getSurahName(dynamic surahId) {
    try {
      if (surahId == null) return "غير معروفة";

      // تحويل إلى int إذا كان String
      final id = surahId is String ? int.tryParse(surahId) : surahId as int?;
      if (id == null) return "غير معروفة";

      // التأكد من أن قائمة السور نفسها ليست فارغة أو تحتوي على null
      if (DataQuran.surahs.isEmpty) return "غير معروفة";

      final surah = DataQuran.surahs.firstWhere(
        (s) => s['id'] == id,
        orElse: () => {'name': 'غير معروفة'},
      );

      final name = surah['name'];
      return (name != null && name.toString().isNotEmpty) ? name.toString() : "غير معروفة";
    } catch (e) {
      debugPrint('Error in _getSurahName: $e');
      return "غير معروفة";
    }
  }

  Future<void> generateMemorizationPdfReport() async {
    try {
      if (dailyEndReports.isEmpty) {
        Get.snackbar("تحذير", "لا توجد بيانات لعرضها", backgroundColor: Colors.orange);
        return;
      }

      final pdf = pw.Document();

      // التحقق من وجود الطالب مع قيمة افتراضية
      final student = selectedStudentsReport.firstWhereOrNull(
            (stu) => stu.studentId == selectedStudentsEndReport.value,
          ) ??
          StudentModel(
              studentName: "طالب غير معروف",
              studentId: '',
              dateOfBirth: '',
              gender: '',
              classId: '',
              isGenitive: '',
              isActive: '',
              schoolName: '',
              typeOfRelation: '',
              parentId: '',
              schoolId: '');

      // تحميل الخط مع معالجة الخطأ
      final arabicFont = await loadArabicFont();
      if (arabicFont == null) {
        Get.snackbar("خطأ", "تعذر تحميل الخط العربي", backgroundColor: Colors.red);
        return;
      }
      // تحميل صورة المدرسة
      Uint8List? imageBytes;

      try {
        MyServices myServices = Get.find<MyServices>();
        final schoolImage = myServices.sharedPreferences.getString("schoolImage");

        if (schoolImage != null && schoolImage.isNotEmpty) {
          final String fileName = "school_$schoolImage";

          // التحقق إذا الصورة موجودة في التخزين المحلي
          bool exists = await ImageStorageService.imageExists(fileName);

          if (exists) {
            // جلب الصورة من التخزين المحلي فقط
            imageBytes = await ImageStorageService.getImage(fileName);
          } else {
            print("الصورة غير موجودة في التخزين المحلي: $fileName");
            // يمكنك إضافة تحميل من الإنترنت هنا إذا أردت
          }
        }
      } catch (e) {
        print("خطأ في جلب الصورة المخزنة: $e");
      }
      // تحميل صورة افتراضية إذا لم يتم تحميل الصورة من الشبكة
      imageBytes ??= (await rootBundle.load("assets/images/logo.png")).buffer.asUint8List();

      final imageProvider = pw.MemoryImage(imageBytes);
      pdf.addPage(
        pw.MultiPage(
          theme: pw.ThemeData.withFont(base: arabicFont),
          textDirection: pw.TextDirection.rtl,
          build: (context) => [
            // _buildMemorizationReportHeader(arabicFont, student),
            buildStudentReportCoverPage(arabicFont, imageProvider, student),
            pw.SizedBox(height: 20),
            buildMemorizationDetailsTable(arabicFont),
          ],
        ),
      );

      // حفظ الملف مع التحقق من الصلاحيات
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        Get.snackbar("خطأ", "تعذر الوصول إلى التخزين", backgroundColor: Colors.red);
        return;
      }

      // استخدام اسم آمن للطالب
      final fileName = 'تقرير_حفظ.pdf';
      final file = File('${directory.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      await OpenFile.open(file.path);
      Get.back();
      Get.snackbar(
        "نجاح",
        "تم إنشاء التقرير بنجاح",
        backgroundColor: Colors.green,
      );
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "فشل إنشاء التقرير: ${e.toString()}",
        backgroundColor: Colors.red,
      );
      debugPrint('PDF Generation Error Details: $e');
      // debugPrint('Stack Trace: ${e.stackTrace}');
    }
  }

// دالة مساعدة لتحميل الخط
  Future<pw.Font?> loadArabicFont() async {
    try {
      final fontData = await rootBundle.load("assets/fonts/Amiri/Amiri-Regular.ttf");
      return pw.Font.ttf(fontData);
    } catch (e) {
      debugPrint('Font loading error: $e');
      return null;
    }
  }

  // 2. تعديل دالة إنشاء الجدول لضمان أنواع البيانات
  pw.Widget buildMemorizationDetailsTable(pw.Font arabicFont) {
    if (dailyEndReports.isEmpty) {
      return pw.Text('لا توجد بيانات متاحة', style: pw.TextStyle(font: arabicFont));
    }

    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.blue800,
        width: 1,
      ),
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(
            color: PdfColors.orange300,
          ),
          children: [
            buildTableCell('ملاحظات', arabicFont, isHeader: true),
            buildTableCell('الآية النهاية', arabicFont, isHeader: true),
            buildTableCell('السورة النهاية', arabicFont, isHeader: true),
            buildTableCell('الآية البداية', arabicFont, isHeader: true),
            buildTableCell('السورة البداية', arabicFont, isHeader: true),
            buildTableCell('النوع', arabicFont, isHeader: true),
            buildTableCell('اليوم', arabicFont, isHeader: true),
            buildTableCell('التاريخ', arabicFont, isHeader: true),
          ],
        ),

        // Data rows
        ...dailyEndReports.map((record) {
          final dateStr = record['date']?.toString() ?? "-";
          final formattedDay = formatDateWithNameDay(dateStr);

          return pw.TableRow(
            children: [
              buildTableCell(record['notes']?.toString() ?? "-", arabicFont),
              buildTableCell(record['end_ayah']?.toString() ?? "-", arabicFont),
              buildTableCell(getSurahName(record['end_surah_id']), arabicFont),
              buildTableCell(record['start_ayah']?.toString() ?? "-", arabicFont),
              buildTableCell(getSurahName(record['start_surah_id']), arabicFont),
              buildTableCell(
                  reportType.firstWhere((data) => data.id.toString() == record['type'].toString()).type, arabicFont),
              buildTableCell(formattedDay, arabicFont),
              buildTableCell(dateStr, arabicFont),
            ],
          );
        }),
      ],
    );
  }

  pw.Widget buildTableCell(String text, pw.Font font, {bool isHeader = false, PdfColor? textColor}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: font,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: textColor ?? PdfColors.black,
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget buildStudentReportCoverPage(pw.Font arabicFont, pw.MemoryImage imageProvider, student) {
    final schoolName =
        HomepageController().myServices.sharedPreferences.getString("schoolNameAr") ?? "اسم المدرسة غير محدد";

    return pw.Center(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 5),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(
            color: PdfColors.blue800,
            width: 2.5,
          ),
          borderRadius: pw.BorderRadius.circular(16),
        ),
        child: pw.Column(
          children: [
            // ✅ صف المعلومات والصورة بنفس المستوى
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // ✅ معلومات الطالب
                pw.Expanded(
                  flex: 3,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('اسم الطالب: ${student?.studentName ?? "غير محدد"}',
                          style: pw.TextStyle(font: arabicFont)),
                      pw.Text('الحلقة: ${student?.sessionName ?? "غير محدد"}', style: pw.TextStyle(font: arabicFont)),
                    ],
                  ),
                ),

                // ✅ الصورة في المنتصف
                pw.Expanded(
                  flex: 2,
                  child: pw.Center(
                    child: pw.Container(
                      width: 90,
                      height: 90,
                      child: pw.ClipOval(
                        child: pw.Image(imageProvider, fit: pw.BoxFit.cover),
                      ),
                    ),
                  ),
                ),

                // ✅ معلومات التاريخ
                pw.Expanded(
                  flex: 3,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('من تاريخ: ${dateFromController.text}', style: pw.TextStyle(font: arabicFont)),
                      pw.Text('إلى تاريخ: ${dateToController.text}', style: pw.TextStyle(font: arabicFont)),
                    ],
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 12),

            // ✅ العنوان الرئيسي
            pw.Text(
              'تقرير الحفظ والمراجعة للطالب',
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red800,
                font: arabicFont,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget buildSmallText(String value, String label, pw.Font font, PdfColor color) {
    return pw.Row(
      // mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text(value, style: pw.TextStyle(font: font, fontSize: 17, color: color, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(width: 7),
        pw.Text(label, style: pw.TextStyle(font: font, fontSize: 15, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

// 3. إضافة معالجة أخطاء إضافية في الدالة الرئيسية
}
