import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart' as op;
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/attendance/data/model/state_attendance.dart';
import 'package:system_quran/core/function/get_name_name_day.dart';
import 'package:system_quran/core/function/set_today_date.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/student/data/model/student_model.dart';
import 'package:workmanager/workmanager.dart';
import '../../add_stu_to_session/data/model/data_view_model.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/routes.dart';
import '../../core/function/check_subscription_status.dart';
import '../../core/function/checkinternet.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import '../../core/service/image_storage_service.dart';
import '../../homePage/controller/homepage_controller.dart';
import '../../linkapi.dart';
import '../../main.dart';
import '../../session/data/model/session_model.dart';
import '../../sqldata/data/sqlift.dart';
import '../../sqldata/function/fun_storage.dart';
import '../data/attendance_data.dart';
import '../data/model/attendance_model.dart';

class StudentAttendanceController extends GetxController {
  final AttendanceData attendanceData;
  final SqlDB sqlDB = SqlDB();
  StudentAttendanceController(this.attendanceData);
  //////////text editing//////////////////////
  var dateController = TextEditingController();
  var dateControllerEdit = TextEditingController();
  var dateForController = TextEditingController();
  var dateToController = TextEditingController();
  var notesController = TextEditingController();
  var editNotesControllers = TextEditingController();
  //////// config///////////////////////////////
  GlobalKey<FormState> formState = GlobalKey<FormState>();

  MyServices myServices = Get.find();
  final InternetChecker internetChecker = Get.find<InternetChecker>();
  /////////////////string/////////////////////
  RxString selectSelectedStudentsReport = ''.obs;
  RxString selectSessionEdit = ''.obs;
  RxString selectSession = ''.obs;
  RxString selectSessionReport = ''.obs;
  var selectedSession = ''.obs;
  RxString selectState = "".obs;
  int? _currentBatchId;
  ////////////data List//////////
  // var notesControllers = <String, TextEditingController>{};
  var allStudentsSession = <ViewStudentSessionModel>[].obs;
  var sessions = <SessionModel>[].obs;
  var selectedStudentsReport = [].obs;
  var filterStudents = <ViewStudentSessionModel>[].obs;
  var attendances = <AttendanceModel>[].obs;
  var students = <StudentModel>[].obs;
  var editAttendances = <AttendanceModel>[].obs;
  var studentStates = <String, String>{}.obs;
  var studentNotes = <String, String>{}.obs;
  var studentStates2 = <String, String>{}.obs;
  var studentNotes2 = <String, String>{}.obs;
  var attendanceReport = <Map<String, dynamic>>[].obs;
  var notesControllers = <TextEditingController>[].obs;
  RxBool hasConInter = true.obs;
  RxBool isReportSending = false.obs;
  RxBool isAttenNOTAsync = false.obs;

  StatusRequest statusRequest = StatusRequest.none;
  RxBool isReportSending2 = false.obs;
  void initializeControllers(int studentCount) {
    notesControllers.value = List.generate(studentCount, (index) => TextEditingController());
  }

  /////////////data//////////////////////////
  List<StateAttendanceModel> states = [
    StateAttendanceModel(id: "1", state: "حاضر"),
    StateAttendanceModel(id: "2", state: "غائب"),
    StateAttendanceModel(id: "3", state: "متأخر"),
    StateAttendanceModel(id: "4", state: "مستأذن")
  ];

  @override
  void onInit() async {
    checkSubscriptionStatus();

    super.onInit();
    dateController.text = setTodayDate();
    dateControllerEdit.text = setTodayDate();
    dateToController.text = setTodayDate();

    internetChecker.registerCallback(_handleInternetChange);
    await sendStoredAttendance();
    await sendEditAttendance();
    await getStudents();
    checkAttenAsync();
  }

  void checkAttenAsync() async {
    isAttenNOTAsync.value = await attendanceData.checkAttendance();
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في التحضير  .");
      await sendStoredAttendance();
      await sendEditAttendance();
      hasConInter.value = true;
    } else {
      getStudents();
      print("🚫 الاتصال بالإنترنت مفقود في شاشة التحضير.");
      hasConInter.value = false;
    }
  }

  String getStateName(String stateId) {
    final state =
        states.firstWhere((s) => s.id == stateId, orElse: () => StateAttendanceModel(id: '', state: 'غير محدد'));
    return state.state;
  }

  void getStudentsBySessionId(String sessionId) {
    try {
      var studentsList = allStudentsSession.where((studentSession) => studentSession.sessionId == sessionId).toList();

      selectedStudentsReport.assignAll(studentsList);
      print(" data:${selectedStudentsReport[0].studentName}");
    } catch (e) {
      print("Error fetching students for session $sessionId: $e");
    }
  }

  void filterStudentsBySession(String sessionId) {
    filterStudents.value = allStudentsSession.where((studentSession) => studentSession.sessionId == sessionId).toList();
    update();
  }

  void filterStudentsBySessionAndDate(String sessionId, String selectedDate) {
    editAttendances.value =
        attendances.where((att) => att.sessionId == sessionId && att.dateDay == dateControllerEdit.text).toList();
    // print(editAttendances[0].studentId);

    update();
  }

  Future<void> sendEditAttendance() async {
    if (isReportSending.value) return; // منع التكرار
    isReportSending.value = true;
    await sendStoredAttendance();
    print("بدء إرسال تعديلات الحضور...");

    try {
      // التحقق من الاتصال بالإنترنت
      if (!internetChecker.isConnected.value) {
        // showNotification(
        //   "لا يوجد اتصال بالإنترنت",
        //   "يرجى التحقق من الاتصال والمحاولة مرة أخرى.",
        // );
        return;
      }

      // جلب التعديلات غير المتزامنة
      Database? mydb = await sqlDB.db;
      List<Map<String, dynamic>> storedAttendance = await mydb!.query(
        "attendance",
        where: "is_synced = 2",
      );

      if (storedAttendance.isEmpty) {
        print("لا توجد تعديلات غير متزامنة لإرسالها.");
        return;
      }

      int successCount = 0;
      int failureCount = 0;
      await mydb.transaction((txn) async {
        for (var attendance in storedAttendance) {
          int retryCount = 0;
          bool success = false;

          while (retryCount < 3 && !success) {
            try {
              var response = await attendanceData.editPostData(
                attendance['id'].toString(),
                attendance['student_id'].toString(),
                attendance['state'].toString(),
                attendance['school_id'].toString(),
                attendance['date_day'].toString(),
                attendance['notes'].toString(),
              );

              if (response is Map && response['status'] == 'success') {
                await txn.update(
                  "attendance",
                  {'is_synced': 0}, // تحديث الحالة إلى متزامن
                  where: "id = ?",
                  whereArgs: [attendance['id']],
                );
                successCount++;
                success = true;
              } else if (response['status'] == 'failure' &&
                  response['message']?.contains('لم يتم تعديل أي بيانات، لكنها محدثة بالفعل.') == true) {
                await txn.delete(
                  "attendance",
                  where: "id = ?",
                  whereArgs: [attendance['id']],
                );
                failureCount++;
                print("تم حذف الحضور لأنه موجود مسبقًا في السيرفر");
                success = true;
              } else {
                throw Exception("فشل في مزامنة الحضور مع ID: ${attendance['id']}");
              }
            } catch (e) {
              retryCount++;
              if (retryCount >= 3) {
                failureCount++;
                print("فشل إرسال الحضور مع ID: ${attendance['id']} بعد 3 محاولات. الخطأ: $e");
              } else {
                print("إعادة المحاولة ($retryCount) للحضور مع ID: ${attendance['id']}");
                await Future.delayed(const Duration(seconds: 2)); // انتظر قبل إعادة المحاولة
              }
            }
          }
        }
      });
      print("تم إرسال $successCount تعديلًا بنجاح.");
      print("فشل إرسال $failureCount تعديلًا.");

      // إشعار المستخدم بنتيجة العملية
      showNotification(
        "تمت المزامنة",
        "تم إرسال $successCount تعديلًا بنجاح.",
      );
      //\nفشل إرسال $failureCount تعديلًا.
    } catch (e) {
      print("حدث خطأ أثناء إرسال التعديلات: $e");
      // showNotification(
      //   "خطأ في المزامنة",
      //   "حدث خطأ أثناء إرسال التعديلات. يرجى المحاولة مرة أخرى.",
      // );
    } finally {
      // إعادة تعيين المتغير للسماح بإعادة التنفيذ
      isReportSending.value = false;
    }
  }

  Future<void> storeEditAttendanceLocally() async {
    try {
      var filteredAttendancesEdit = editAttendances
          .where((att) => studentStates2[att.studentId] != null || studentNotes2[att.studentId] != null)
          .toList();

      Database? mydb = await sqlDB.db;
      await mydb!.transaction((txn) async {
        for (var studentSession in filteredAttendancesEdit) {
          String selectedState = studentStates2[studentSession.studentId] ?? studentSession.state;
          String notes = studentNotes2[studentSession.studentId] ?? studentSession.notes;

          // التحقق مما إذا كان السجل موجودًا
          int count = Sqflite.firstIntValue(await txn.rawQuery(
                "SELECT COUNT(*) FROM attendance WHERE student_id = ? AND session_id = ? AND date_day = ?",
                [studentSession.studentId, studentSession.sessionId, dateControllerEdit.text],
              )) ??
              0;

          if (count > 0) {
            // السجل موجود، نقوم بالتحديث فقط
            await txn.update(
              "attendance",
              {
                "state": selectedState,
                "notes": notes,
                "is_synced": 2,
              },
              where: "student_id = ? AND session_id = ? AND date_day = ?",
              whereArgs: [studentSession.studentId, studentSession.sessionId, dateControllerEdit.text],
            );
            print("تم تعديل سجل الحضور للطالب ${studentSession.studentId}");
          } else {
            // السجل غير موجود، لا تفعل شيئًا
            print("لم يتم العثور على السجل للطالب ${studentSession.studentId}، لم يتم إدخال بيانات جديدة.");
          }
        }
      });

      Get.snackbar(
        'تنبيه',
        'تم تخزين التعديلات محليًا.',
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      print("Error: $e");
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء تخزين التعديلات محليًا.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> editAttendance() async {
    await storeEditAttendanceLocally();

    if (internetChecker.isConnected.value) {
      await sendEditAttendance();
    } else {
      Workmanager().registerPeriodicTask(
        "send_edit_attendance_task",
        "send_edit_attendance",
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(minutes: 5),
      );
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          'تنبيه',
          'تم تخزين التعديلات محليًا. سيتم إرسالها عند توفر الاتصال بالإنترنت.',
          backgroundColor: Colors.orangeAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
    await getAttendance();
    editAttendances.clear();

    update();
  }

  Future<void> getMonthlyAttendanceReport() async {
    var records = await attendanceData.getAttendanceBetweenDates(
        selectSelectedStudentsReport.value, dateForController.text, dateToController.text);

    attendanceReport.value = records.map((record) {
      return {
        'student_id': record['student_id'],
        'date': record['date_day'],
        'state': record['state'],
        'notes': record['notes']
      };
    }).toList();
  }

  Future<void> getStudents() async {
    statusRequest = StatusRequest.loading;
    update();

    var localStudents = await attendanceData.getStudentsFromLocal();
    students.assignAll(
      (localStudents).map((data) => StudentModel.fromJson(data)).toList(),
    );
    var localSessions = await attendanceData.getSessionsFromLocal();
    sessions.assignAll(
      localSessions.map((data) => SessionModel.fromJson(data)).toList(),
    );
    var localAllStudentsSession = await attendanceData.getAllSessionStudentFromLocal();
    allStudentsSession.assignAll(
      localAllStudentsSession.map((data) => ViewStudentSessionModel.fromJson(data)).toList(),
    );

    var attendance = await attendanceData.getAttendanceFromLocal();
    attendances.assignAll(
      attendance.map((data) => AttendanceModel.fromJson(data)).toList(),
    );
    if (localSessions.isNotEmpty) {
      statusRequest = StatusRequest.success;
      update();
    }
    bool isConnected = await checkInternet(); ////
    if (isConnected) {
      var response = await attendanceData.getAttendances();

      if (response is Map && response['status'] == 'success') {
        statusRequest = StatusRequest.success;
        update();
        var sessionData = response['dataSession'].cast<Map<String, dynamic>>();
        sessions
            .assignAll((response['dataSession'] as List).map((dataSess) => SessionModel.fromJson(dataSess)).toList());
        //////////////////////
        var studentData = response['dataStudent'].cast<Map<String, dynamic>>();
        students.assignAll((response['dataStudent'] as List).map((dataStu) => StudentModel.fromJson(dataStu)).toList());
        //////////////////
        var studentSessionData = response['dataStudentAll'].cast<Map<String, dynamic>>();
        allStudentsSession.assignAll(
          (response['dataStudentAll'] as List).map((data) => ViewStudentSessionModel.fromJson(data)).toList(),
        );
        ///////////////////////////
        ///
        var attendancesDate = response['dataAttendance'].cast<Map<String, dynamic>>();
        attendances.assignAll(
          (response['dataAttendance'] as List).map((data) => AttendanceModel.fromJson(data)).toList(),
        );

        FunStorage funStorage = FunStorage();
        await funStorage.saveDataWithCheck(
          "student",
          studentData,
          ["student_id"],
        );
        await funStorage.saveDataWithCheck(
          "session_create",
          sessionData,
          ["session_id"],
        );

        await funStorage.saveDataWithCheck(
          "view_student_sessions",
          studentSessionData,
          ["session_id", "student_id"],
        );
        await funStorage.saveDataWithCheck(
          "attendance",
          attendancesDate,
          ["session_id", "student_id", "date_day"],
        );
      } else {
        Get.snackbar(
          "خطأ",
          "لم يتم تحميل بيانات الطلاب.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      Get.snackbar(
        "ملاحظة",
        "لا يوجد اتصال بالانترنت سيتم التعامل مع البيانات المحليه",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color.fromARGB(255, 240, 205, 100),
        colorText: Colors.white,
      );
    }

    statusRequest = StatusRequest.success;
    update();
    // await getAttendance();
  }

  Future<void> getAttendance() async {
    var attendance = await attendanceData.getAttendanceFromLocal();
    attendances.assignAll(
      attendance.map((data) => AttendanceModel.fromJson(data)).toList(),
    );

    bool isConnected = await checkInternet(); ////
    if (isConnected) {
      var response = await attendanceData.getAttendances();

      if (response is Map && response['status'] == 'success') {
        var attendancesDate = response['dataAttendance'].cast<Map<String, dynamic>>();
        attendances.assignAll(
          (response['dataAttendance'] as List).map((data) => AttendanceModel.fromJson(data)).toList(),
        );
        FunStorage funStorage = FunStorage();
        await funStorage.saveDataWithCheck(
          "attendance",
          attendancesDate,
          ["session_id", "student_id", "date_day"],
        );
      }
    }
    update();
  }

  Future<void> addAttendance() async {
    if (formState.currentState!.validate()) {
      if (isReportSending.value) return; // ✅ منع التكرار
      isReportSending.value = true;

      try {
        statusRequest = StatusRequest.loading;
        update();

        // ✅ تخزين البيانات محليًا فقط
        await _storeAttendanceLocally();
        statusRequest = StatusRequest.success;
        update();
        if (internetChecker.isConnected.value) {
          sendStoredAttendance();
        } else {
          Workmanager().registerPeriodicTask(
            "send_attendance_task",
            "send_attendance",
            frequency: const Duration(minutes: 15),
            constraints: Constraints(networkType: NetworkType.connected),
            backoffPolicy: BackoffPolicy.exponential,
            backoffPolicyDelay: const Duration(minutes: 5),
          );
        }
      } catch (e) {
        Get.snackbar("خطأ", "حدث خطأ أثناء معالجة البيانات: ${e.toString()}",
            backgroundColor: Colors.red, colorText: Colors.white);
        print("❌ خطأ في addAttendance: $e");
      } finally {
        isReportSending.value = false;
        update();
      }
    } else {
      if (!Get.isSnackbarOpen) {
        Get.snackbar('خطأ', "تأكد من أنك قمت بتعبئة الحقول المطلوبة");
      }
    }
  }

  Future<void> _storeAttendanceLocally() async {
    Database? mydb = await sqlDB.db;
    int num = 0;

    if (mydb == null) {
      Get.snackbar("خطأ", "فشل الاتصال بقاعدة البيانات.", backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      List<int> studentsToRemove = []; // ✅ قائمة مؤقتة لحفظ الطلاب المراد حذفهم

      await mydb.transaction((txn) async {
        for (var studentSession in List.from(filterStudents)) {
          // ✅ عمل نسخة لتجنب الخطأ
          String selectedState = studentStates[studentSession.studentId] ?? "1";
          String notes = studentNotes[studentSession.studentId] ?? '';

          var existingAttendance = await txn.query(
            "attendance",
            where: "date_day = ? AND session_id = ? AND student_id = ?",
            whereArgs: [dateController.text, selectSession.value, studentSession.studentId],
          );

          if (existingAttendance.isEmpty) {
            var attendanceData = {
              "student_id": studentSession.studentId,
              "session_id": selectSession.value,
              "date_day": dateController.text,
              "state": selectedState,
              "notes": notes,
              "school_id": myServices.sharedPreferences.getString("schoolId"),
              "is_synced": 1,
            };

            int insertedId = await txn.insert("attendance", attendanceData);
            if (insertedId > 0) {
              num++;
              studentsToRemove.add(int.parse(studentSession.studentId)); // ✅ تخزين الطالب للحذف لاحقًا
            } else {
              print("❌ فشل في إدخال بيانات الطالب ${studentSession.studentId}");
            }
          } else {
            print("⚠️ الطالب ${studentSession.studentId} مسجل مسبقًا.");
          }
        }
      });

      filterStudents.removeWhere((student) => studentsToRemove.contains(int.parse(student.studentId)));

      if (num > 0) {
        showCustomDialog(num: num);
      } else {
        showCustomDialog(num: 0);
      }
    } catch (e) {
      print("❌ خطأ أثناء تخزين الحضور محليًا: $e");
      Get.snackbar("خطأ", "حدث خطأ أثناء تخزين الحضور: ${e.toString()}",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

// إرسال الحضور المخزن محليًا
  Future<void> sendStoredAttendance({int retryCount = 0}) async {
    if (isReportSending2.value) {
      print("⛔ عملية إرسال أخرى جارية بالفعل - يتم تجاهل الطلب");
      return;
    }
    isReportSending2.value = true;
    if (_currentBatchId != null) {
      print("⛔ Batch قيد التنفيذ بالفعل (ID: $_currentBatchId)، يتم تجاهل الطلب");
      return;
    }

    final batchId = DateTime.now().millisecondsSinceEpoch;
    _currentBatchId = batchId;
    print("🆔 بدء دفعة جديدة (ID: $batchId)");

    Database? mydb = await sqlDB.db;
    try {
      if (!internetChecker.isConnected.value) {
        print("🌐 [Batch $batchId] لا يوجد اتصال بالإنترنت");
        isReportSending2.value = false; // ✅ تعديل هنا
        return;
      }

      if (mydb == null) {
        throw Exception("⚠️ [Batch $batchId] فشل في الاتصال بقاعدة البيانات");
      }

      List<Map<String, dynamic>> storedAttendance = await mydb.query(
        "attendance",
        where: "is_synced = 1",
      );

      if (storedAttendance.isEmpty) {
        print("✅ [Batch $batchId] لا توجد بيانات غير متزامنة");
        isReportSending2.value = false; // ✅ تعديل هنا
        return;
      }

      List<Map<String, dynamic>> attendancesToSend = storedAttendance.map((attendance) {
        return {
          'id': attendance['id'].toString(),
          'student_id': attendance['student_id'].toString(),
          'state': attendance['state'].toString(),
          'school_id': myServices.sharedPreferences.getString("schoolId").toString(),
          'session_id': attendance['session_id'].toString(),
          'date_day': attendance['date_day'].toString(),
          'notes': attendance['notes'].toString(),
          'batch_id': batchId.toString(),
        };
      }).toList();

      print("📤 [Batch $batchId] جاهز للإرسال: ${attendancesToSend.length} سجل");

      var response = await attendanceData.postBatchData(attendancesToSend);

      if (response is! Map<String, dynamic>) {
        throw Exception("⚠️ [Batch $batchId] نوع الاستجابة غير متوقع");
      }

      int successCount = 0;
      int failureCount = 0;

      if (response['status'] == 'success') {
        if (response['attendance_results'] is Map && response['attendance_results']['details'] is List) {
          List details = response['attendance_results']['details'];
          for (var result in details) {
            if (result is Map<String, dynamic> && result.containsKey('id')) {
              int attendanceId = result['id'];
              String status = result['status'];
              String message = result['message'] ?? '';

              if (status == 'success') {
                await mydb.update(
                  "attendance",
                  {'is_synced': 0},
                  where: "id = ? AND is_synced = 1",
                  whereArgs: [attendanceId],
                );
                successCount++;
              } else if (message.contains("تم تسجيل الحضور مسبقاً")) {
                await mydb.delete(
                  "attendance",
                  where: "id = ?",
                  whereArgs: [attendanceId],
                );
                failureCount++;
              } else {
                failureCount++;
              }
            }
          }
        } else if (response['results'] is List) {
          for (var result in response['results']) {
            if (result is Map<String, dynamic> && result.containsKey('id')) {
              int attendanceId = result['id'];
              if (result['status'] == 'success') {
                await mydb.update(
                  "attendance",
                  {'is_synced': 0},
                  where: "id = ? AND is_synced = 1",
                  whereArgs: [attendanceId],
                );
                successCount++;
              } else {
                failureCount++;
              }
            }
          }
        }

        print("""
📊 [Batch $batchId] النتائج:
- تم إرسال: $successCount
- فشل في إرسال: $failureCount
""");

        showNotification(
            "مزامنة الحضور", "تم إرسال $successCount حضورًا${failureCount != 0 ? "\nفشل $failureCount حضورًا" : ""}");

        if (failureCount != 0 && retryCount < 3) {
          print("🔄 [Batch $batchId] إعادة محاولة للفاشلين (المحاولة: ${retryCount + 1})");
          await Future.delayed(Duration(seconds: 2));
          await sendStoredAttendance(retryCount: retryCount + 1);
        }
      } else {
        throw Exception("⚠️ [Batch $batchId] فشل في المزامنة: ${response['message']}");
      }
    } catch (e) {
      print("❌ [Batch $batchId] خطأ: $e");
      _scheduleRetry(retryCount);
    } finally {
      if (_currentBatchId == batchId) {
        _currentBatchId = null; // ✅ إعادة تعيين المعرف الحالي
      }
      isReportSending2.value = false;
      print("🏁 [Batch $batchId] انتهت العملية");
    }
  }

// جدولة إعادة المحاولة في حالة الفشل
  void _scheduleRetry(int retryCount) {
    if (retryCount < 3) {
      int delay = (5 * (retryCount + 1)); // تأخير متزايد (5 ثواني * رقم المحاولة)
      Future.delayed(Duration(seconds: delay), () {
        sendStoredAttendance(retryCount: retryCount + 1);
      });
    } else {
      print("⚠️ تم تجاوز الحد الأقصى من المحاولات.");
    }
  }

  void clearControllers() {
    dateController.clear();
    studentStates.clear();
    notesControllers.clear();
    selectedStudentsReport.clear();
    selectedSession.value = '';
    filterStudents.clear();
    // for (var controller in notesControllers.values) {
    //   controller.clear(); // إفراغ الحقول المرتبطة بكل طالب
    // }
    // studentNotes.clear(); // إعادة تعيين بيانات الملاحظات لكل الطلاب

    update();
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

  Future<void> selectDateEdit(BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text = "${pickedDate.toLocal()}".split(' ')[0];
      filterStudentsBySessionAndDate(selectSessionEdit.value, dateController.text);
    }
  }

  Future<void> selectMonth(BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'اختر الشهر',
      fieldLabelText: 'الشهر',
      fieldHintText: 'شهر/سنة',

      initialDatePickerMode: DatePickerMode.year, // تحديد الوضع الافتراضي للسنة
    );

    if (pickedDate != null) {
      String formattedDate = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}";
      dateController.text = formattedDate;
    }
  }

  Future<void> deleteAttendance(String stuId, String date) async {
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
      var response = await attendanceData.deleteAttendance(stuId, date);
      Get.back();
      if (response is Map && response['status'] == 'success') {
        await attendanceData.deleteAttendanceFromLocal(stuId, date);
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
        await getMonthlyAttendanceReport();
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

  Future<bool> checkSyncedRecords(String date) async {
    Database? mydb = await sqlDB.db;
    final result = await mydb!.query(
      "attendance",
      where: "date_day = ? AND session_id = ? AND is_synced = 1",
      whereArgs: [date, selectSession.value],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> deleteSyncedRecords(String date) async {
    try {
      // 1. حذف من السيرفر أولاً
      final response = await attendanceData.deleteAllAttendance(
        selectSession.value,
        date,
      );

      if (response['status'] != 'success') {
        throw Exception("فشل حذف من السيرفر");
      }

      // 2. حذف من المحلي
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
        "attendance",
        where: "date_day = ? AND session_id = ?",
        whereArgs: [date, selectSession.value],
      );
      return deleted > 0;
    } catch (e) {
      print("خطأ في حذف السجلات المحلية: $e");
      return false;
    }
  }

// استبدل دوال التصدير بهذه الدوال المعدلة

  Future<void> shareReport() async {
    if (attendanceReport.isEmpty) {
      Get.snackbar("تحذير", "لا توجد بيانات لعرضها", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    String reportText = _generateReportText();

    try {
      final whatsappUrl = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(reportText)}");

      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء المشاركة: ${e.toString()}",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  String _generateReportText() {
    String reportText = "📚 *تقرير ملخص لحضور الطالب*\n\n";

    var student = selectedStudentsReport.firstWhere(
      (stu) => stu.studentId == selectSelectedStudentsReport.value,
      orElse: () => null,
    );

    if (student != null) {
      reportText += "👤 *الاسم:* ${student.studentName}\n";
      reportText += "📅 *الفترة:* من ${dateForController.text} إلى ${dateToController.text}\n";
      reportText += "────────────────────────\n";
    }

    reportText += "📌 *تفاصيل الحضور اليومي:*\n";
    for (var record in attendanceReport) {
      final date = DateTime.parse(record['date']);
      final dayName = DateFormat('EEEE', 'ar').format(date); // اسم اليوم
      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      final stateName = getStateName(record['state']);
      final notes = record['notes'];

      reportText += "🗓️ $dayName - $formattedDate\n";
      reportText += "▪️ الحالة: $stateName";

      if (notes != null && notes.isNotEmpty) {
        reportText += "\n📝 ملاحظة: _${notes}_";
      }

      reportText += "\n\n";
    }

    reportText += "📊 *إحصائيات:\n*";
    reportText += "✅ الحضور: ${attendanceReport.where((r) => r['state'] == '1').length}\n";
    reportText += "❌ الغياب: ${attendanceReport.where((r) => r['state'] == '2').length}\n";
    reportText += "⏰ المتأخرون: ${attendanceReport.where((r) => r['state'] == '3').length}\n";
    reportText += "📄 المستأذنون: ${attendanceReport.where((r) => r['state'] == '4').length}\n";

    reportText += "\n📤 تم إنشاء هذا التقرير تلقائيًا عبر  تطبيق حلقتي.\n";

    return reportText;
  }

  Future<void> generatePdfReport() async {
    if (attendanceReport.isEmpty) {
      Get.snackbar("تحذير", "لا توجد بيانات لعرضها", backgroundColor: Colors.orange);
      return;
    }

    try {
      final pdf = pw.Document();
      final student = selectedStudentsReport.firstWhere(
        (stu) => stu.studentId == selectSelectedStudentsReport.value,
        orElse: () => null,
      );

      // تحميل الخط العربي
      final arabicFont = pw.Font.ttf(
        await rootBundle.load("assets/fonts/Amiri/Amiri-Regular.ttf"),
      );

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

      // إضافة صفحات التقرير
      pdf.addPage(
        pw.MultiPage(
          theme: pw.ThemeData.withFont(base: arabicFont),
          textDirection: pw.TextDirection.rtl,
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => [
            _buildStudentReportCoverPage(arabicFont, imageProvider, student),
            pw.SizedBox(height: 10),
            _buildStudentAttendanceDetailsTable(arabicFont),
            pw.SizedBox(height: 10),
            _buildStudentStatisticsTable(arabicFont),
            pw.SizedBox(height: 10),
            _buildSignaturesSection(arabicFont),
          ],
        ),
      );
      Get.back();
      // حفظ الملف في التخزين المؤقت

      final output = students.firstWhere((test) => test.studentId == selectSelectedStudentsReport.value).studentName;

      final directory = await getExternalStorageDirectory(); // أو getApplicationDocumentsDirectory
      final path = directory!.path;

      final file = File('$path/تقرير_حضور_الطالب$output.pdf');

      await file.writeAsBytes(await pdf.save());

      // عرض رسالة نجاح
      Get.snackbar(
        "نجاح",
        "تم تصدير تقرير الحضور إلى PDF بنجاح.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // فتح الملف
      await op.OpenFile.open(file.path);
    } catch (e) {
      Get.snackbar("خطأ", "حدث خطأ أثناء تصدير تقرير الحضور: ${e.toString()}", backgroundColor: Colors.red);
      print(e);
    }
  }

  pw.Widget _buildStudentReportCoverPage(pw.Font arabicFont, pw.MemoryImage imageProvider, student) {
    final schoolName =
        HomepageController().myServices.sharedPreferences.getString("schoolNameAr") ?? "اسم المدرسة غير محدد";

    return pw.Center(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 5),
        decoration: pw.BoxDecoration(
          // color: PdfColors.grey100,
          border: pw.Border.all(
            color: PdfColors.blue800,
            width: 2.5,
          ),
          borderRadius: pw.BorderRadius.circular(16),
        ),
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // ✅ صف المعلومات + الشعار
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // معلومات المدرسة والحلقة
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _buildSmallText(
                      ' المدرسة:',
                      schoolName,
                      arabicFont,
                      PdfColors.blue900,
                    ),
                    pw.SizedBox(height: 8),
                    _buildSmallText(
                      ' الحلقة:',
                      student?.sessionName ?? "غير محدد",
                      arabicFont,
                      PdfColors.blue900,
                    ),
                  ],
                ),

                // صورة الشعار
                pw.Container(
                  width: 90,
                  height: 90,
                  child: pw.ClipOval(
                    child: pw.Image(imageProvider, fit: pw.BoxFit.cover),
                  ),
                ),

                // معلومات الطالب
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 170,
                      child: _buildSmallText(
                        ' الطالب:',
                        student?.studentName ?? "غير محدد",
                        arabicFont,
                        PdfColors.blue900,
                      ),
                    )
                  ],
                ),
              ],
            ),
            // ✅ العنوان الرئيسي
            pw.Text(
              'تقرير حضور الطالب',
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red800,
                font: arabicFont,
              ),
            ),
            pw.Divider(color: PdfColors.blue800, thickness: 1),

            // ✅ الفترة الزمنية
            pw.Text(
              'الفترة: ${dateForController.text}  &  ${dateToController.text}',
              style: pw.TextStyle(
                fontSize: 14,
                color: PdfColors.black,
                font: arabicFont,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildStudentAttendanceDetailsTable(pw.Font arabicFont) {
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
            _buildTableCell('ملاحظات', arabicFont, isHeader: true),
            _buildTableCell('الحالة', arabicFont, isHeader: true),
            _buildTableCell('اليوم', arabicFont, isHeader: true),
            _buildTableCell('التاريخ', arabicFont, isHeader: true),
          ],
        ),

        // Data rows
        ...attendanceReport.map((record) {
          final state = record['state'];
          final stateName = getStateName(state);
          final stateColor = _getTextColorByState(state); // لون النص فقط

          return pw.TableRow(
            children: [
              _buildTableCell(record['notes'] ?? "-", arabicFont),
              _buildTableCell(stateName, arabicFont, textColor: stateColor),
              _buildTableCell(formatDateWithNameDay(record['date']), arabicFont),
              _buildTableCell(record['date'], arabicFont),
            ],
          );
        }),
      ],
    );
  }

// Helper method to get text color by state
  PdfColor _getTextColorByState(String? state) {
    switch (state) {
      case '1':
        return PdfColors.green800; // حاضر
      case '2':
        return PdfColors.red800; // غائب
      case '3':
        return PdfColors.orange800; // متأخر
      case '4':
        return PdfColors.cyan800; // مستأذن
      default:
        return PdfColors.black;
    }
  }

// Helper method to build cell
  pw.Widget _buildTableCell(
    String text,
    pw.Font font, {
    bool isHeader = false,
    PdfColor textColor = PdfColors.black,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          font: font,
          fontSize: 13,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: textColor,
        ),
      ),
    );
  }

  pw.Widget _buildStudentStatisticsTable(pw.Font arabicFont) {
    return pw.Table.fromTextArray(
      border: pw.TableBorder.all(
        color: PdfColors.blue800,
        width: 1,
      ),
      headers: ['العدد', 'النوع'],
      headerStyle: pw.TextStyle(
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.black,
        font: arabicFont,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.orange300,
      ),
      cellStyle: pw.TextStyle(
        fontSize: 11,
        font: arabicFont,
      ),
      cellAlignments: {
        0: pw.Alignment.center, // العدد
        1: pw.Alignment.centerRight, // النوع
      },
      rowDecoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
      ),
      data: [
        ['${attendanceReport.where((r) => r['state'] == '1').length}', 'الحضور'],
        ['${attendanceReport.where((r) => r['state'] == '2').length}', 'الغياب'],
        ['${attendanceReport.where((r) => r['state'] == '3').length}', 'المتأخرون'],
        ['${attendanceReport.where((r) => r['state'] == '4').length}', 'المستأذنون'],
      ],
    );
  }

  pw.Widget _buildSignaturesSection(pw.Font arabicFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
      children: [
        pw.Column(
          children: [
            pw.Text('توقيع ولي الأمر', style: pw.TextStyle(font: arabicFont)),
            pw.SizedBox(height: 20),
            pw.Container(
              width: 150,
              height: 1,
              decoration: const pw.BoxDecoration(
                color: PdfColors.black,
              ),
            ),
          ],
        ),
        pw.Column(
          children: [
            pw.Text('توقيع المدير', style: pw.TextStyle(font: arabicFont)),
            pw.SizedBox(height: 20),
            pw.Container(
              width: 150,
              height: 1,
              decoration: const pw.BoxDecoration(
                color: PdfColors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildSmallText(String value, String label, pw.Font font, PdfColor color) {
    return pw.Row(
      // mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text(value, style: pw.TextStyle(font: font, fontSize: 17, color: color, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(width: 7),
        pw.Text(label, style: pw.TextStyle(font: font, fontSize: 15, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  void showCustomDialog({required int num}) {
    Get.dialog(
      barrierColor: Colors.black.withOpacity(0.7),
      Dialog(
        backgroundColor: Colors.transparent,
        insetAnimationDuration: const Duration(milliseconds: 600),
        insetAnimationCurve: Curves.elasticOut,
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, scale, child) {
              final clampedScale = scale.clamp(0.0, 1.0);
              final opacity = clampedScale;
              return Transform.scale(
                scale: clampedScale,
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.85,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      gradient: num > 0
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.white, Colors.green.shade50],
                            )
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.white, Colors.orange.shade50],
                            ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // إضافة تأثير اهتزاز للرمز
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.bounceOut,
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, -20 * (1 - value)),
                              child: child,
                            );
                          },
                          child: Icon(
                            num > 0 ? Icons.check_circle : Icons.info,
                            color: num > 0 ? Colors.green : Colors.orange,
                            size: 70,
                          ),
                        ),

                        const SizedBox(height: 15),

                        // إضافة تأثير كتابة للنص
                        Text(
                          num > 0 ? "نجاح 🎉" : "تنبيه 📢",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: num > 0 ? Colors.green : Colors.orange,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          num > 0
                              ? "تم تحضير $num طالب/ة بنجاح.\n\nقم بالانتقال إلى شاشة التقارير لمراجعة التفاصيل ✨"
                              : "جميع الطلاب محضرين مسبقًا.\nلا توجد بيانات جديدة.",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 25),

                        if (num > 0)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ElevatedButton.icon(
                                icon: const Icon(Icons.assignment_outlined, color: Colors.white, size: 22),
                                label: const Text("الذهاب للتقارير", style: TextStyle(fontSize: 16)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  elevation: 5,
                                  shadowColor: Colors.green.withOpacity(0.5),
                                ),
                                onPressed: () {
                                  Get.back();
                                  Get.toNamed(AppRoutes.dailyReportScreen);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red, size: 22),
                                onPressed: () {
                                  Get.back();
                                },
                              ),
                            ],
                          ),
                        if (num == 0)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 5,
                              shadowColor: Colors.orange.withOpacity(0.5),
                            ),
                            onPressed: () => Get.back(),
                            child: const Text("موافق", style: TextStyle(fontSize: 16)),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AnimatedText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const AnimatedText({super.key, required this.text, required this.style});

  @override
  _AnimatedTextState createState() => _AnimatedTextState();
}

class _AnimatedTextState extends State<AnimatedText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _animation = IntTween(begin: 0, end: widget.text.length).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Text(
          widget.text.substring(0, _animation.value),
          style: widget.style,
        );
      },
    );
  }
}
