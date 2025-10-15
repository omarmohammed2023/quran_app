import 'dart:io';
import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';

import '../data/model/slider_image.dart';
import '../data/slider_image_data.dart';

class SliderController extends GetxController {
  final SliderData _sliderData = Get.put(SliderData(Crud()));

  var sliderImages = <SliderImageModel>[].obs;
  var isLoading = false.obs;
  var isUploading = false.obs;
  var currentDisplayOrder = 0.obs;

  Future<void> fetchSliderImages() async {
    try {
      isLoading(true);
      final response = await _sliderData.getSliderImages();
      if (response is Map && response['status'] == 'success') {
        sliderImages.assignAll((response['sliderData'] as List)
            .map((e) => SliderImageModel.fromJson(e))
            .toList());
        _updateCurrentDisplayOrder();
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchSliderHomePage() async {
    try {
      isLoading(true);
      final response = await _sliderData.getSliderImages2();
      if (response is Map && response['status'] == 'success') {
        sliderImages.assignAll((response['sliderData'] as List)
            .map((e) => SliderImageModel.fromJson(e))
            .toList());
        _updateCurrentDisplayOrder();
      }
    } finally {
      isLoading(false);
    }
  }

  // إضافة صورة جديدة
  Future<void> addSliderImage(File imageFile,
      {String? title, String? description}) async {
    try {
      isUploading(true);
      final response = await _sliderData.addSliderImage(
        imageFile: imageFile,
        title: title,
        description: description,
        displayOrder: currentDisplayOrder.value + 1,
        folderName: 'sliders',
      );
      if (response['status'] == 'success') {
        await fetchSliderImages();
        Get.back();
        Get.snackbar('نجاح', 'تمت إضافة الصورة بنجاح');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إضافة الصورة: $e');
    } finally {
      isUploading(false);
    }
  }

  // حذف صورة
  Future<void> deleteSliderImage(int id, String imageName) async {
    try {
      isLoading(true);
      final response = await _sliderData.deleteSliderImage(
        sliderId: id,
        imageName: imageName,
        folderName: 'sliders_images',
      );
      if (response['status'] == 'success') {
        await fetchSliderImages();
        Get.snackbar('نجاح', 'تم حذف الصورة بنجاح');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في حذف الصورة: $e');
    } finally {
      isLoading(false);
    }
  }

  // تحديث بيانات الصورة
  Future<void> updateSliderImage({
    required int id,
    File? newImage,
    String? title,
    String? description,
    int? displayOrder,
    String? currentImageName,
  }) async {
    try {
      isLoading(true);
      final response = await _sliderData.editSliderImage(
        sliderId: id,
        newImage: newImage,
        title: title,
        description: description,
        displayOrder: displayOrder,
        currentImageName: currentImageName,
        folderName: 'sliders',
      );
      if (response['status'] == 'success') {
        await fetchSliderImages();
        Get.back();
        Get.snackbar('نجاح', 'تم تحديث الصورة بنجاح');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحديث الصورة: $e');
    } finally {
      isLoading(false);
    }
  }

  // تحديث ترتيب العرض الحالي
  void _updateCurrentDisplayOrder() {
    if (sliderImages.isEmpty) {
      currentDisplayOrder.value = 0;
    } else {
      currentDisplayOrder.value = sliderImages
          .map((e) => e.displayOrder)
          .reduce((a, b) => a > b ? a : b);
    }
  }
}
