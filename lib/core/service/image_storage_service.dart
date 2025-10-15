import 'dart:io';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:system_quran/core/service/services.dart';

import '../../homePage/controller/homepage_controller.dart';
import '../../linkapi.dart';

MyServices myServices = MyServices();

class ImageStorageService {
  // دالة لحفظ الصورة من الإنترنت إلى الملفات
  static Future<File?> saveNetworkImage(String url, String fileName) async {
    try {
      // تحميل الصورة من الإنترنت
      final response = await http.get(Uri.parse(url));

      // إذا التحميل كان ناجح (كود 200)
      if (response.statusCode == 200) {
        // الحصول على مجلد التخزين في الجهاز
        final directory = await getApplicationDocumentsDirectory();

        // إنشاء ملف جديد في المسار
        final file = File('${directory.path}/$fileName');

        // حفظ بيانات الصورة في الملف
        await file.writeAsBytes(response.bodyBytes);

        return file;
      }
    } catch (e) {
      print("خطأ في حفظ الصورة: $e");
    }
    return null;
  }

  // دالة لاسترجاع الصورة من الملفات
  static Future<Uint8List?> getImage(String fileName) async {
    try {
      // الحصول على مجلد التخزين
      final directory = await getApplicationDocumentsDirectory();

      // إنشاء كائن للملف
      final file = File('${directory.path}/$fileName');

      // التحقق إذا الملف موجود
      if (await file.exists()) {
        // قراءة الملف وإرجاع البيانات
        return await file.readAsBytes();
      }
    } catch (e) {
      print("خطأ في قراءة الصورة: $e");
    }
    return null;
  }

  // دالة للتحقق إذا الصورة موجودة في الملفات
  static Future<bool> imageExists(String fileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  // دالة لحذف الصورة من الملفات
  static Future<void> deleteImage(String fileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print("خطأ في حذف الصورة: $e");
    }
  }
}

Uint8List? imageBytes;
Future<void> loadSchoolImage() async {
  // الحصول على اسم صورة المدرسة من الإعدادات
  final schoolImage = HomepageController()
      .myServices
      .sharedPreferences
      .getString("schoolImage");
  print(schoolImage);

  if (schoolImage != null && schoolImage.isNotEmpty) {
    final String imageUrl =
        "${AppLink.apiImageRoute}images_school/$schoolImage";
    final String fileName = "school_$schoolImage";

    bool imageAlreadySaved = await ImageStorageService.imageExists(fileName);

    if (imageAlreadySaved) {
      // جلب من التخزين المحلي
      imageBytes = await ImageStorageService.getImage(fileName);
    } else {
      // تحميل من الإنترنت وحفظ
      try {
        final response = await http.get(Uri.parse(imageUrl));
        if (response.statusCode == 200) {
          imageBytes = response.bodyBytes;
          await ImageStorageService.saveNetworkImage(imageUrl, fileName);
        }
        Get.snackbar("نجاح", "تم تحميل صورة المدرسة بنجاح");
      } catch (e) {
        print("خطأ أثناء تحميل الصورة: $e");
      }
    }
  }
}
