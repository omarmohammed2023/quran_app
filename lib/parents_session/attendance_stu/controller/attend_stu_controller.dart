import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/student/data/model/student_model.dart';
import '../../../attendance/data/model/attendance_model.dart';
import '../../../attendance/data/model/state_attendance.dart';
import '../../../core/class/crud.dart';
import '../../../core/function/checkinternet.dart';
import '../../../core/function/set_today_date.dart';
import '../../../sqldata/data/sqlift.dart';
import '../../../sqldata/function/fun_storage.dart';
import '../data/attend_stu_data.dart';

class ParentReportAttendanceController extends GetxController {
  MyServices myServices = Get.find();
  final ParentStuData attendanceData;
  final SqlDB sqlDB = SqlDB();

  ParentReportAttendanceController()
      : attendanceData = ParentStuData(Get.put(Crud()));

  var attendanceReport = <AttendanceModel>[].obs;
  var children = <StudentModel>[].obs;
  var attendances = <AttendanceModel>[].obs;

  var fromDateController = TextEditingController();
  var toDateController = TextEditingController();
  RxString selectedStudent = "".obs;

  List<StateAttendanceModel> states = [
    StateAttendanceModel(id: "1", state: "حاضر"),
    StateAttendanceModel(id: "2", state: "غائب"),
    StateAttendanceModel(id: "3", state: "متأخر"),
    StateAttendanceModel(id: "4", state: "مستأذن")
  ];

  String getStateName(String stateId) {
    final state = states.firstWhere((s) => s.id == stateId,
        orElse: () => StateAttendanceModel(id: '', state: 'غير محدد'));
    return state.state;
  }

  Future<void> getAttendances() async {
    bool isConnected = await checkInternet();
    if (isConnected) {
      await fetchAttendanceFromServer();
    } else {
      await fetchAttendanceFromLocal();
    }
    update();
  }

  RxBool isLoading = false.obs;
  Future<void> fetchAttendanceFromServer() async {
    isLoading.value = true;
    var response = await attendanceData.getAttendanceForParent();
    if (response is Map && response['status'] == 'success') {
      var attendancesData =
          response['dataAttendance'] as List; // تحويل البيانات إلى List
      attendances.assignAll(
        attendancesData.map((data) => AttendanceModel.fromJson(data)).toList(),
      );

      FunStorage funStorage = FunStorage();
      await funStorage.saveDataWithCheck(
        "attendance",
        attendancesData.cast(),
        ["session_id", "student_id", "date_day"],
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل بيانات الحضور من السيرفر.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      await fetchAttendanceFromLocal();
    }
    isLoading.value = false;
  }
// Future<void> fetchAttendanceFromServer() async {
//   var response = await attendanceData.getAttendanceForParent();
//   if (response is Map && response['status'] == 'success') {
//     var attendancesData = response['dataAttendance'] as List; // تحويل البيانات إلى List
//     attendances.assignAll(
//       attendancesData.map((data) => AttendanceModel.fromJson(data)).toList(),
//     );
//   } else {
//     Get.snackbar(
//       "خطأ",
//       "لم يتم تحميل بيانات الطلاب من السيرفر.",
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: Colors.red,
//       colorText: Colors.white,
//     );
//   }
// }

  Future<void> fetchAttendanceFromLocal() async {
    var localData = await attendanceData.getAttendanceFromLocal();
    if (localData.isNotEmpty) {
      attendances.assignAll(
          localData.map((data) => AttendanceModel.fromJson(data)).toList());
      Get.snackbar(
        "ملاحظة",
        "تم تحميل بيانات الحضور من التخزين المحلي.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color.fromARGB(255, 240, 205, 100),
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        "تنبيه",
        "لا توجد بيانات حضور متاحة محليًا.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  Future<void> getAttendanceReportStudent(
      String studentId, String fromDate, String toDate) async {
    bool isConnected = await checkInternet();
    isLoading.value = true;
    if (isConnected) {
      await fetchAttendanceReportFromServer(studentId, fromDate, toDate);
    } else {
      await fetchAttendanceReportFromLocal(studentId, fromDate, toDate);
    }
    isLoading.value = false;
    update();
  }

  Future<void> fetchAttendanceReportFromServer(
      String studentId, String fromDate, String toDate) async {
    var response = await attendanceData.getAttendanceForParent();
    if (response is Map && response['status'] == 'success') {
      var attendancesData =
          response['dataAttendance'].cast<Map<String, dynamic>>();
      var filteredData = attendancesData
          .where((data) =>
              data['student_id'] == studentId &&
              data['date_day'].compareTo(fromDate) >= 0 &&
              data['date_day'].compareTo(toDate) <= 0)
          .toList();
      if (filteredData.isNotEmpty) {
        attendanceReport.assignAll(filteredData
            .map((data) => AttendanceModel.fromJson(data))
            .toList());
        FunStorage funStorage = FunStorage();
        await funStorage.saveDataWithCheck("attendance", filteredData,
            ["session_id", "student_id", "date_day"]);
      } else {
        await fetchAttendanceReportFromLocal(studentId, fromDate, toDate);
      }
    } else {
      await fetchAttendanceReportFromLocal(studentId, fromDate, toDate);
    }
  }

  Future<void> fetchAttendanceReportFromLocal(
      String studentId, String fromDate, String toDate) async {
    try {
      var localData = await sqlDB.readData(
          "SELECT * FROM attendance WHERE student_id = '$studentId' AND date_day BETWEEN '$fromDate' AND '$toDate' ORDER BY date_day DESC");
      if (localData.isNotEmpty) {
        attendanceReport.assignAll(
            localData.map((data) => AttendanceModel.fromJson(data)).toList());
        Get.snackbar(
          "نجاح",
          "تم تحميل تقرير الحضور من البيانات المحلية.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "ملاحظة",
          "لا توجد بيانات حضور متاحة بين التاريخين المحددين.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء جلب البيانات: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onInit() {
    super.onInit();
    getAttendances();
    toDateController.text = setTodayDate();
  }

  @override
  void onClose() {
    fromDateController.dispose();
    toDateController.dispose();
    super.onClose();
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
