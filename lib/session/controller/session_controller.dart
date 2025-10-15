import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/class/statusrequest.dart';

import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/session/data/model/session_time.dart';
import 'package:system_quran/session/data/model/type_cat_student.dart';
import 'package:system_quran/session/data/model/type_session.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

import '../../core/function/checkinternet.dart';
import '../../sqldata/function/fun_storage.dart';
import '../data/model/session_model.dart';
import '../data/session_data.dart';

class SessionController extends GetxController {
  final SessionData sessionData;
  SessionController(this.sessionData);
  SessionModel? dataSessionModel;
  List<TypeSessionModel> typeSession = [
    TypeSessionModel(id: "1", name: "بنين"),
    TypeSessionModel(id: "2", name: "بنات")
  ];
  RxString selectedTypeSession = "".obs;

  List<TypeCatStudentModel> typeCatStudent = [
    TypeCatStudentModel(id: "1", name: "صغار"),
    TypeCatStudentModel(id: "2", name: "اعدادية متوسط"),
    TypeCatStudentModel(id: "3", name: "ثانوية"),
    TypeCatStudentModel(id: "4", name: "كبار"),
    TypeCatStudentModel(id: "5", name: "شباب"),
    TypeCatStudentModel(id: "6", name: "تلقين"),
    TypeCatStudentModel(id: "7", name: "أجازة"),
    TypeCatStudentModel(id: "8", name: "أستقبال"),
    TypeCatStudentModel(id: "9", name: "غير"),
  ];
  RxString selectedTypeCatStudent = "".obs;
  List<SessionTimeModel> sessionTime = [
    SessionTimeModel(id: "1", name: "صباحية"),
    SessionTimeModel(id: "2", name: "بعد العصر"),
    SessionTimeModel(id: "3", name: "ظهرية"),
    SessionTimeModel(id: "4", name: "فجرية"),
    SessionTimeModel(id: "5", name: "بين مغرب وعشاء"),
    SessionTimeModel(id: "6", name: "غير"),
  ];
  RxString selectedSessionTime = "".obs;
  RxString btnName = "أضافة".obs;
  var sessions = <SessionModel>[].obs;
  var formState = GlobalKey<FormState>();
  var sessionNameController = TextEditingController();
  var sessionDataCreateController = TextEditingController();
  var sessionLocationController = TextEditingController();
  var sessionDataStudyController = TextEditingController();
  var sessionTypeController = TextEditingController();
  var sessionNoteController = TextEditingController();
  MyServices myServices = Get.find();
  StatusRequest statusRequest = StatusRequest.success;
  SqlDB sqlDB = SqlDB();
  InternetChecker internetChecker = Get.find<InternetChecker>();

  @override
  void onInit() {
    Future.delayed(Duration(milliseconds: 500));
    super.onInit();
    internetChecker.registerCallback(_handleInternetChange);
    getSessions();
  }

  void _handleInternetChange(bool isConnected) async {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة الحلقات .");
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة الحلقات.");
    }
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  Future<void> selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      controller.text = "${pickedDate.toLocal()}".split(' ')[0];
    }
  }

  addOrEdit() {
    if (dataSessionModel != null) {
      editSession();
      btnName.value = "أضافة";
    } else {
      addSession();
    }
  }

  Future<void> getSessions() async {
    var localSessions = await sessionData.getSessionsFromLocal();
    sessions.assignAll(
      localSessions.map((data) => SessionModel.fromJson(data)).toList(),
    );

    bool isConnected = await checkInternet();
    if (isConnected) {
      var response = await sessionData.getSessions();

      if (response is Map && response['status'] == 'success') {
        var data = response['data'];

        if (data is List) {
          try {
            var sessionData = data.cast<Map<String, dynamic>>();
            sessions.assignAll(
              sessionData.map((data) => SessionModel.fromJson(data)).toList(),
            );
            await FunStorage().saveDataWithCheck(
              "session_create",
              sessionData.cast<Map<String, dynamic>>(),
              ["session_id"],
            );
            // await _saveSessionsLocally(sessionData);
          } catch (e) {
            print('Error processing session data: $e');
            Get.snackbar(
              "خطأ",
              "حدث خطأ أثناء معالجة البيانات.",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          print('Expected data to be a List, but got: ${data.runtimeType}');
          Get.snackbar(
            "خطأ",
            "تنسيق البيانات غير صحيح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          "خطأ",
          "لم يتم تحميل الحلقات قم بأضافة حلقة جديدة .",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // Get.snackbar(
      //   "خطأ",
      //   "لا يوجد اتصال بالإنترنت.",
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
    }

    update();
  }

  Future<void> _saveSessionsLocally(List<Map<String, dynamic>> sessionData) async {
    Database? mydb = await sqlDB.db;
    await mydb!.transaction((txn) async {
      await txn.delete("session_create");
      for (var session in sessionData) {
        await txn.insert("session_create", session);
      }
    });
  }

  Future<void> addSession() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      bool isConnected = await checkInternet();
      if (isConnected) {
        var response = await sessionData.postData(
          sessionNameController.text,
          sessionDataCreateController.text,
          sessionLocationController.text,
          selectedSessionTime.value,
          selectedTypeSession.value,
          selectedTypeCatStudent.value,
          sessionNoteController.text,
          myServices.sharedPreferences.getString("schoolId").toString(),
        );

        if (response is Map && response['status'] == 'success') {
          Get.snackbar('نجاح', "تم أضافة حلقة جديدة");
          clearControllers();
          getSessions();
        } else {
          Get.snackbar('خطأ', "$response", backgroundColor: Colors.amber, duration: const Duration(seconds: 4));
        }
      } else {
        await _storeSessionLocally();
      }
      statusRequest = StatusRequest.success;
      update();
    } else {
      Get.snackbar('خطأ', "تأكد من أنك قمت بتعبئة الحقول المطلوبة");
    }
  }

  Future<void> _storeSessionLocally() async {
    Database? mydb = await sqlDB.db;

    var existingSession = await mydb!.query(
      "session_create",
      where: "session_name = ? AND school_id = ?",
      whereArgs: [
        sessionNameController.text,
        myServices.sharedPreferences.getString("schoolId").toString(),
      ],
    );

    if (existingSession.isNotEmpty) {
      Get.snackbar('خطأ', "الحلقة موجودة مسبقًا.");
      return;
    } else {
      var sessionData = {
        "session_name": sessionNameController.text,
        "session_data_create": sessionDataCreateController.text,
        "session_location": sessionLocationController.text,
        "session_data_study": selectedSessionTime.value,
        "session_type": selectedTypeSession.value,
        "session_type_cat": selectedTypeCatStudent.value,
        "session_note": sessionNoteController.text,
        "school_id": myServices.sharedPreferences.getString("schoolId").toString(),
      };

      await mydb.insert("session_create", sessionData);
      Get.snackbar('نجاح', "تم تخزين الحلقة محليًا");
      clearControllers();
      getSessions();
    }
  }

  Future<void> _sendStoredSessions() async {
    Database? mydb = await sqlDB.db;
    List<Map<String, dynamic>> storedSessions = await mydb!.query("session_create");

    for (var session in storedSessions) {
      try {
        var response = await sessionData.postData(
          session['session_name'],
          session['session_data_create'],
          session['session_location'],
          session['session_data_study'],
          session['session_type'],
          session['session_type_cat'],
          session['session_note'],
          session['school_id'].toString(),
        );

        if (response is Map && response['status'] == 'success') {
          await mydb.delete("session_create", where: "session_id = ?", whereArgs: [session['id']]);
        }
      } catch (e) {
        print('Error sending session: $e');
        Get.snackbar('خطأ', "فشل في إرسال الحلقة: $e");
      }
    }

    Get.snackbar(
      'نجاح',
      'تم تحديث البيانات بنجاح',
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.BOTTOM,
    );

    await getSessions();
  }

  Future<void> editSession() async {
    if (internetChecker.isConnected.value == true) {
      var response = await sessionData.editPostData(
          dataSessionModel!.sessionId,
          sessionNameController.text,
          sessionDataCreateController.text,
          sessionLocationController.text,
          selectedSessionTime.value,
          selectedTypeSession.value,
          selectedTypeCatStudent.value,
          sessionNoteController.text,
          myServices.sharedPreferences.getString("schoolId").toString());
      if (response is Map && response['status'] == 'success') {
        getSessions();
        Get.snackbar('نجاح', "تم تعديل بيانات حلقة ");

        getSessions();
      } else {
        Get.snackbar('خطأ', "ُError $response");
      }
    } else {
      Get.snackbar('خطأ', "يجب الاتصال بالإنترنت لإجراء عملية التعديل.");
    }
    clearControllers();
  }

  void clearControllers() {
    dataSessionModel = null;
    sessionNameController.clear();
    sessionDataCreateController.clear();
    sessionLocationController.clear();
    selectedSessionTime.value = "";
    selectedTypeSession.value = "";

    selectedTypeCatStudent.value = "";
    sessionNoteController.clear();
    update();
  }

  void editDataSession(SessionModel session) {
    dataSessionModel = session;
    sessionNameController.text = session.sessionName;
    sessionDataCreateController.text = session.sessionDataCreate;
    selectedSessionTime.value = session.sessionDataStudy == "0" ? "" : session.sessionDataStudy;
    sessionLocationController.text = session.sessionLocation;
    selectedTypeSession.value = (session.sessionType == "0") ? "" : session.sessionType;
    selectedTypeCatStudent.value = (session.sessionTypeCat == "0") ? "" : session.sessionTypeCat;
    sessionTypeController.text = session.sessionType == "0" ? "" : session.sessionType;
    sessionNoteController.text = session.sessionNote ?? '';
    btnName.value = "تعديل";
    update();
  }

  void deleteSession(String sessionId) async {
    if (internetChecker.isConnected.value) {
      bool confirmDelete = await Get.dialog<bool>(
            AlertDialog(
              title: const Text('تحذير'),
              content:
                  const Text('في حالة الاستمرار في حذف الحلقة، فسيتم إلغاء الارتباط مع المدرس. هل تريد الاستمرار؟'),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('إلغاء'),
                ),
                TextButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('استمرار'),
                ),
              ],
            ),
          ) ??
          false;
      if (confirmDelete) {
        var response = await sessionData.deleteSession(sessionId);
        if (response is Map && response['status'] == "success") {
          Get.snackbar('نجاح', "تم الحذف بنجاح", backgroundColor: Colors.green);

          Database? mydb = await sqlDB.db;
          await mydb!.delete("session_create");
          getSessions();
        } else {
          Get.snackbar('خطأ', "خطأ في الحذف", backgroundColor: Colors.red);
        }
      }
    } else {
      Get.snackbar('خطأ', "يجب توفر الاتصال بالإنترنت لحذف الحلقة.");
    }
  }
}
