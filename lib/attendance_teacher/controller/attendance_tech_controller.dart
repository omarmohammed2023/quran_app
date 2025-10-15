import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/attendance/data/model/state_attendance.dart';
import 'package:system_quran/core/function/set_today_date.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/student/data/model/student_model.dart';
import 'package:workmanager/workmanager.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/check_subscription_status.dart';
import '../../core/function/checkinternet.dart';
import '../../main.dart';
import '../../sqldata/data/sqlift.dart';
import '../../sqldata/function/fun_storage.dart';
import '../../techer/data/model/teacher_model.dart';
import '../data/attendance_teach_data.dart';
import '../data/model/attendance_model.dart';

class TeacherAttendanceController extends GetxController {
  final TeacherAttendanceData attendanceData;
  final SqlDB sqlDB = SqlDB();
  TeacherAttendanceController(this.attendanceData);
  var notesControllers = <String, TextEditingController>{};
  final InternetChecker internetChecker = Get.find();

  RxString selectSelectedStudentsReport = ''.obs;
  var selectedTeacherReport = "".obs;
  var attendances = <TeacherAttendanceModel>[].obs;
  var students = <StudentModel>[].obs;
  var editAttendances = <TeacherAttendanceModel>[].obs;
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  var dateController = TextEditingController();
  var dateControllerEdit = TextEditingController();
  var fromDateController = TextEditingController();
  var toDateController = TextEditingController();
  RxBool isLoading = false.obs;
  var reports = <Map<String, dynamic>>[].obs;
  var dateFromController = TextEditingController();
  var dateToController = TextEditingController();
  var notesController = TextEditingController();

  var editNotesControllers = TextEditingController();
  StatusRequest statusRequest = StatusRequest.none;
  var selectedSession = ''.obs;
  MyServices myServices = Get.find();
  RxBool isReportSending = false.obs;
  List<StateAttendanceModel> states = [
    StateAttendanceModel(id: "1", state: "حاضر"),
    StateAttendanceModel(id: "2", state: "غائب"),
    StateAttendanceModel(id: "3", state: "متأخر"),
    StateAttendanceModel(id: "4", state: "مستأذن")
  ];

  RxBool isReportSending2 = false.obs;
  RxString selectState = "".obs;
  var teachers = <TeacherModel>[].obs;
  var selectedTeachersReport = [].obs;
  var teacherStates = <String, String>{}.obs;
  var teacherNotes = <String, String>{}.obs;
  var teacherStates2 = <String, String>{}.obs;
  var teacherNotes2 = <String, String>{}.obs;
  var attendanceReport = <Map<String, dynamic>>[].obs;
  var attendanceReport2 = <TeacherAttendanceModel>[].obs;
  var filterTeachers = <TeacherModel>[].obs;
  @override
  void onInit() async {
    super.onInit();
    checkSubscriptionStatus();
    dateController.text = setTodayDate();
    dateControllerEdit.text = setTodayDate();
    getTeachers();
    internetChecker.registerCallback(_handleInternetChange);
    await sendStoredAttendance();
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶  الاتصال بالإنترنت متاح الآن في التحضير المدرسين  .");
      await sendStoredAttendance();
    } else {
      getTeachers();
      print("🚫  الاتصال بالإنترنت مفقود في شاشة التحضير المدرسين.");
    }
  }

  void getTeacherByDateDay(String dateDay) {
    try {
      var editAttendances1 =
          attendances.where((att) => att.dateDay == dateDay).toList();
      editAttendances.assignAll(editAttendances1);
      update();
    } catch (e) {
      print("Error fetching students for session ");
    }
  }

  Future<void> getMonthlyAttendanceReport(
      String teacherId, String forDate, String toDate) async {
    var records = await attendanceData.getTeacherAttendanceBetweenDates(
        teacherId, forDate, toDate);

    attendanceReport.value = records.map((record) {
      return {
        'date': record['date_day'],
        'state': record['state'],
        'notes': record['notes']
      };
    }).toList();
  }

  Future<void> getTeachers() async {
    // await sendStoredAttendance();
    var localTeachers = await attendanceData.getTeachersFromLocal();
    teachers.assignAll(
      (localTeachers).map((data) => TeacherModel.fromJson(data)).toList(),
    );
    print(localTeachers);

    var attendance = await attendanceData.getTeacherAttendanceFromLocal();
    attendances.assignAll(
      attendance.map((data) => TeacherAttendanceModel.fromJson(data)).toList(),
    );

    bool isConnected = await checkInternet();
    if (isConnected) {
      var response = await attendanceData.getTeacherAttendances();

      if (response is Map && response['status'] == 'success') {
        var teacherData = response['dataTeacher']
            .cast<Map<String, dynamic>>(); // تغيير dataStudent إلى dataTeacher
        teachers.assignAll((response['dataTeacher'] as List)
            .map((dataStu) => TeacherModel.fromJson(dataStu))
            .toList());

        var attendancesDate =
            response['dataAttendance'].cast<Map<String, dynamic>>();
        attendances.assignAll(
          (response['dataAttendance'] as List)
              .map((data) => TeacherAttendanceModel.fromJson(data))
              .toList(),
        );
        FunStorage funStorage = FunStorage();
        await funStorage.saveDataWithCheck(
          "teacher",
          teacherData,
          ["id"],
        );
        await funStorage.saveDataWithCheck(
          "teacher_attendance",
          attendancesDate,
          ["teacher_id", "date_day"],
        );
      } else {
        if (Get.isSnackbarOpen) {
          Get.snackbar(
            "خطأ",
            "لم يتم تحميل بيانات المدرسين.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } else {
      if (Get.isSnackbarOpen) {
        Get.snackbar(
          "ملاحظة",
          "سيتم التعامل  مع التخزين المحلي والمزامنة عند توفر اتصال بالإنترنت",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    }

    update();
  }

  Future<void> addTeacherAttendance() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      if (isReportSending.value)
        return; // التحقق من أن عملية الإرسال لا تعمل بالفعل
      isReportSending.value = true;

      try {
        // أولاً: حفظ البيانات محليًا
        await _storeAttendanceLocally();
        await sendStoredAttendance();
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
        isReportSending.value = false;
        update();
      }
    } else {
      if (!Get.isSnackbarOpen) {
        Get.snackbar('خطأ', "تأكد من أنك قمت بتعبئة الحقول المطلوبة");
      }
    }
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> _storeAttendanceLocally() async {
    Database? mydb = await sqlDB.db;
    int num = 0;

    await mydb!.transaction((txn) async {
      for (var teacherSession in teachers) {
        String selectedState = teacherStates[teacherSession.id] ?? "1";
        String notes = teacherNotes[teacherSession.id] ?? '';

        // التحقق من عدم وجود تكرار في البيانات
        var existingAttendance = await txn.query(
          "teacher_attendance",
          where: "date_day = ? AND teacher_id = ?",
          whereArgs: [dateController.text, teacherSession.id],
        );

        if (existingAttendance.isEmpty) {
          var attendanceData = {
            "teacher_id": teacherSession.id,
            "date_day": dateController.text,
            "state": selectedState,
            "notes": notes,
            "school_id": myServices.sharedPreferences.getString("schoolId"),
            "is_synced": 1,
          };

          // إدخال بيانات الحضور فقط إذا لم تكن موجودة مسبقًا
          await txn.insert(
            "teacher_attendance",
            attendanceData,
          );
          num++;
          print("تم تخزين بيانات الحضور محليًا للمدرس ${teacherSession.id}");
        } else {
          print("تم تجاهل المدرس ${teacherSession.id} لأنه محضر مسبقًا.");
        }
      }
    });

    // إظهار رسالة نجاح أو تنبيه
    if (num > 0) {
      Get.snackbar(
        "نجاح",
        "تم تحضير $num مدرس/ة بنجاح وتخزين البيانات محليًا.",
        backgroundColor: const Color.fromARGB(255, 57, 212, 62),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        "تنبيه",
        "جميع المدرسين محضرين مسبقًا.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
    teachers.clear();

    // في حالة عدم وجود اتصال بالإنترنت، نقوم بتسجيل المهمة
    if (!internetChecker.isConnected.value) {
      Workmanager().registerOneOffTask(
        "send_teacher_attendance_task",
        "send_teacher_attendance",
        inputData: <String, dynamic>{},
        constraints: Constraints(networkType: NetworkType.connected),
      );
    }
  }

  Future<void> sendStoredAttendance() async {
    if (isReportSending2.value) return;
    isReportSending2.value = true;

    print("بدء إرسال الحضور دفعة واحدة...");

    try {
      if (!internetChecker.isConnected.value) {
        // Get.find<NotificationController>().showNotification(
        //   "لا يوجد اتصال بالإنترنت",
        //   "سيتم مزامنة الحضور عند توفر الإنترنت.",
        // );
        return;
      }

      Database? mydb = await sqlDB.db;
      if (mydb == null) {
        throw Exception("فشل في الاتصال بقاعدة البيانات.");
      }

      List<Map<String, dynamic>> storedAttendance = await mydb.query(
        "teacher_attendance",
        where: "is_synced = 1",
      );

      if (storedAttendance.isEmpty) {
        print("لا توجد حضورات غير متزامنة لإرسالها.");
        return;
      }

      List<Map<String, dynamic>> attendancesToSend =
          storedAttendance.map((attendance) {
        return {
          'id': attendance['id'].toString(),
          'teacher_id': attendance['teacher_id'].toString(),
          'state': attendance['state'].toString(),
          'school_id':
              myServices.sharedPreferences.getString("schoolId").toString(),
          'date_day': attendance['date_day'].toString(),
          'notes': attendance['notes'].toString(),
        };
      }).toList();

      var response =
          await attendanceData.postTeacherAttendanceData(attendancesToSend);

      if (response is! Map<String, dynamic>) {
        print("خطأ: نوع الاستجابة غير متوقع:  ${response.runtimeType}");
        showNotification(
          "خطأ في المزامنة",
          "لم يتم تلقي استجابة صالحة من السيرفر.",
        );
        return;
      }

      if (response['status'] == 'success' && response['results'] is List) {
        List<dynamic> results = response['results'];
        int successCount = 0;
        int failureCount = 0;

        for (var result in results) {
          if (result is Map<String, dynamic> && result.containsKey('id')) {
            int attendanceId = result['id'];

            if (result['status'] == 'success') {
              await mydb.update(
                "teacher_attendance",
                {'is_synced': 0},
                where: "id = ?",
                whereArgs: [attendanceId],
              );
              successCount++;
            } else if (result['status'] == 'failure' &&
                result['message']?.contains('تسجيل الحضور مسبقاً لهذا اليوم') ==
                    true) {
              await mydb.delete(
                "teacher_attendance",
                where: "id = ?",
                whereArgs: [attendanceId],
              );
              failureCount++;
              print("تم حذف الحضور لأنه موجود مسبقًا في السيرفر");
            } else {
              failureCount++;
            }
          }
        }

        showNotification(
          "مزامنة الحضور تمت بنجاح",
          "- تم إرسال $successCount حضورًا بنجاح.\n- لم يتم إرسال $failureCount حضورًا.",
        );
      } else {
        // Get.find<NotificationController>().showNotification(
        //   "خطأ في المزامنة",
        //   "❌ في مزامنة الحضور: \n ${response['message']}",
        // );
        print("❌ في مزامنة الحضور: \n ${response['message']}");
      }
    } catch (e) {
      print("حدث خطأ أثناء إرسال الحضور: $e");
      // showNotification(
      //   "خطأ في المزامنة",
      //   "حدث خطأ أثناء إرسال الحضور. يرجى المحاولة مرة أخرى.",
      // );
    } finally {
      isReportSending2.value = false;
    }
  }

  Future<void> editAttendance() async {
    int successCount = 0;
    bool isConnected = await checkInternet();

    if (isConnected) {
      for (var teacherSession in editAttendances) {
        try {
          // الحصول على الحالة والملاحظات الجديدة أو الافتراضية
          String selectedState =
              teacherStates2[teacherSession.teacherId] ?? teacherSession.state;
          String notes =
              teacherNotes2[teacherSession.teacherId] ?? teacherSession.notes;

          // إرسال الطلب إلى الخادم
          var response = await attendanceData.editTeacherAttendanceData(
            teacherSession.id,
            teacherSession.teacherId,
            selectedState,
            myServices.sharedPreferences.getString("schoolId").toString(),
            dateControllerEdit.text,
            notes,
          );

          if (response is Map && response['status'] == 'success') {
            successCount++;
          } else {
            Get.snackbar(
              'خطأ',
              "فشل تعديل حالة المدرس ${teacherSession.teacherId}: ${response['message'] ?? 'سبب غير معروف'}",
              backgroundColor: Colors.red,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
            );
          }
        } catch (e) {
          print("Error updating teacher attendance: $e");
          Get.snackbar(
            'خطأ',
            "حدث خطأ أثناء تعديل المدرس ${teacherSession.teacherId}: $e",
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }
      }

      // إشعار بعد انتهاء الإرسال
      if (successCount > 0) {
        Get.snackbar(
          'نجاح',
          "تم تعديل حالة $successCount مدرس/مدرسة بنجاح.",
          backgroundColor: const Color.fromARGB(255, 57, 212, 62),
          colorText: Colors.white,
          duration: const Duration(milliseconds: 2000),
        );
      } else {
        Get.snackbar(
          'تنبيه',
          "لم يتم تعديل أي حالة.",
          backgroundColor: const Color.fromARGB(255, 248, 162, 3),
          colorText: Colors.white,
          duration: const Duration(milliseconds: 2000),
        );
      }
    } else {
      // تخزين التعديلات محليًا عند عدم وجود اتصال بالإنترنت
      await storeEditAttendanceLocally();
      Get.snackbar(
        'تنبيه',
        'تم تخزين التعديلات محليًا بسبب عدم توفر الإنترنت.',
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }

    // تحديث البيانات بعد التعديل
    await getTeachers();
    update();
  }

  Future<void> storeEditAttendanceLocally() async {
    try {
      Database? mydb = await sqlDB.db;
      await mydb!.transaction((txn) async {
        for (var teacherSession in editAttendances) {
          String selectedState =
              teacherStates2[teacherSession.teacherId] ?? teacherSession.state;
          String notes =
              teacherNotes2[teacherSession.teacherId] ?? teacherSession.notes;

          var attendanceData = {
            "state": selectedState,
            "notes": notes,
            "school_id": myServices.sharedPreferences.getString("schoolId"),
            "is_synced": 2,
          };

          int count = await txn.update(
            "teacher_attendance",
            attendanceData,
            where: "teacher_id = ? AND date_day = ?",
            whereArgs: [
              teacherSession.teacherId,
              dateControllerEdit.text,
            ],
          );

          if (count == 0) {
            attendanceData.addAll({
              "teacher_id": teacherSession.teacherId,
              "date_day": dateControllerEdit.text,
            });

            await txn.insert(
              "teacher_attendance",
              attendanceData,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            print("تم إدخال سجل الحضور للمدرس ${teacherSession.teacherId}");
          } else {
            print("تم تعديل سجل الحضور للمدرس ${teacherSession.teacherId}");
          }
        }
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  void clearControllers() {
    teacherStates.clear();
    teacherNotes.clear();

    dateController.clear();

    selectedTeachersReport.clear();
    selectedSession.value = '';

    update();
  }

  Future<void> selectDate(
      BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text =
          "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }

  String getStateName(String stateId) {
    final state = states.firstWhere((s) => s.id == stateId,
        orElse: () => StateAttendanceModel(id: '', state: 'غير محدد'));
    return state.state;
  }

  Future<void> selectMonth(
      BuildContext context, TextEditingController dateController) async {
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
      String formattedDate =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}";
      dateController.text = formattedDate;
    }
  }

  bool _fieldsAreValid2() {
    if (fromDateController.text.isEmpty || toDateController.text.isEmpty) {
      // _showErrorSnackbar("يرجى ملء جميع الحقول قبل إنشاء التقرير.");
      return false;
    }
    return true;
  }

  Future<void> getAttendanceBetweenDates(
      String teacherId, String fromDate, String toDate) async {
    var reports = await attendanceData.getTeacherAttendanceBetweenDates(
        teacherId, fromDate, toDate);
    attendanceReport2.assignAll(
        reports.map((data) => TeacherAttendanceModel.fromJson(data)).toList());

    update();
  }

  Future<void> generateMonthlyReportForTeachers() async {
    if (_fieldsAreValid2()) {
      try {
        reports.clear();

        for (var teacher in teachers) {
          var reportDetails =
              await attendanceData.getMonthlyTeacherAttendanceReport(
            teacher.id,
            fromDateController.text,
            toDateController.text,
          );
          if (reportDetails.isNotEmpty) {
            reports.add({
              "teacher_id": teacher.id,
              "teacher_name": teacher.name,
              "attendanceCount": reportDetails['attendanceCount'] ?? 0,
              "absenceCount": reportDetails['absenceCount'] ?? 0,
              "permissionCount": reportDetails['permissionCount'] ?? 0,
              "lateCount": reportDetails['lateCount'] ?? 0,
              "attendancePercentage": reportDetails['attendanceRate'] ?? "0",
            });
          }
        }

        update();
      } catch (e) {
        showErrorSnackbar("حدث خطأ أثناء معالجة البيانات: $e");
      }
    }
  }
}

// ignore: camel_case_types
void showErrorSnackbar(String message) {
  Get.snackbar(
    'خطأ',
    message,
    backgroundColor: Colors.red,
    colorText: Colors.white,
    duration: const Duration(seconds: 3),
  );
}
