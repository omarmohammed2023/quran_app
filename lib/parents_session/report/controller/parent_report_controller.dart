import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/function/set_today_date.dart';
import 'package:system_quran/core/service/services.dart';
import '../../../core/class/crud.dart';
import '../../../daily_report/data/model/daily_report.dart';
import '../../../daily_report/data/model/surahs.dart';
import '../../../daily_report/data/model/type_daily_report.dart';
import '../../../sqldata/function/fun_storage.dart';
import '../data/parent_report_data.dart';
import '../../../core/function/checkinternet.dart';

class ReportStudentToParentController extends GetxController {
  MyServices myServices = Get.find();
  final ParentStuReportsData parentStuReportsData;
  var isLoading = false.obs;
  var selectedStudent = ''.obs;
  var dateReportForController = TextEditingController();
  var dateReportToController = TextEditingController();
  var dailyReports = <DailyReportModel>[].obs;

  List<TypeDailyReportModel> reportType = [
    TypeDailyReportModel(id: "1", type: "حفظ"),
    TypeDailyReportModel(id: "2", type: "مراجعه"),
  ];

  ReportStudentToParentController()
      : parentStuReportsData = ParentStuReportsData(Crud());

  String getSurahNameById(String surahId) {
    return DataQuran.surahs
        .firstWhere((surah) => surah['id'].toString() == surahId,
            orElse: () => {'name': 'غير معروفة'})['name']
        .toString();
  }

  Map<String, dynamic> getSummary(List<dynamic> reports) {
    if (reports.isEmpty) {
      return {
        'memorization': {
          'startSurah': 'غير محدد',
          'startAyah': 'غير محدد',
          'endSurah': 'غير محدد',
          'endAyah': 'غير محدد',
        },
        'revision': {
          'startSurah': 'غير محدد',
          'startAyah': 'غير محدد',
          'endSurah': 'غير محدد',
          'endAyah': 'غير محدد',
        }
      };
    }

    // تصنيف التقارير حسب النوع
    final memorizationReports = reports
        .where((report) => report.type == '1') // نوع الحفظ
        .toList();
    final revisionReports = reports
        .where((report) => report.type == '2') // نوع المراجعة
        .toList();

    // ترتيب التقارير حسب التاريخ
    memorizationReports
        .sort((a, b) => a.date.compareTo(b.date)); // ترتيب الحفظ حسب التاريخ
    revisionReports
        .sort((a, b) => a.date.compareTo(b.date)); // ترتيب المراجعة حسب التاريخ

    return {
      'memorization': memorizationReports.isNotEmpty
          ? {
              'startSurah':
                  getSurahNameById(memorizationReports.first.startSurahId),
              'startAyah': memorizationReports.first.startAyah,
              'endSurah': getSurahNameById(memorizationReports.last.endSurahId),
              'endAyah': memorizationReports.last.endAyah,
            }
          : {
              'startSurah': 'غير محدد',
              'startAyah': 'غير محدد',
              'endSurah': 'غير محدد',
              'endAyah': 'غير محدد',
            },
      'revision': revisionReports.isNotEmpty
          ? {
              'startSurah':
                  getSurahNameById(revisionReports.first.startSurahId),
              'startAyah': revisionReports.first.startAyah,
              'endSurah': getSurahNameById(revisionReports.last.endSurahId),
              'endAyah': revisionReports.last.endAyah,
            }
          : {
              'startSurah': 'غير محدد',
              'startAyah': 'غير محدد',
              'endSurah': 'غير محدد',
              'endAyah': 'غير محدد',
            }
    };
  }

  // اختيار التاريخ
  Future<void> selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      controller.text =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> getReport() async {
    // var localDailyReport = await parentStuReportsData.getReportsFromLocal();
    // dailyReports.assignAll(
    //   localDailyReport.map((data) => ReportModel.fromJson(data)).toList(),
    // );

    // bool isConnected = await checkInternet();
    // if (isConnected) {
    //   await syncDataFromServer();
    // } else {
    //   Get.snackbar(
    //     "ملاحظة",
    //     "لا يوجد اتصال بالإنترنت، سيتم جلب البيانات من قاعدة البيانات المحلية.",
    //     snackPosition: SnackPosition.BOTTOM,
    //     backgroundColor: const Color.fromARGB(255, 240, 205, 100),
    //     colorText: Colors.white,
    //   );
    //   await getReportsBetweenDatesFromLocal();
    // }
  }

  Future<void> getReportsBetweenDatesFromLocal() async {
    if (selectedStudent.value.isEmpty) {
      Get.snackbar('تحذير', 'يرجى اختيار الطالب أولاً');
      return;
    }
    if (dateReportForController.text.isEmpty ||
        dateReportToController.text.isEmpty) {
      Get.snackbar('تحذير', 'يرجى تحديد الفترة الزمنية');
      return;
    }
  }

  Future<void> syncDataFromServer() async {
    isLoading.value = true;
    bool isConnected = await checkInternet();
    if (isConnected) {
      try {
        var response = await parentStuReportsData.getReportsFromServer(
          selectedStudent.value,
          dateReportForController.text,
          dateReportToController.text,
        );
        if (response is Map && response['status'] == 'success') {
          var dailyReport = response['dataReports'];
          if (dailyReport != null && dailyReport is List) {
            dailyReports.assignAll(
              dailyReport
                  .map((data) => DailyReportModel.fromJson(data))
                  .toList(),
            );
            await FunStorage().saveDataWithCheck(
              "daily_report",
              dailyReport.cast<Map<String, dynamic>>(),
              ["student_id", "date", "type"],
            );
          }
          Get.snackbar(
            "نجاح",
            "تم تحديث البيانات من الخادم.",
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            "خطأ",
            "لم يتم تحديث البيانات من الخادم.",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء مزامنة البيانات: $e",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      try {
        var reports =
            await parentStuReportsData.getReportsBetweenDatesFromLocal(
          selectedStudent.value,
          dateReportForController.text,
          dateReportToController.text,
        );
        dailyReports.assignAll(
          reports.map((report) => DailyReportModel.fromJson(report)).toList(),
        );
      } catch (e) {
        Get.snackbar(
          'خطأ',
          'حدث خطأ أثناء جلب التقارير من قاعدة البيانات المحلية: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
    isLoading.value = false;
  }

  @override
  void onClose() {
    dateReportForController.dispose();
    dateReportToController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    getReport();
    dateReportToController.text = setTodayDate();
    super.onInit();
  }
}
