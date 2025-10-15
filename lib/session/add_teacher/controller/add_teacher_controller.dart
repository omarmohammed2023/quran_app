import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../core/class/statusrequest.dart';
import '../../../core/function/checkinternet.dart';
import '../../../techer/data/model/teacher_model.dart';
import '../../data/model/session_model.dart';
import '../data/add_teacher_data.dart';
import '../data/model/add_teacher_model.dart';

class SessionTeacherController extends GetxController {
  final SessionTeacherData sessionTeacherData;
  SessionTeacherController(this.sessionTeacherData);

  List<SessionTeacherModel> sessionsTeachers = <SessionTeacherModel>[].obs;
  RxList<TeacherModel> teachers = <TeacherModel>[].obs;
  RxList<SessionModel> sessions = <SessionModel>[].obs;
  RxString selectTeacher = ''.obs;
  RxString selectSession = ''.obs;
  var formState = GlobalKey<FormState>();
  StatusRequest statusRequest = StatusRequest.none;
  var dateController = TextEditingController();
  MyServices myServices = Get.find();

  final InternetChecker internetChecker = Get.find<InternetChecker>();

  @override
  void onInit() {
    getSessionTeachers();
    internetChecker.registerCallback(_handleInternetChange);
    super.onInit();
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة اضافة المدرسين .");
      getSessionTeachers();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة اضافة المدرسين .");
    }
  }

  Future<void> getSessionTeachers() async {
    var schoolId =
        myServices.sharedPreferences.getString("schoolId").toString();
    var response = await sessionTeacherData.getSessionTeachers(schoolId);

    if (response is Map && response['status'] == 'success') {
      teachers.value = (response['dataTeacher'] as List)
          .map((data) => TeacherModel.fromJson(data))
          .toList();

      // تعيين بيانات الحلقات
      sessions.value = (response['dataSession'] as List)
          .map((data) => SessionModel.fromJson(data))
          .toList();

      sessionsTeachers.assignAll((response['data'] as List)
          .map((data) => SessionTeacherModel.fromJson(data))
          .toList());
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل بيانات المدرسين.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    update();
  }

  Future<void> addSessionTeacher() async {
    try {
      if (formState.currentState!.validate()) {
        if (selectSession.value.isEmpty || selectTeacher.value.isEmpty) {
          Get.snackbar('خطأ', 'الرجاء تحديد المدرس والجلسة.');
          return;
        }
        bool hasPreviousSession = sessionsTeachers
            .any((teacher) => teacher.teacherId == selectTeacher.value);
        if (hasPreviousSession) {
          bool? shouldAdd = await showDialog<bool>(
            context: Get.context!,
            builder: (context) {
              return AlertDialog(
                title: const Text('تحذير'),
                content: const Text(
                    'هذا الأستاذ لديه حلقة سابقة. هل تريد إضافة حلقة إضافية له؟'),
                actions: [
                  TextButton(
                    child: const Text('لا'),
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                  ),
                  TextButton(
                    child: const Text('نعم'),
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                  ),
                ],
              );
            },
          );
          if (shouldAdd != true) {
            return;
          }
        }
        print('Session ID: ${selectSession.value}');
        print('Teacher ID: ${selectTeacher.value}');
        print('Date: ${dateController.text}');
        statusRequest = StatusRequest.loading;
        update();
        var response = await sessionTeacherData.postData(
          selectSession.value,
          selectTeacher.value,
          dateController.text,
          myServices.sharedPreferences.getString("schoolId").toString(),
        );

        if (response is Map && response['status'] == 'success') {
          await getSessionTeachers();
          Get.snackbar('نجاح', "تم إضافة المدرس للحلقة");
          clearControllers();
        } else {
          Get.snackbar('خطأ', response['message']);
          statusRequest = StatusRequest.failure;
        }
      }
      update();
    } catch (e) {
      print("+++++++$e");
    }
  }

  Future<void> deleteSessionTeacher(String sessionTeacherId) async {
    var response =
        await sessionTeacherData.deleteSessionTeacher(sessionTeacherId);
    if (response is Map && response['status'] == "success") {
      Get.snackbar('نجاح', "تم حذف المدرس من الحلقة بنجاح");
      getSessionTeachers();
    } else {
      Get.snackbar('خطأ', response['message']);
    }
  }

  void clearControllers() {
    selectSession.value = "";
    selectTeacher.value = '';
    dateController.clear();
    update();
  }

  Future<void> selectDate(
      BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text =
          "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }
}
