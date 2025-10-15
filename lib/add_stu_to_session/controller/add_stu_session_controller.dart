import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/add_stu_to_session/data/model/data_view_model.dart';
import 'package:system_quran/add_stu_to_session/data/model/student_by_sessiom_model.dart';
import 'package:system_quran/core/function/set_today_date.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/session/data/model/session_model.dart';
import 'package:system_quran/student/data/model/student_model.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/checkinternet.dart';
import '../data/add_stu_session_data.dart';
import '../data/model/student_session_model.dart';

class StudentSessionController extends GetxController {
  final StudentSessionData studentSessionData;
  StudentSessionController(this.studentSessionData);
  StudentSessionModel? dataStudentSessionModel;
  var studentsSessions = <StudentSessionModel>[].obs;
  var searchController = TextEditingController();
  var allStudentsSessions = <ViewStudentSessionModel>[].obs;
  var filterStudentsSessions = <ViewStudentSessionModel>[].obs;
  var student = <StudentModel>[].obs;
  var sessions = <SessionModel>[].obs;
  StatusRequest statusRequest = StatusRequest.none;
  var selectedStudents = <StudentModel>[].obs;
  var filteredStudents = <ViewStudentSessionModel>[].obs;
  // var selectStudentMoving = false.obs;
  var selectedStudentsMoving = <StudentBySession>[].obs;
  void filterStudents(String query) {
    if (query.isEmpty) {
      filteredStudents.assignAll(allStudentsSessions);
    } else {
      filteredStudents.assignAll(
        allStudentsSessions.where((student) =>
            student.studentName.toLowerCase().contains(query.toLowerCase())),
      );
    }
  }

  bool isProcessing = false;
  var chosenStudents = <StudentModel>[].obs;
  var selectSession = "".obs;
  var selectOldSession = "".obs;
  var selectNewSession = "".obs;
  var formState = GlobalKey<FormState>();
  var studentIdController = TextEditingController();
  var sessionIdController = TextEditingController();
  var teacherNameController = TextEditingController();
  var notesController = TextEditingController();
  var dateController = TextEditingController();
  RxList<StudentBySession> studentsBySession = <StudentBySession>[].obs;
  RxList<StudentBySession> movingStudentsBySession = <StudentBySession>[].obs;
  StatusRequest statusRequest2 = StatusRequest.none;
  MyServices myServices = Get.find();

  void filterStudentsBySession(String sessionId) {
    filterStudentsSessions.value = allStudentsSessions
        .where((studentSession) => studentSession.sessionId == sessionId)
        .toList();

    // التحقق من أن القائمة ليست فارغة قبل الوصول إلى العنصر الأول
    if (filterStudentsSessions.isNotEmpty) {
      teacherNameController.text = filterStudentsSessions.first.teacherName;
    } else {
      // يمكنك تعيين قيمة افتراضية أو إظهار رسالة خطأ إذا كانت القائمة فارغة
      teacherNameController.text = ""; // أو أي قيمة افتراضية أخرى
      print("No students found for the given session ID.");
    }

    update();
  }

  final InternetChecker internetChecker = Get.find<InternetChecker>();

  @override
  void onInit() {
    dateController.text = setTodayDate();

    getStudentSessions();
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
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة اضافة الطلاب .");
      getStudentSessions();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة اضافة الطلاب .");
    }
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

  Future<void> getStudentSessions() async {
    var response = await studentSessionData.getStudentSessions();
    if (response is Map && response['status'] == 'success') {
      studentsSessions.assignAll(
        (response['data'] as List)
            .map((data) => StudentSessionModel.fromJson(data))
            .toList(),
      );
      sessions.assignAll((response['dataSession'] as List)
          .map((dataSess) => SessionModel.fromJson(dataSess))
          .toList());
      student.assignAll((response['dataStudent'] as List)
          .map((dataStu) => StudentModel.fromJson(dataStu))
          .toList());
      allStudentsSessions.assignAll((response['dataStudentAll'] as List)
          .map((dataStu) => ViewStudentSessionModel.fromJson(dataStu))
          .toList());
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل بيانات الطلاب.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    update();
  }

  void addSelectedStudent(StudentModel student) {
    selectedStudents.add(student);
  }

  // دالة لإضافة الطالب المحدد
  void addSelectedStudentMoving(StudentBySession student) {
    if (!selectedStudentsMoving.contains(student)) {
      selectedStudentsMoving.add(student);
    } else {
      selectedStudentsMoving.remove(student);
    }
    update();
  }

  void removeSelectedStudent(StudentModel student) {
    selectedStudents.remove(student);
  }

  void moveSelectedStudentsToChosen() {
    chosenStudents.addAll(selectedStudents);
    student.removeWhere((s) => selectedStudents.contains(s));
    selectedStudents.clear();
  }

  void moveAllStudentsToChosen() {
    chosenStudents.addAll(student);
    student.clear();
    selectedStudents.clear();
  }

  void moveSelectedStudentsBack() {
    student.addAll(selectedStudents);
    chosenStudents.removeWhere((s) => selectedStudents.contains(s));
    selectedStudents.clear();
  }

  void moveAllStudentsBack() {
    student.addAll(chosenStudents);
    chosenStudents.clear();
    selectedStudents.clear();
  }

  Future<void> addStudentSession() async {
    if (isProcessing) return; // 🚫 منع التكرار

    isProcessing = true; // 🔐 قفل الدالة مؤقتًا

    if (chosenStudents.isEmpty) {
      Get.snackbar('خطأ', "يرجى اختيار طلاب لإضافتهم إلى الحلقة.");
      isProcessing = false;
      return;
    }

    if (formState.currentState!.validate()) {
      for (var student in chosenStudents) {
        statusRequest = StatusRequest.loading;
        update();

        var response = await studentSessionData.postData(
          student.studentId,
          selectSession.value,
          myServices.sharedPreferences.getString("schoolId").toString(),
          dateController.text,
          notesController.text,
        );

        if (response is Map && response['status'] == 'success') {
          Get.snackbar(
              'نجاح', "تم إضافة ${student.studentName} إلى الحلقة بنجاح.");
        } else {
          Get.snackbar('خطأ',
              "خطأ في إضافة ${student.studentName} بسبب ${response["message"]}");
        }
      }
    } else {
      Get.snackbar(
        backgroundColor: Colors.red,
        'خطأ',
        "تأكد من أنك قمت بتعبئة الحقول المطلوبة",
      );
    }

    getStudentSessions();
    clearControllers();
    chosenStudents.clear();
    statusRequest = StatusRequest.success;
    update();

    isProcessing = false; // 🔓 فتح القفل بعد الانتهاء
  }

  void clearControllers() {
    studentIdController.clear();
    selectSession.value = "";
    notesController.clear();
    update();
  }

  void editDataStudentSession(StudentSessionModel studentSession) {
    dataStudentSessionModel = studentSession;
    studentIdController.text = studentSession.studentId;
    sessionIdController.text = studentSession.sessionId;
    notesController.text = studentSession.notes;
    update();
  }

  void deleteStudentSession(String studentSessionId) async {
    bool confirmDelete = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('تحذير'),
            content:
                const Text('هل أنت متأكد أنك تريد حذف هذا الطالب من الحلقة؟'),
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
      var response =
          await studentSessionData.deleteStudentSession(studentSessionId);
      if (response is Map && response['status'] == "success") {
        Get.snackbar('نجاح', "تم الحذف بنجاح");
        getStudentSessions();
      } else {
        Get.snackbar('خطأ', "خطأ في الحذف");
      }
    }
  }

  Future<void> fetchStudentsBySession(String sessionId) async {
    try {
      var response = await studentSessionData.getStudentBySessions(sessionId);
      if (response is Map<String, dynamic>) {
        List<StudentBySession> studentList = (response['dataStudent'] as List)
            .map((item) => StudentBySession.fromJson(item))
            .toList();

        // تحديث القائمة في الـ Controller
        studentsBySession.assignAll(studentList);
      } else {
        throw "Failed to fetch students";
      }
    } catch (e) {
      print("Error fetching students: $e");
      Get.snackbar('Error', 'Failed to fetch students: $e');
    }
  }

  void transferStudents() async {
    if (selectOldSession.value.isEmpty || selectNewSession.value.isEmpty) {
      Get.snackbar('خطأ', 'يرجى تحديد الحلقة الجديدة والحلقة القديمة');
      return;
    }
    if (selectOldSession.value == selectNewSession.value) {
      Get.snackbar(
          'خطأ', 'الحلقة الجديدة هي نفس الحلقة القديمة لا يمكن الانتقال');
      return;
    }

    if (selectedStudentsMoving.isEmpty) {
      Get.snackbar('خطأ', 'يرجى اختيار الطلاب للنقل');
      return;
    }

    // مثال:
    for (var studentOld in selectedStudentsMoving) {
      statusRequest2 = StatusRequest.loading;
      update();
      var res = await studentSessionData.editPostData(
          selectOldSession.value, selectNewSession.value, studentOld.studentId);
      if (res["status"] == "success") {
        Get.snackbar("نجاح", "تمت العملية  بنجاح");
      } else {
        Get.snackbar(res["status"], res["message"] ?? "");
      }
    }
    selectNewSession.value = "";
    selectedStudentsMoving.clear();
    fetchStudentsBySession(selectOldSession.value);
    statusRequest2 = StatusRequest.success;

    update();
  }
}
