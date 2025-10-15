import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:http/http.dart' as http;
import 'package:system_quran/core/service/services.dart';

import '../../../homePage/controller/homepage_controller.dart';
import '../../../linkapi.dart';

MyServices myServices = Get.find();

class PDFGenerator {
  static Future<void> generateReport({
    required String title,
    required List<Map<String, dynamic>> data,
    required List<String> headers,
    required String reportType, // "جماعي" أو "فردي"
    required String entityName, // اسم الحلقة أو الطالب
    required String startDate,
    required String endDate,
  }) async {
    try {
      final pdf = pw.Document();

      // تحميل الخط العربي
      final arabicFont = await _loadArabicFont();
      if (arabicFont == null) {
        throw Exception("تعذر تحميل الخط العربي");
      }
      Uint8List? imageBytes;
      final schoolImage = HomepageController().myServices.sharedPreferences.getString("schoolImage");

      if (schoolImage != null && schoolImage.isNotEmpty) {
        try {
          final response = await http.get(Uri.parse(
            "${AppLink.apiImageRoute}images_school/$schoolImage",
          ));
          if (response.statusCode == 200) {
            imageBytes = response.bodyBytes;
          }
        } catch (e) {
          print("خطأ أثناء تحميل الصورة: $e");
        }
      }

      imageBytes ??= (await rootBundle.load("assets/images/logo.png")).buffer.asUint8List();

      final imageProvider = pw.MemoryImage(imageBytes);
      final schoolName = myServices.sharedPreferences.getString("schoolNameAr") ?? "المدرسة الافتراضية";
      final schoolAddress = myServices.sharedPreferences.getString("schoolAddress") ?? "العنوان غير محدد";

      pdf.addPage(
        pw.MultiPage(
          theme: pw.ThemeData.withFont(base: arabicFont),
          margin: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          textDirection: pw.TextDirection.rtl,
          build: (context) => [
            _buildCoverPage(
                reportType, schoolName, schoolAddress, arabicFont, imageProvider, entityName, startDate, endDate),
            pw.SizedBox(height: 10),
            _buildDetailsTable(arabicFont, data, headers),
            pw.SizedBox(height: 10),
            _buildSignaturesSection(arabicFont),
          ],
        ),
      );

      // حفظ الملف
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        throw Exception("تعذر الوصول إلى التخزين");
      }

      final file = File('${directory.path}/$title.pdf');
      await file.writeAsBytes(await pdf.save());

      // فتح الملف
      await OpenFile.open(file.path);
    } catch (e) {
      print("خطأ أثناء إنشاء التقرير: $e");
    }
  }

  static Future<pw.Font?> _loadArabicFont() async {
    try {
      final fontData = await rootBundle.load("assets/fonts/Amiri/Amiri-Regular.ttf");
      return pw.Font.ttf(fontData);
    } catch (e) {
      print("خطأ أثناء تحميل الخط: $e");
      return null;
    }
  }

  static pw.Widget _buildCoverPage(String reportType, String schoolName, String schoolAddress, pw.Font arabicFont,
      pw.MemoryImage imageProvider, String entityName, String startDate, String endDate) {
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
                    reportType == "student" ? " : الطالب" : "الحلقه :",
                    entityName,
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
              ' كشف خطط الطلاب ',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red800,
                font: arabicFont,
              ),
            ),

            // ✅ الفترة الزمنية
            pw.Text(
              'الفترة: $startDate - $endDate',
              style: pw.TextStyle(fontSize: 14, font: arabicFont, color: PdfColors.black),
            ),
          ],
        ),
      ),
    );
  }

  /// ************************** CodeGeeX Inline Diff ***************************
  static pw.Widget _buildDetailsTable(
    pw.Font arabicFont,
    List<Map<String, dynamic>> data,
    List<String> headers,
  ) {
    // تجميع البيانات حسب اسم الطالب
    final Map<String, List<Map<String, dynamic>>> groupedData = {};

    for (var row in data) {
      final studentName = row['اسم الطالب']?.toString() ?? 'غير معروف';
      if (!groupedData.containsKey(studentName)) {
        groupedData[studentName] = [];
      }
      groupedData[studentName]!.add(row);
    }

    List<pw.Widget> tableSections = [];

    // لكل طالب ننشئ قسم خاص به
    groupedData.forEach((studentName, plans) {
      tableSections.addAll([
        // عنوان الطالب
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
              // border: pw.Border.all(color: PdfColors.blue800, width: 2),
              // borderRadius: pw.BorderRadius.circular(15),
              ),
          child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.start,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'الطالب: $studentName',
                  style: pw.TextStyle(
                    font: arabicFont,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 13,
                    color: PdfColors.blue900,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
                pw.SizedBox(height: 5),

                // جدول خطط الطالب
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.5,
                  ),
                  children: [
                    // رأس الجدول للخطط
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: headers
                          .where((header) => header != 'اسم الطالب') // استبعاد عمود اسم الطالب
                          .toList()
                          .reversed
                          .map((header) => _buildTableCell(header, arabicFont, isHeader: true))
                          .toList(),
                    ),
                    // بيانات الخطط
                    ...plans.map((plan) {
                      return pw.TableRow(
                        children: headers
                            .where((header) => header != 'اسم الطالب')
                            .toList() // استبعاد عمود اسم الطالب
                            .reversed
                            .map((header) => _buildTableCell(plan[header]?.toString() ?? "-", arabicFont))
                            .toList(),
                      );
                    }),
                  ],
                ),
              ]),
        ),
      ]);
      pw.SizedBox(height: 15);
    });

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: tableSections,
    );
  }

  static pw.Widget _buildTableCell(String text, pw.Font font, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: font,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
        maxLines: 2,
      ),
    );
  }

  static pw.Widget _buildSmallText(String label, String value, pw.Font font, PdfColor color) {
    return pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: font, fontSize: 12, color: color),
        ),
        pw.SizedBox(width: 5),
        pw.Text(
          value,
          style: pw.TextStyle(font: font, fontSize: 12, fontWeight: pw.FontWeight.bold, color: color),
        ),
      ],
    );
  }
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
