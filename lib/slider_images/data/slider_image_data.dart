import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:http/http.dart' as http;
import 'package:system_quran/core/service/services.dart';
import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class SliderData {
  final Crud crud;
  MyServices myServices = Get.find();
  SliderData(this.crud);

  // رفع صورة جديدة للسلايدر
  Future<dynamic> _uploadImageWithData(
    String url,
    Map<String, dynamic> data,
    File imageFile,
  ) async {
    var request = http.MultipartRequest("POST", Uri.parse(url));
    var length = await imageFile.length();
    var stream = http.ByteStream(imageFile.openRead());
    var multipartFile = http.MultipartFile("slider_image", stream, length,
        filename: basename(imageFile.path));
    request.files.add(multipartFile);

    data.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    try {
      var myrequest = await request.send();
      var response = await http.Response.fromStream(myrequest);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error uploading image: $e");
    }
  }

  // إضافة صورة جديدة للسلايدر
  Future<dynamic> addSliderImage({
    required File imageFile,
    String? title,
    String? description,
    required int displayOrder,
    required String folderName,
  }) async {
    return await _uploadImageWithData(
      AppLink.addSlider,
      {
        'title': title ?? '',
        'description': description ?? '',
        'display_order': displayOrder.toString(),
        'is_admin': myServices.sharedPreferences.getString("role") == "admin"
            ? '1'
            : '0',
        'FolderName': folderName,
        'school_id': myServices.sharedPreferences.getString("schoolId"),
      },
      imageFile,
    );
  }

  // تعديل صورة في السلايدر
  Future<dynamic> editSliderImage({
    required int sliderId,
    File? newImage,
    String? title,
    String? description,
    int? displayOrder,
    String? currentImageName,
    required String folderName,
  }) async {
    if (newImage != null) {
      return await _uploadImageWithData(
        AppLink.editSlider,
        {
          'slider_id': sliderId.toString(),
          'title': title ?? '',
          'description': description ?? '',
          'display_order': displayOrder?.toString() ?? '',
          'current_image': currentImageName ?? '',
          'FolderName': folderName,
        },
        newImage,
      );
    } else {
      var response = await crud.postData(AppLink.editSlider, {
        'slider_id': sliderId.toString(),
        'title': title ?? '',
        'description': description ?? '',
        'display_order': displayOrder?.toString() ?? '',
        'current_image': currentImageName ?? '',
        'FolderName': folderName,
      });
      return response.fold((l) => l, (r) => r);
    }
  }

  // حذف صورة من السلايدر
  Future<dynamic> deleteSliderImage({
    required int sliderId,
    required String imageName,
    required String folderName,
  }) async {
    var response = await crud.postData(AppLink.deleteSlider, {
      'slider_id': sliderId.toString(),
      'image_name': imageName,
      'folder_name': folderName,
    });
    return response.fold((l) => l, (r) => r);
  }

  // جلب جميع صور السلايدر
  Future<dynamic> getSliderImages() async {
    var response = await crud.postData(AppLink.getSliders, {
      'school_id': myServices.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getSliderImages2() async {
    var response = await crud.postData(AppLink.getInHome, {
      'school_id': myServices.sharedPreferences.getString("schoolId") ?? "0",
    });
    return response.fold((l) => l, (r) => r);
  }

  // جلب الصور النشطة فقط
  // Future<dynamic> getActiveSliderImages() async {
  //   var response = await crud.postData(AppLink.getActiveSliders, {});
  //   return response.fold((l) => l, (r) => r);
  // }
}
