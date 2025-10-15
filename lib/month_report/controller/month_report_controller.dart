import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart' as op;
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:quran/quran.dart' as quran;

import 'package:system_quran/add_stu_to_session/data/model/data_view_model.dart';
import 'package:system_quran/attendance/controller/attendance_controller.dart';
import 'package:system_quran/attendance/data/attendance_data.dart';
import 'package:system_quran/attendance/data/model/attendance_model.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/session/data/model/session_model.dart';
import 'package:system_quran/student/data/model/student_model.dart';
import '../../attendance/data/model/state_attendance.dart';
import '../../core/function/check_subscription_status.dart';
import '../../core/function/checkinternet.dart';
import '../../core/service/image_storage_service.dart';
import '../../daily_report/controller/dailt_report_controller.dart';
import '../../daily_report/data/daily_report_data.dart';
import '../../daily_report/data/model/daily_report.dart';
import '../../daily_report/data/model/evaluation.dart';
import '../../daily_report/data/model/surahs.dart';
import '../../daily_report/data/model/type_daily_report.dart';
import '../../daily_report/sum_count_page.dart';
import '../../homePage/controller/homepage_controller.dart';
import '../../linkapi.dart';
import '../../sqldata/function/fun_storage.dart';
import '../data/model/monthly_report_model.dart';
import '../data/month_report_data.dart';

class MonthlyReportController extends GetxController {
  var sessions = <SessionModel>[].obs;
  var students = <StudentModel>[].obs;
  var attendanceReport = <AttendanceModel>[].obs;
  var selectedReportType = "all".obs;
  var allStudentsSession = <ViewStudentSessionModel>[].obs;
  var reportsDaily = <DailyReportModel>[].obs;
  var monthlyReportModel = <MonthlyReportModel>[].obs;
  final MonthReportData monthReportData;
  var reports = <Map<String, dynamic>>[].obs;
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

  MonthlyReportController(this.monthReportData);

  final InternetChecker internetChecker = InternetChecker();
  List<Map<String, dynamic>> memorizationAndReviewReports = [];
  // المتغيرات للتحكم في واجهة المستخدم
  var selectedSession = ''.obs;
  var dateFromController = TextEditingController();
  var dateToController = TextEditingController();
  var attendanceSelectedSession = ''.obs;
  var attendanceFromController = TextEditingController();
  var attendanceToController = TextEditingController();
  MyServices myServices = Get.find();
  List<TypeDailyReportModel> reportType = [
    TypeDailyReportModel(id: "1", type: "حفظ"),
    TypeDailyReportModel(id: "2", type: "مراجعه"),
  ];

  String reportTypePDF = "الدوري";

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
    // getDataFromServer();
    await _loadLocalData();
    await StudentAttendanceController(AttendanceData(Crud())).sendStoredAttendance();
    await StudentAttendanceController(AttendanceData(Crud())).getAttendance();
    await StudentDailyReportController(ReportData(Crud())).sendStoredReports();
    await StudentDailyReportController(ReportData(Crud())).getStudents();
  }

  RxBool isLoading = false.obs;
  RxBool isLoadingView = false.obs;
  Future<void> exportReportToPdf() async {
    if (memorizationAndReviewReports.isEmpty) {
      if (!Get.isSnackbarOpen) {
        _showSnackbar(
          "ملاحظة",
          "التقرير لا يزال خاليًا، قم باستخراج التقرير أولاً.",
          const Color.fromARGB(255, 240, 205, 100),
        );
      }
      return;
    }

    // تفعيل حالة التحميل
    isLoading.value = true;
    update();

    try {
      final pdf = pw.Document();

      // تحميل الخط العربي
      final arabicFont = pw.Font.ttf(
        await rootBundle.load("assets/fonts/Cairo/Cairo-Regular.ttf"),
      );
      final arabicFont2 = pw.Font.ttf(
        await rootBundle.load("assets/fonts/Amiri/Amiri-Bold.ttf"),
      );

      // تحميل صورة المدرسة - الكود المصحح هنا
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

      // تحميل صورة افتراضية إذا لم يتم تحميل الصورة
      imageBytes ??= (await rootBundle.load("assets/images/logo.png")).buffer.asUint8List();

      final imageProvider = pw.MemoryImage(imageBytes);

      // إضافة صفحات التقرير
      pdf.addPage(
        pw.MultiPage(
          theme: pw.ThemeData.withFont(base: arabicFont),
          textDirection: pw.TextDirection.rtl,
          margin: const pw.EdgeInsets.all(30),
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => [
            _buildCoverPage1(arabicFont2, imageProvider, 'التقرير $reportTypePDF للحفظ والمراجعة'),
            pw.SizedBox(height: 5),
            _buildReportTable(arabicFont),
            pw.SizedBox(height: 10),
            _buildSignaturesSection(arabicFont),
          ],
        ),
      );

      // حفظ الملف في التخزين المؤقت
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/التقرير $reportTypePDF.pdf");
      await file.writeAsBytes(await pdf.save());

      // عرض رسالة نجاح
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "نجاح",
          "تم تصدير التقرير إلى PDF بنجاح.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      // فتح الملف
      final result = await op.OpenFile.open(file.path);

      // التحقق من نجاح فتح الملف
      if (result.type != op.ResultType.done) {
        if (!Get.isSnackbarOpen) {
          Get.snackbar(
            "خطأ",
            "تعذر فتح الملف: ${result.message}",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print("حدث خطأ أثناء تصدير التقرير: $e");
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء تصدير التقرير.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
      update();
    }
  }

  pw.Widget _buildCoverPage2(pw.Font arabicFont, pw.MemoryImage imageProvider, String nameRep) {
    final schoolName = myServices.sharedPreferences.getString("schoolNameAr") ?? "اسم المدرسة غير محدد";
    final schoolAddress = myServices.sharedPreferences.getString("schoolAddress") ?? "العنوان غير محدد";

    return pw.Center(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.blue800, width: 2),
          borderRadius: pw.BorderRadius.circular(15),
        ),
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // ✅ صف يحتوي على المحتوى
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // ✅ معلومات المدرسة على اليمين (تم توسيعها لتحقيق التوازن)
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.SizedBox(height: 10),
                      pw.Container(
                        width: 140,
                        child: pw.Text(
                          schoolName,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(font: arabicFont),
                        ),
                      ),
                      pw.Container(
                        width: 140,
                        child: pw.Text(
                          schoolAddress,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(font: arabicFont),
                        ),
                      ),
                    ],
                  ),
                ),

                // ✅ صورة الشعار في المنتصف (محاطة بمساحة متساوية من الجانبين)
                pw.Container(
                  margin: const pw.EdgeInsets.symmetric(horizontal: 15),
                  child: pw.Image(imageProvider, width: 120, height: 100),
                ),

                // ✅ معلومات الحلقة على اليسار (تم توسيعها لتحقيق التوازن)
                pw.Expanded(
                    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
                  _buildSmallText(
                    'الحلقة : ',
                    sessions.firstWhere((test) => test.sessionId == attendanceSelectedSession.value).sessionName,
                    arabicFont,
                    PdfColors.black,
                  ),
                  _buildSmallText(
                    'التاريخ : ',
                    '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
                    arabicFont,
                    PdfColors.black,
                  ),
                ])),
              ],
            ),

            // ✅ العنوان الرئيسي
            pw.Text(
              nameRep,
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red800,
                font: arabicFont,
              ),
            ),

            // ✅ الفترة الزمنية
            pw.Text(
              'الفترة: ${attendanceFromController.text} - ${attendanceToController.text}',
              style: pw.TextStyle(fontSize: 14, font: arabicFont, color: PdfColors.black),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildCoverPage1(pw.Font arabicFont, pw.MemoryImage imageProvider, String nameRep) {
    final schoolName = myServices.sharedPreferences.getString("schoolNameAr") ?? "اسم المدرسة غير محدد";
    final schoolAddress = myServices.sharedPreferences.getString("schoolAddress") ?? "العنوان غير محدد";

    return pw.Center(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.blue800, width: 2),
          borderRadius: pw.BorderRadius.circular(15),
        ),
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // ✅ صف يحتوي على المحتوى
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // ✅ معلومات المدرسة على اليمين (تم توسيعها لتحقيق التوازن)
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.SizedBox(height: 10),
                      pw.Container(
                        width: 140,
                        child: pw.Text(
                          schoolName,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(font: arabicFont),
                        ),
                      ),
                      pw.Container(
                        width: 140,
                        child: pw.Text(
                          schoolAddress,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(font: arabicFont),
                        ),
                      ),
                    ],
                  ),
                ),

                // ✅ صورة الشعار في المنتصف (محاطة بمساحة متساوية من الجانبين)
                pw.Container(
                  margin: const pw.EdgeInsets.symmetric(horizontal: 15),
                  child: pw.Image(imageProvider, width: 120, height: 100),
                ),

                // ✅ معلومات الحلقة على اليسار (تم توسيعها لتحقيق التوازن)
                pw.Expanded(
                    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
                  _buildSmallText(
                    'الحلقة : ',
                    sessions.firstWhere((test) => test.sessionId == selectedSession.value).sessionName,
                    arabicFont,
                    PdfColors.black,
                  ),
                  _buildSmallText(
                    'التاريخ : ',
                    '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
                    arabicFont,
                    PdfColors.black,
                  ),
                ])),
              ],
            ),

            // ✅ العنوان الرئيسي
            pw.Text(
              nameRep,
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red800,
                font: arabicFont,
              ),
            ),

            // ✅ الفترة الزمنية
            pw.Text(
              'الفترة: ${dateFromController.text} - ${dateToController.text}',
              style: pw.TextStyle(fontSize: 14, font: arabicFont, color: PdfColors.black),
            ),
          ],
        ),
      ),
    );
  }

// ✅ دالة مساعدة لإنشاء نصوص بحجم أصغر
  pw.Widget _buildSmallText(String label, String value, pw.Font arabicFont, PdfColor color) {
    return pw.RichText(
      textAlign: pw.TextAlign.center,
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: label,
            style: pw.TextStyle(fontSize: 14, font: arabicFont, color: PdfColors.red),
          ),
          pw.TextSpan(
            text: value,
            style: pw.TextStyle(fontSize: 14, font: arabicFont, color: color),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSignaturesSection(pw.Font arabicFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              'توقيع المدير',
              style: pw.TextStyle(fontSize: 14, font: arabicFont),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              'توقيع المدرس',
              style: pw.TextStyle(fontSize: 14, font: arabicFont),
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildReportTable(pw.Font arabicFont) {
    final headerStyle = pw.TextStyle(
      fontSize: 11,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.black,
      font: arabicFont,
    );

    final normalStyle = pw.TextStyle(fontSize: 11, font: arabicFont);
    final redStyle = pw.TextStyle(fontSize: 11, font: arabicFont, color: PdfColors.red);

    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.blue800,
        width: 1,
      ),
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        // صف العناوين
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.orange300),
          children: [
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الإستأذان', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الغياب', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('المراجعة(إلى)', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('المراجعة(من)', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الحفظ(إلى)', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الحفظ(من)', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('الاسم', style: headerStyle)),
            pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('#', style: headerStyle)),
          ],
        ),

        // الصفوف الخاصة بالبيانات
        ...List.generate(memorizationAndReviewReports.length, (index) {
          final report = memorizationAndReviewReports[index];

          return pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(
                  textAlign: pw.TextAlign.center,
                  (report['permissionCount'] != null) ? '${report['permissionCount']}' : '0',
                  style: (report['permissionCount'] != null) ? normalStyle : redStyle,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(
                  textAlign: pw.TextAlign.center,
                  (report['absenceCount'] != null) ? '${report['absenceCount']}' : '0',
                  style: (report['absenceCount'] != null) ? normalStyle : redStyle,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(
                  (report['lastReview']?.isNotEmpty ?? false) && report['lastReview'][0]['end_surah_id'] != null
                      ? '${getSurahName(report['lastReview'][0]['end_surah_id'].toString())} - ${report['lastReview'][0]['end_ayah']}'
                      : 'لا يوجد',
                  style: (report['lastReview']?.isNotEmpty ?? false) ? normalStyle : redStyle,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(
                  (report['firstReview']?.isNotEmpty ?? false) && report['firstReview'][0]['start_surah_id'] != null
                      ? '${getSurahName(report['firstReview'][0]['start_surah_id'].toString())} - ${report['firstReview'][0]['start_ayah']}'
                      : 'لا يوجد',
                  style: (report['firstReview']?.isNotEmpty ?? false) ? normalStyle : redStyle,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(
                  (report['lastRecitation']?.isNotEmpty ?? false) && report['lastRecitation'][0]['end_surah_id'] != null
                      ? '${getSurahName(report['lastRecitation'][0]['end_surah_id'].toString())} - ${report['lastRecitation'][0]['end_ayah']}'
                      : 'لا يوجد',
                  style: (report['lastRecitation']?.isNotEmpty ?? false) ? normalStyle : redStyle,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(
                  (report['firstRecitation']?.isNotEmpty ?? false) &&
                          report['firstRecitation'][0]['start_surah_id'] != null
                      ? '${getSurahName(report['firstRecitation'][0]['start_surah_id'].toString())} - ${report['firstRecitation'][0]['start_ayah']}'
                      : 'لا يوجد',
                  style: (report['firstRecitation']?.isNotEmpty ?? false) ? normalStyle : redStyle,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(report['student_name'] ?? 'غير معروف', style: normalStyle),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: pw.Text(textAlign: pw.TextAlign.center, '${index + 1}', style: normalStyle),
              ),
            ],
          );
        }),
      ],
    );
  }

  String getStateName(String stateId) {
    final state =
        states.firstWhere((s) => s.id == stateId, orElse: () => StateAttendanceModel(id: '', state: 'غير محدد'));
    return state.state;
  }

// تحميل البيانات من الخادم أو محليًا
  Future<void> getDataFromServer() async {
    await _loadLocalData();
    if (await checkInternet()) {
      await _fetchDataFromServer();
    } else {
      _handleOfflineMode();
    }
    update(); // تحديث واجهة المستخدم
  }

// تحميل البيانات من الخادم
  Future<void> _fetchDataFromServer() async {
    var response = await monthReportData.getDataMonthly();
    if (response is Map && response['status'] == 'success') {
      _assignDataFromResponse(response);
      await _saveDataLocally(response);
    } else {
      _showSnackbar("خطأ", "لم يتم تحميل بيانات الطلاب.", Colors.red);
    }
  }

// تحميل البيانات المحلية
  Future<void> _loadLocalData() async {
    students.assignAll(
      (await monthReportData.getStudentsFromLocal()).map((data) => StudentModel.fromJson(data)).toList(),
    );

    sessions.assignAll(
      (await monthReportData.getSessionsFromLocal()).map((data) => SessionModel.fromJson(data)).toList(),
    );

    allStudentsSession.assignAll(
      (await monthReportData.getAllSessionStudentFromLocal())
          .map((data) => ViewStudentSessionModel.fromJson(data))
          .toSet()
          .toList(),
    );
  }

// تعيين البيانات من الاستجابة
  void _assignDataFromResponse(Map response) {
    sessions.assignAll(
      (response['dataSession'] as List).map((data) => SessionModel.fromJson(data)).toList(),
    );

    students.assignAll(
      (response['dataStudent'] as List).map((data) => StudentModel.fromJson(data)).toList(),
    );

    allStudentsSession.assignAll(
      (response['dataStudentAll'] as List).map((data) => ViewStudentSessionModel.fromJson(data)).toSet().toList(),
    );
  }

// حفظ البيانات محليًا
  Future<void> _saveDataLocally(Map response) async {
    FunStorage storage = FunStorage();
    await storage.saveDataWithCheck(
      "student",
      (response['dataStudent'] as List).cast<Map<String, dynamic>>(),
      ["student_id"],
    );

    await storage.saveDataWithCheck(
      "session_create",
      (response['dataSession'] as List).cast<Map<String, dynamic>>(),
      ["session_id"],
    );

    await storage.saveDataWithCheck(
      "view_student_sessions",
      (response['dataStudentAll'] as List).cast<Map<String, dynamic>>().toSet().toList(),
      ["id", "session_id", "student_id"],
    );
  }

// التعامل مع الوضع بدون اتصال
  void _handleOfflineMode() {
    if (students.isEmpty || allStudentsSession.isEmpty) {
      _showSnackbar(
        "تنبيه",
        "لا توجد بيانات محلية متوفرة. تأكد من تزامن البيانات عند الاتصال بالإنترنت.",
        Colors.orange,
      );
    } else {
      _showSnackbar(
        "ملاحظة",
        "لا يوجد اتصال بالإنترنت. سيتم التعامل مع البيانات المحلية.",
        const Color.fromARGB(255, 240, 205, 100),
      );
    }
  }

// عرض إشعارات
  void _showSnackbar(String title, String message, Color backgroundColor) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
    );
  }

  Future<void> syncDataFromServer() async {
    try {
      var response = await monthReportData.getMonthlyReport(
        myServices.sharedPreferences.getString("schoolId").toString(),
        dateFromController.text,
        dateToController.text,
        selectedSession.value,
      );

      if (response is Map && response['status'] == 'success') {
        await _handleSuccessfulSync(response);
      } else {
        _showErrorSnackbar("لم يتم تحديث البيانات من الخادم.");
      }
    } catch (e) {
      _showErrorSnackbar("حدث خطأ أثناء مزامنة البيانات: $e");
    }
  }

  // معالجة البيانات بعد مزامنتها بنجاح
  Future<void> _handleSuccessfulSync(Map response) async {
    var dailyReport = response['reportData'];
    if (dailyReport != null && dailyReport is List) {
      reportsDaily.assignAll(
        dailyReport.map((data) => DailyReportModel.fromJson(data)).toList(),
      );
      await FunStorage().saveDataWithCheck(
        "daily_report",
        dailyReport.cast<Map<String, dynamic>>(),
        ["student_id", "date", "type"],
      );
      _showSuccessSnackbar("تم تحديث البيانات من الخادم.");
    }
  }

  Future<void> generateMemorizationAndReviewReport() async {
    if (_fieldsAreValid()) {
      try {
        final bool isEmpty = await monthReportData.isDailyReportEmpty();
        if (isEmpty) {
          print('جدول daily_report فارغ. جلب البيانات...');
          await StudentDailyReportController(ReportData(Crud())).getStudents();
        }
        isLoadingView.value = true;
        if (await checkInternet()) {
          // await syncDataFromServer();
        }
        memorizationAndReviewReports.clear();
        List<ViewStudentSessionModel> stuSession = [];
        stuSession = allStudentsSession.where((data) => data.sessionId == selectedSession.value).toSet().toList();

        for (var stu in stuSession) {
          var reportDetails = await monthReportData.getReportDetails(
            dateFromController.text,
            dateToController.text,
            int.parse(stu.studentId),
          );
          // حساب مقدار الحفظ والمراجعة
          String? memorizationAmount;

          var firstRec = reportDetails['firstRecitation'];
          var lastRec = reportDetails['lastRecitation'];

          if (firstRec != null && firstRec is List && firstRec.isNotEmpty) {
            // print(firstRec.first["start_surah_id"]);
            memorizationAmount = QuranPageCalculator.calculateMemorization(
              fromSurah: firstRec.first["start_surah_id"].toString(),
              fromAyah: firstRec.first['start_ayah'].toString(),
              toSurah: lastRec.last["end_surah_id"].toString(),
              toAyah: lastRec.last['end_ayah'].toString(),
            );
          }

          String? reviewAmount;

          var firstRev = reportDetails['firstReview'];
          var lastRev = reportDetails['lastReview'];

          if (firstRev != null && firstRev is List && firstRev.isNotEmpty) {
            // print(firstRev.first["start_surah_id"]);
            reviewAmount = QuranPageCalculator.calculateMemorization(
              fromSurah: firstRev.first["start_surah_id"].toString(),
              fromAyah: firstRev.first['start_ayah'].toString(),
              toSurah: lastRev.last["end_surah_id"].toString(),
              toAyah: lastRev.last['end_ayah'].toString(),
            );
          }
          var reportDetail = await monthReportData.getMonthlyAttendanceReport(
            stu.studentId,
            dateFromController.text,
            dateToController.text,
          );

          memorizationAndReviewReports.add({
            "student_id": stu.studentId,
            "student_name": stu.studentName,
            "firstRecitation": reportDetails['firstRecitation'],
            "lastRecitation": reportDetails['lastRecitation'],
            "firstReview": reportDetails['firstReview'],
            "lastReview": reportDetails['lastReview'],
            "memorization_amount": memorizationAmount ?? "لم يتم تحديد المقدار",
            "review_amount": reviewAmount ?? "لم يتم تحديد المقدار",
            "attendanceCount": reportDetail['attendanceCount'],
            "absenceCount": reportDetail['absenceCount'],
            "permissionCount": reportDetail['permissionCount'],
            "lateCount": reportDetail['lateCount'],
            "attendancePercentage": reportDetail['attendanceRate'],
          });
        }

        // تحديث واجهة المستخدم
        update(); // إذا كنت تستخدم GetX
      } catch (e) {
        _showErrorSnackbar("حدث خطأ أثناء معالجة البيانات: $e");
      } finally {
        isLoadingView.value = false;
      }
    }
  }

  bool _fieldsAreValid() {
    if (dateFromController.text.isEmpty || dateToController.text.isEmpty || selectedSession.value.isEmpty) {
      _showErrorSnackbar("يرجى ملء جميع الحقول قبل إنشاء التقرير.");
      isLoadingView.value = false;
      return false;
    }
    return true;
  }

  bool _fieldsAreValid2() {
    if (attendanceFromController.text.isEmpty ||
        attendanceToController.text.isEmpty ||
        attendanceSelectedSession.value.isEmpty) {
      _showErrorSnackbar("يرجى ملء جميع الحقول قبل إنشاء التقرير.");
      return false;
    }
    return true;
  }

  // اختيار التاريخ من واجهة المستخدم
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

  // إظهار إشعار النجاح
  void _showSuccessSnackbar(String message) {
    if (!Get.isSnackbarOpen) {
      Get.snackbar(
        "نجاح",
        message,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  // إظهار إشعار الخطأ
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

  String getSurahName(String? surahId) {
    return DataQuran.surahs.firstWhere(
      (surah) => surah['id'].toString() == surahId,
      orElse: () => {"name": "غير معروفة"},
    )['name'];
  }

  var dailyEndReports = <Map<String, dynamic>>[].obs;

  Future<void> getReportsBetweenDates(String studentId, String fromDate, String toDate) async {
    var reports = await ReportData(Crud()).getReportsBetweenDates(studentId, fromDate, toDate);
    dailyEndReports.value = reports.map(
      (record) {
        return {
          'student_id': record['student_id'],
          'date': record['date'],
          'type': record['type'],
          'start_surah_id': record['start_surah_id'],
          'start_ayah': record['start_ayah'],
          'end_surah_id': record['end_surah_id'],
          'end_ayah': record['end_ayah'],
          'evaluation': record['evaluation'],
          'notes': record['notes'],
        };
      },
    ).toList();

    update();
  }

  double calculateStudentEvaluationPercent(List<Map<String, dynamic>> dailyEndReports) {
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

  String getStudentEvaluationSummary(List<Map<String, dynamic>> dailyEndReports) {
    double percent = calculateStudentEvaluationPercent(dailyEndReports);

    if (percent >= 90) return "ممتاز";
    if (percent >= 75) return "جيد جدًا";
    if (percent >= 60) return "جيد";
    if (percent >= 40) return "مقبول";
    if (percent > 0) return "ضعيف";
    return "لا يوجد تقييم";
  }

  Future<void> getAttendanceBetweenDates(String studentId, String fromDate, String toDate) async {
    var reports = await monthReportData.getAttendanceBetweenDates(studentId, fromDate, toDate);
    attendanceReport.assignAll(reports.map((data) => AttendanceModel.fromJson(data)).toList());

    update();
  }

  Future<void> generateMonthlyReport() async {
    if (_fieldsAreValid2()) {
      try {
        List<ViewStudentSessionModel> stuSession = [];
        reports.clear();
        stuSession =
            allStudentsSession.where((data) => data.sessionId == attendanceSelectedSession.value).toSet().toList();

        for (var stu in stuSession) {
          var reportDetails = await monthReportData.getMonthlyAttendanceReport(
            stu.studentId,
            attendanceFromController.text,
            attendanceToController.text,
          );

          reports.add({
            "student_id": stu.studentId,
            "student_name": stu.studentName,
            "attendanceCount": reportDetails['attendanceCount'],
            "absenceCount": reportDetails['absenceCount'],
            "permissionCount": reportDetails['permissionCount'],
            "lateCount": reportDetails['lateCount'],
            "attendancePercentage": reportDetails['attendanceRate'],
          });
        }

        update();
      } catch (e) {
        _showErrorSnackbar("حدث خطأ أثناء معالجة البيانات: $e");
      }
    }
  }

  Future<void> exportAttendanceReportToPdf() async {
    if (reports.isEmpty) {
      if (!Get.isSnackbarOpen) {
        _showSnackbar(
          "ملاحظة",
          "تقرير الحضور لا يزال خاليًا، قم باستخراج التقرير أولاً.",
          const Color.fromARGB(255, 240, 205, 100),
        );
      }
      return;
    }

    // تفعيل حالة التحميل
    isLoading.value = true;
    update();

    try {
      final pdf = pw.Document();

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
            _buildCoverPage2(arabicFont, imageProvider, " تقرير الحضور $reportTypePDF"),
            pw.SizedBox(height: 10),
            _buildAttendanceReportTable(arabicFont),
            pw.SizedBox(height: 10),
            _buildSignaturesSection(arabicFont),
          ],
        ),
      );

      // حفظ الملف في التخزين المؤقت
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/تقرير الحضور.pdf");
      await file.writeAsBytes(await pdf.save());

      // عرض رسالة نجاح
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "نجاح",
          "تم تصدير تقرير الحضور إلى PDF بنجاح.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      // فتح الملف
      final result = await op.OpenFile.open(file.path);

      // التحقق من نجاح فتح الملف
      if (result.type != op.ResultType.done) {
        if (!Get.isSnackbarOpen) {
          Get.snackbar(
            "خطأ",
            "تعذر فتح الملف: ${result.message}",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print("حدث خطأ أثناء تصدير تقرير الحضور: $e");
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء تصدير تقرير الحضور.",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      // إيقاف التحميل بعد انتهاء العملية
      isLoading.value = false;
      update();
    }
  }

  pw.Widget _buildAttendanceReportTable(pw.Font arabicFont) {
    return pw.Table.fromTextArray(
      border: pw.TableBorder.all(
        color: PdfColors.blue800,
        width: 1,
      ),
      headers: ['نسبة الحضور', ' أيام التأخر', ' أيام الاستئذان', ' أيام الغياب', ' أيام الحضور', 'الاسم', '#'],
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
        0: pw.Alignment.center, // نسبة الحضور
        1: pw.Alignment.center, // أيام التأخر
        2: pw.Alignment.center, // أيام الاستئذان
        3: pw.Alignment.center, // أيام الغياب
        4: pw.Alignment.center,
        5: pw.Alignment.centerRight,
        6: pw.Alignment.center,
      },
      rowDecoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
      ),
      data: List.generate(
        reports.length,
        (index) {
          final report = reports[index];
          return [
            '${report['attendancePercentage']}%',
            report['lateCount'].toString(),
            report['permissionCount'].toString(),
            report['absenceCount'].toString(),
            report['attendanceCount'].toString(),
            report['student_name'] ?? 'غير معروف',
            (index + 1).toString(), // الرقم التسلسلي
          ];
        },
      ),
    );
  }
}
