import 'dart:async';

import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/linkapi.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:workmanager/workmanager.dart';
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import '../../../core/function/checkinternet.dart';
import '../../core/class/statusrequest.dart';
import '../../daily_report/data/daily_report_data.dart';
import '../../daily_report/data/model/surahs.dart';
import '../../daily_report/data/model/type_daily_report.dart';
import '../../daily_report/sum_count_page.dart';
import '../../main.dart';
import '../../session/data/model/session_model.dart';
import '../../student/data/model/student_model.dart';
import '../data/model/plans_model.dart';
import '../data/plans_data.dart';

class PlanController extends GetxController {
  final SqlDB sqlDB = SqlDB();
  final PlanData planData;
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  StatusRequest statusRequest = StatusRequest.none;
  MyServices myServices = Get.find();
  final InternetChecker internetChecker = Get.find<InternetChecker>();
  RxBool isSyncing = false.obs;
  RxBool isLoading2 = false.obs;
  RxBool hasConnection = false.obs;
  RxList<PlanMod> tempPlans = <PlanMod>[].obs;
  var selectSessionReport = ''.obs;
  List<PlanMod> plansListByStudent = [];
  RxList<PlanMod> plansList = <PlanMod>[].obs;
  List<TypeDailyReportModel> reportType = [
    TypeDailyReportModel(id: "1", type: "حفظ"),
    TypeDailyReportModel(id: "2", type: "مراجعه"),
  ];
  RxString selectedStudent = "".obs;
  RxString selectedForSurah = "".obs;
  RxString selectedForAia = "".obs;
  RxString selectedToSurah = "".obs;
  RxString selectedToAia = "".obs;
  final RxList<SessionModel> sessions = <SessionModel>[].obs;
  final RxList<StudentModel> students = <StudentModel>[].obs;
  RxString reportTypeSelected = "".obs;
  var notesController = TextEditingController();
  var startDateController = TextEditingController();
  var endDateController = TextEditingController();

  var ayatForList = <Map<String, String>>[].obs;
  var ayatToList = <Map<String, String>>[].obs;
  PlanController(this.planData);
  var tempReports = <PlanMod>[].obs;
  var selectedStudentsReport = [].obs;
  var isLoading = false.obs;
  RxBool isHasConnected = false.obs;

  @override
  void onInit() async {
    super.onInit();
    internetChecker.registerCallback(_handleInternetChange);
    if (internetChecker.isConnected.value) {
      await sendStoredPlans();

      isHasConnected.value = await hasNetworkConnection();
    }
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    isHasConnected.value = await hasNetworkConnection();
    hasConnection.value = isConnected;
    if (isConnected) {
      print("📶 اتصال بالإنترنت");
      await sendStoredPlans();
    } else {
      print("❌ لا يوجد اتصال بالإنترنت");
    }
  }

  Future<void> addReportToTempList() async {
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
    // التحقق من صحة التاريخ
    try {
      DateTime startDate = DateTime.parse(startDateController.text.trim());
      DateTime endDate = DateTime.parse(endDateController.text.trim());

      if (endDate.isBefore(startDate)) {
        Get.snackbar(
          "خطأ في التواريخ",
          "تاريخ النهاية يجب أن يكون بعد تاريخ البداية.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (startDate.isAtSameMomentAs(endDate)) {
        Get.snackbar(
          "خطأ في التواريخ",
          "تاريخ البداية وتاريخ النهاية لا يمكن أن يكونا متساويين.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    } catch (e) {
      Get.snackbar(
        "تنبيه",
        "يرجى التأكد من إدخال تاريخ صالح.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    String memorizationAmount = QuranPageCalculator.calculateMemorization(
        fromSurah: selectedForSurah.value,
        fromAyah: selectedForAia.value,
        toSurah: selectedToSurah.value,
        toAyah: selectedToAia.value);
    print("مقدار التسميع: $memorizationAmount");

    var studentName = selectedStudentsReport.firstWhere((stu) => stu['id'] == selectedStudent.value)["name"];

    // جلب اسم السورة (من)
    var startSurahName =
        DataQuran.surahs.firstWhere((surah) => surah["id"].toString() == selectedForSurah.value)["name"];

    // جلب اسم السورة (إلى)
    var endSurahName = DataQuran.surahs.firstWhere((surah) => surah["id"].toString() == selectedToSurah.value)["name"];

    // جلب نوع التقرير
    var reportTypeName = reportType.firstWhere((type) => type.id == reportTypeSelected.value).type;

    // التحقق إذا كان يوجد تقرير بنفس النوع لنفس الطالب في القائمة المؤقتة
    bool reportExistsInTemp = tempReports
        .any((report) => report.studentId == selectedStudent.value && report.planType == reportTypeSelected.value);

    if (reportExistsInTemp) {
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "تنبيه",
          "يوجد تقرير بنفس النوع لهذا الطالب.",
          backgroundColor: Colors.red[400],
          colorText: Colors.white,
        );
      }
      return;
    }
    var report = PlanMod(
      studentId: selectedStudent.value,
      studentName: studentName,
      planType: reportTypeName,
      fromSura: selectedForSurah.value,
      fromAyah: selectedForAia.value,
      startSurahName: startSurahName,
      toSura: selectedToSurah.value,
      toAyah: selectedToAia.value,
      endSurahName: endSurahName,
      startDate: startDateController.text,
      endDate: endDateController.text,
      notes: notesController.text,
      memorizationAmount: memorizationAmount, // حفظ مقدار التسميع
    );

    tempReports.add(report);
    clearFields();
    if (!Get.isSnackbarOpen) {
      Get.snackbar("تمت الإضافة", "تم إضافة التقرير إلى القائمة بنجاح.");
    }
  }

  void editReportFromTempList(int reportId) async {
    try {
      var reportToEdit = tempReports.elementAt(reportId);
      selectedStudent.value = reportToEdit.studentId!;
      var matchedType = reportType.firstWhere(
        (type) => type.type == reportToEdit.planType,
        orElse: () => TypeDailyReportModel(id: '', type: ''),
      );
      reportTypeSelected.value = matchedType.id;
      selectedForSurah.value = reportToEdit.fromSura!;
      selectedToSurah.value = reportToEdit.toSura!;
      selectedForAia.value = reportToEdit.fromAyah.toString();
      selectedToAia.value = reportToEdit.toAyah.toString();
      notesController.text = reportToEdit.notes ?? "";
      startDateController.text = reportToEdit.startDate!;
      endDateController.text = reportToEdit.endDate!;
      // selectSessionReport.value = reportToEdit.sessionId;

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

  Future<void> addPlan() async {
    if (tempReports.isEmpty) return;

    if (isLoading.value) {
      print("⛔ عملية إضافة خطط أخرى جارية - يتم تجاهل الطلب");
      return;
    }
    isLoading.value = true;

    try {
      await _storePlanLocally(tempReports, false); // isSynced = false

      if (!internetChecker.isConnected.value) {
        print("📦 تم تسجيل مهمة خلفية للخطط");
        Workmanager().registerPeriodicTask(
          "send_plans_task",
          "send_plans",
          frequency: const Duration(minutes: 15),
          constraints: Constraints(networkType: NetworkType.connected),
          backoffPolicy: BackoffPolicy.exponential,
          backoffPolicyDelay: const Duration(minutes: 5),
        );
      } else {
        await sendStoredPlans();
      }
    } catch (e) {
      print("❌ خطأ أثناء إضافة الخطط: $e");
      showNotification("خطأ", "فشل في إضافة الخطط: ${e.toString()}");
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> _storePlanLocally(List<PlanMod> plans, bool isSynced) async {
    Database? db = await sqlDB.db;
    if (db == null) {
      throw Exception("⚠️ فشل في الاتصال بقاعدة البيانات");
    }

    int success = 0;
    int failure = 0;
    List<PlanMod> itemsToRemove = [];

    for (var plan in plans) {
      String? normalizedPlanType;
      if (plan.planType == "حفظ") {
        normalizedPlanType = "0";
      } else if (plan.planType == "مراجعة") {
        normalizedPlanType = "1";
      } else {
        normalizedPlanType = plan.planType;
      }
      // التحقق من وجود خطة متداخلة لنفس الطالب ونفس النوع
      var existing = await db.query(
        "plans",
        where: '''
        student_id = ? AND plan_type = ? AND 
        (
          (start_date BETWEEN ? AND ?) OR 
          (end_date BETWEEN ? AND ?) OR 
          (? BETWEEN start_date AND end_date) OR 
          (? BETWEEN start_date AND end_date)
        )
      ''',
        whereArgs: [
          plan.studentId,
          normalizedPlanType,
          plan.startDate,
          plan.endDate,
          plan.startDate,
          plan.endDate,
          plan.startDate,
          plan.endDate
        ],
      );

      if (existing.isNotEmpty) {
        // itemsToRemove.add(plan);
        // failure++;

        String conflictDetails = "";
        for (var conflictPlan in existing) {
          conflictDetails += "\n- من ${conflictPlan['start_date']} إلى ${conflictPlan['end_date']}";
        }

        if (!Get.isSnackbarOpen) {
          Get.snackbar(
            'تنبيه: تداخل في الخطط',
            'يوجد خطة سابقة لنفس الطالب ونفس النوع في الفترة:$conflictDetails',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
        continue;
      }

      // باقي الكود كما هو...
      var data = {
        "student_id": plan.studentId,
        "school_id": plan.schoolId ?? myServices.sharedPreferences.getString("schoolId"),
        "plan_type": plan.planType,
        "from_sura": int.tryParse(plan.fromSura ?? "0"),
        "from_ayah": int.tryParse(plan.fromAyah ?? "0"),
        "to_sura": int.tryParse(plan.toSura ?? "0"),
        "to_ayah": int.tryParse(plan.toAyah ?? "0"),
        "start_date": plan.startDate,
        "end_date": plan.endDate,
        "notes": plan.notes,
        "state_plan": 0,
        "is_synced": isSynced == true ? 0 : 1,
        "created_at": plan.createdAt ?? DateTime.now().toIso8601String(),
      };

      try {
        await db.insert("plans", data);
        itemsToRemove.add(plan);
        success++;
      } catch (e) {
        failure++;
        print("❌ خطأ في إضافة الخطة: $e");
      }
    }

    tempReports.removeWhere((p) => itemsToRemove.contains(p));

    String message;
    if (success > 0 && failure > 0) {
      message = "تم إضافة $success خطة بنجاح. فشل إضافة $failure خطة بسبب التداخل.";
    } else if (success > 0) {
      message = "تم إضافة جميع الخطط بنجاح.";
    } else {
      message = "فشلت عملية الإضافة لجميع الخطط بسبب التداخل.";
    }

    if (!Get.isSnackbarOpen) {
      Get.snackbar(
        'نتيجة العملية',
        message,
        backgroundColor: success > 0 ? Colors.green : Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
    print("✅ $message");
  }

  Future<void> sendStoredPlans({int retryCount = 0}) async {
    // 1. قفل مزدوج لمنع التنفيذ المتزامن
    if (isSyncing.value) {
      print("⛔ عملية إرسال خطط أخرى جارية - يتم تجاهل الطلب");
      return;
    }
    isSyncing.value = true;

    // 2. إنشاء معرف فريد للدفعة
    final batchId = DateTime.now().millisecondsSinceEpoch;
    print("🆔 بدء دفعة خطط جديدة (ID: $batchId)");

    Database? db = await sqlDB.db;
    try {
      if (!internetChecker.isConnected.value) {
        print("🌐 [Batch $batchId] لا يوجد اتصال بالإنترنت");
        _schedulePlanRetry(retryCount);
        return;
      }

      if (db == null) {
        throw Exception("⚠️ [Batch $batchId] فشل في الاتصال بقاعدة البيانات");
      }

      List<Map<String, dynamic>> storedPlans = await db.query(
        "plans",
        where: "is_synced = 1",
      );

      if (storedPlans.isEmpty) {
        print("✅ [Batch $batchId] لا توجد خطط غير متزامنة");
        return;
      }

      List<Map<String, dynamic>> plansToSend = storedPlans.map((plan) {
        return {
          "id": plan["id"].toString(),
          "student_id": plan["student_id"].toString(),
          "school_id": plan["school_id"].toString(),
          "plan_type": plan["plan_type"].toString() == "حفظ" ? "0" : "1",
          "from_sura": plan["from_sura"].toString(),
          "from_ayah": plan["from_ayah"].toString(),
          "to_sura": plan["to_sura"].toString(),
          "to_ayah": plan["to_ayah"].toString(),
          "start_date": plan["start_date"].toString(),
          "end_date": plan["end_date"]?.toString(),
          "notes": plan["notes"]?.toString() ?? "",
          "state_plan": plan["state_plan"].toString(),
          "created_at": plan["created_at"].toString(),
          "batch_id": batchId.toString(),
        };
      }).toList();

      print("📤 [Batch $batchId] جاهز للإرسال: ${plansToSend.length} خطة");

      var response = await ReportData(Crud())
          .postBatchData(plansToSend, AppLink.addPlan, "plans")
          .timeout(const Duration(seconds: 30));

      if (response is! Map<String, dynamic>) {
        throw Exception("⚠️ [Batch $batchId] نوع الاستجابة غير متوقع");
      }

      if (response['status'] == "success" && response['results'] is List) {
        int successCount = 0;
        int failureCount = 0;
        final processedIds = <int>[];
        final failureReasons = <String>[];

        await db.transaction((txn) async {
          for (var result in response['results']) {
            try {
              if (result is! Map<String, dynamic> || result['id'] == null) {
                failureCount++;
                failureReasons.add("استجابة غير صالحة للخطة");
                continue;
              }

              final planId = int.tryParse(result['id'].toString());
              if (planId == null || processedIds.contains(planId)) {
                failureCount++;
                failureReasons.add("معرف خطة غير صالح أو مكرر");
                continue;
              }

              processedIds.add(planId);
              if (result['status'] == 'success' ||
                  (result['status'] == 'failure' &&
                      (result['message']?.contains('يوجد خطة سابقة') == true ||
                          result['message']?.contains('فشل الإدخال') == true))) {
                int updated = 0;

                if (result['status'] == 'success') {
                  // حالة النجاح: تحديث حالة المزامنة
                  updated = await txn.update(
                    "plans",
                    {'is_synced': 0},
                    where: "id = ? AND is_synced = 1",
                    whereArgs: [planId],
                  );
                } else if (result['status'] == 'failure' &&
                    (result['message']?.contains('يوجد خطة سابقة') == true ||
                        result['message']?.contains('فشل الإدخال') == true)) {
                  await txn.delete(
                    "plans",
                    where: "id = ?",
                    whereArgs: [planId],
                  );
                }
                if (updated > 0) {
                  successCount++;
                } else {
                  failureCount++;
                  failureReasons.add(result['message'] ?? "سبب غير معروف");
                }
              } else {
                failureCount++;
                failureReasons.add(result['message'] ?? "سبب غير معروف");
              }
            } catch (e) {
              failureCount++;
              failureReasons.add("خطأ في معالجة الخطة: $e");
            }
          }
        });

        showNotification(
          "مزامنة الخطط",
          "تمت مزامنة $successCount خطة${failureCount != 0 ? "فشل $failureCount خطة:\n$failureReasons" : ""}",
        );

        // 5. إعادة المحاولة للفاشلين
        if (failureCount > 0 && retryCount < 3) {
          print("🔄 [Batch $batchId] إعادة محاولة للفاشلين (المحاولة: ${retryCount + 1})");
          await Future.delayed(const Duration(seconds: 2));
          await sendStoredPlans(retryCount: retryCount + 1);
        }
      } else {
        throw Exception("⚠️ [Batch $batchId] فشل في المزامنة: ${response['message']}");
      }
    } on TimeoutException {
      print("⏰ [Batch $batchId] انتهى وقت الانتظار للاتصال بالخادم");
      _schedulePlanRetry(retryCount);
    } catch (e) {
      print("🔴 [Batch $batchId] خطأ غير متوقع: $e");
      showNotification("خطأ في المزامنة", "سبب الخطأ: $e");
      _schedulePlanRetry(retryCount);
    } finally {
      isSyncing.value = false;
      update();
      print("🏁 [Batch $batchId] انتهت عملية مزامنة الخطط");
    }
  }

  void _schedulePlanRetry(int retryCount) {
    if (retryCount < 5) {
      int delay = (5 * (retryCount + 1)); // تأخير متزايد (5 ثواني * رقم المحاولة)
      Future.delayed(Duration(seconds: delay), () {
        sendStoredPlans(retryCount: retryCount + 1);
      });
    } else {
      print("⚠️ تم تجاوز الحد الأقصى من المحاولات.");
    }
  }

  Future<void> selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(Duration(days: 365 * 2)),
    );
    if (pickedDate != null) {
      controller.text = "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }

  void clearFields() {
    reportTypeSelected.value = '';
    selectedForSurah.value = '';
    selectedForAia.value = "";
    selectedToSurah.value = "";
    selectedToAia.value = '';
    notesController.clear();

    update();
  }

  Future<void> confirmAndDeletePlan(String planId) async {
    Get.defaultDialog(
      title: "تأكيد الحذف",
      middleText: "هل تريد الاستمرار في حذف الخطة؟",
      textCancel: "إلغاء",
      textConfirm: "نعم، احذف",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back(); // إغلاق النافذة المنبثقة قبل تنفيذ الحذف
        await _deletePlan(planId);
      },
    );
  }

  Future<void> _deletePlan(String planId) async {
    try {
      // حذف من السيرفر
      if (internetChecker.isConnected.value) {
        var response = await planData.deletePlan(planId);
        if (response['status'] == 'success') {
          Get.snackbar("نجاح", "تم حذف الخطة بنجاح من السيرفر.",
              backgroundColor: Colors.green, colorText: Colors.white);
          // حذف من القاعدة المحلية بعد التأكد من الحذف من السيرفر
          await sqlDB.deleteData("DELETE FROM plans WHERE id = '$planId'");
          plansListByStudent.removeWhere((plan) => plan.id.toString() == planId);

          update();
        } else {
          Get.snackbar("خطأ", "فشل حذف الخطة من السيرفر: ${response['message']}",
              backgroundColor: Colors.red, colorText: Colors.white);
        }
      } else {
        // حذف من القاعدة المحلية فقط
        await sqlDB.deleteData("DELETE FROM plans WHERE id = '$planId'");
        plansListByStudent.removeWhere((plan) => plan.id.toString() == planId);
        Get.snackbar("نجاح", "تم حذف الخطة محلياً.", backgroundColor: Colors.green, colorText: Colors.white);
        update();
      }
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء حذف الخطة: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}
