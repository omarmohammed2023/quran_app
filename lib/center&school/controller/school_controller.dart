import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/center&school/data/model/centers_model.dart';
import 'package:system_quran/center&school/data/model/school_model.dart';
import 'package:system_quran/center&school/data/school_dat.dart';
import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/handingdatacontroller.dart';
import '../../core/service/services.dart';
import '../../linkapi.dart';

class SchoolController extends GetxController {
  final TextEditingController schoolNameController = TextEditingController();
  final TextEditingController schoolNameEnController =
      TextEditingController(); // إضافة للتحكم في الاسم باللغة الإنجليزية
  final TextEditingController schoolPhoneController = TextEditingController();
  final TextEditingController schoolAddressController = TextEditingController();
  final TextEditingController schoolEmailController = TextEditingController();
  RxBool isSchoolActive = true.obs;
  final TextEditingController studentCountController =
      TextEditingController(); // إضافة للتحكم في عدد الطلاب
  final TextEditingController teacherCountController =
      TextEditingController(); // إضافة للتحكم في عدد المعلمين
  final TextEditingController schoolNotesController =
      TextEditingController(); // إضافة للتحكم في ملاحظات المدرسة
  final TextEditingController classroomCountController =
      TextEditingController(); // إضافة للتحكم في عدد الفصول

  RxList<CenterModel> centers = <CenterModel>[].obs;
  List<SchoolModel> schools = [];
  RxString? selectedCenterId = ''.obs;
  SchoolData schoolData;
  RxBool isBoy = true.obs;
  MyServices myServices = Get.find();
  final TextEditingController centerDateController = TextEditingController();
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  SchoolController() : schoolData = SchoolData(Get.put(Crud()));
  SchoolModel? dataEditSchool;
  StatusRequest statusRequest = StatusRequest.none;
  File? myFile;

  var selectedImage = ''.obs;
  Future<void> selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      controller.text = "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }

  final InternetChecker internetChecker = Get.find<InternetChecker>();

  @override
  void onInit() {
    fetchSchool();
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
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة المدارس.");
      fetchSchool();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة المدارس.");
    }
  }

  newAdding() {
    dataEditSchool = null;
    schoolNameController.clear();
    schoolNameEnController.clear();
    schoolPhoneController.clear();
    schoolAddressController.clear();
    schoolEmailController.clear();
    studentCountController.clear();
    teacherCountController.clear();
    schoolNotesController.clear();
    classroomCountController.clear();
    centerDateController.clear();
    selectedCenterId!.value = "";
    selectedImage.value = "";
    centers.clear();
  }

  Future<void> fetchSchool() async {
    var response = await schoolData.getSchools();

    if (response is Map && response['status'] == 'success') {
      schools.assignAll(
        (response['data'] as List)
            .map((data) => SchoolModel.fromJson(data))
            .toList(),
      );
      centers.assignAll(
        (response['centerData'] as List)
            .map((data) => CenterModel.fromJson(data))
            .toList(),
      );
      if (centers.isNotEmpty) {
        selectedCenterId!.value = centers[0].id;
      }
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل المراكز.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    update();
  }

  Future<void> addSchool(BuildContext context) async {
    var response;
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      if (myFile == null) {
        Get.snackbar(
          "خطأ",
          "يرجى اختيار صورة المدرسة.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      response = await schoolData.postRequestWithFail(
        AppLink.addSchool,
        {
          'schoolName': schoolNameController.text,
          'schoolNameEn': schoolNameEnController.text,
          'schoolPhone': schoolPhoneController.text,
          'schoolAddress': schoolAddressController.text,
          'schoolEmail': schoolEmailController.text,
          'centerId': selectedCenterId!.value,
          'date_adding': centerDateController.text,
          'schoolStatus': isSchoolActive.value ? "1" : "0",
          'studentCount': studentCountController.text,
          'teacherCount': teacherCountController.text,
          'schoolNotes': schoolNotesController.text,
          'classroomCount': classroomCountController.text,
          "FolderName": "images_school"
        },
        myFile!,
      );

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response is Map && response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم إضافة المدرسة بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          // clearForm();
          newAdding();
          await fetchSchool();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء إضافة المدرسة.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
          statusRequest = StatusRequest.failure;
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء إضافة المدرسة. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
      statusRequest = StatusRequest.success;

      update();
    } else {
      Get.snackbar(
        "خطأ",
        "يرجى التحقق من صحة البيانات المدخلة.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> addOrEdit(BuildContext context) async {
    if (dataEditSchool == null) {
      await addSchool(context);
    } else {
      editSchool(dataEditSchool!);
    }
  }

  Future<void> editSchool(SchoolModel school) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await schoolData.editSchool(
          dataEditSchool!.id,
          schoolNameController.text,
          schoolNameEnController.text,
          schoolPhoneController.text,
          schoolAddressController.text,
          schoolEmailController.text,
          selectedCenterId!.value,
          isBoy.value ? "1" : "0",
          centerDateController.text,
          isSchoolActive.value ? "1" : "0",
          studentCountController.text,
          teacherCountController.text,
          schoolNotesController.text,
          classroomCountController.text,
          myFile,
          "images_school",
          school.images);
      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response is Map && response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم تعديل المدرسة بنجاح",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          dataEditSchool = null;
          print("----------edit------");
          schoolNameController.clear();
          schoolNameEnController.clear();
          schoolPhoneController.clear();
          schoolAddressController.clear();
          schoolEmailController.clear();
          studentCountController.clear();
          teacherCountController.clear();
          schoolNotesController.clear();
          classroomCountController.clear();
          selectedImage.value = "";
          selectedCenterId!.value =
              (centers.isNotEmpty ? centers[0].id : null)!;

          await fetchSchool();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء تعديل المدرسة.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
          statusRequest = StatusRequest.failure;
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء تعديل المدرسة. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

      update();
    } else {
      Get.snackbar(
        "خطأ",
        "يرجى التحقق من صحة البيانات المدخلة.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void editDataSchool(SchoolModel school) {
    dataEditSchool = school;
    schoolNameController.text = dataEditSchool!.name;
    schoolNameEnController.text = dataEditSchool!.nameEn;
    schoolPhoneController.text = dataEditSchool!.phone;
    schoolAddressController.text = dataEditSchool!.address;
    schoolEmailController.text = dataEditSchool!.email;
    isSchoolActive.value = school.status == "1" ? true : false;
    studentCountController.text = dataEditSchool!.studentCount;
    teacherCountController.text = dataEditSchool!.teacherCount;
    schoolNotesController.text = dataEditSchool!.notes;
    classroomCountController.text = dataEditSchool!.classroomCount;
    centerDateController.text = dataEditSchool!.dateAdding;
    selectedCenterId!.value = dataEditSchool!.centerId;
    isBoy.value = school.isBoy == "1" ? true : false;
    if (school.images.isNotEmpty) {
      selectedImage.value = school.images;
    } else {
      selectedImage.value = '';
    }
    update();
  }

  Future<void> deleteSchool(String schoolId, imageName) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف المدرسة",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        var response = await schoolData.deleteSchool(schoolId, imageName);
        if (response['status'] == 'success') {
          // إغلاق حوار الحذف
          Get.back();

          Get.snackbar(
            "نجاح",
            "تم حذف المدرسة بنجاح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          newAdding();
          await fetchSchool();
        }
      },
    );
  }
}
