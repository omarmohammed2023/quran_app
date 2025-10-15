import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../center&school/data/model/school_model.dart';
import '../../../core/class/crud.dart';
import '../../../core/class/statusrequest.dart';
import '../../../core/function/handingdatacontroller.dart';
import '../../../core/function/set_today_date.dart';
import '../data/admin_data.dart';
import '../data/model/admin_model.dart';

class AdminController extends GetxController {
  final TextEditingController adminNameController = TextEditingController();
  final TextEditingController adminEmailController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController adminPhoneController = TextEditingController();
  String? centerId;
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  RxBool isAdminActive = true.obs;
  AdminData adminData;

  AdminController() : adminData = AdminData(Get.put(Crud()));

  RxList<AdminModel> admins = <AdminModel>[].obs;
  RxList<SchoolModel> schools = <SchoolModel>[].obs;
  MyServices myServices = Get.put(MyServices());
  StatusRequest statusRequest = StatusRequest.none;

  AdminModel? dataEditAdmin;

  var isProcessing = false.obs;

  newAdding() {
    dataEditAdmin = null;
    adminNameController.clear();
    adminEmailController.clear();
    adminPhoneController.clear();
  }

  @override
  void onInit() {
    centerId = myServices.sharedPreferences.getString("centerId") ?? "";
    super.onInit();
    fetchAdmins();
    fetchSchool();
    dateController.text = setTodayDate();
  }

  Future<void> fetchAdmins() async {
    statusRequest = StatusRequest.loading;
    update();
    var response = await adminData.getAdmins();
    if (response is Map && response['status'] == 'success') {
      admins.assignAll(
        (response['data'] as List)
            .map((data) => AdminModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل المدراء.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> saveSchoolToPreferences(
      String name, String schoolName, String schoolId) async {
    myServices.sharedPreferences.setString('schoolName', schoolName);
    myServices.sharedPreferences.setString('schoolNameAr', name);

    myServices.sharedPreferences.setString('schoolId', schoolId);
    Get.snackbar(
      'نجاح',
      'تم تفعيل المدرسة: $schoolName',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  Future<void> fetchSchool() async {
    statusRequest = StatusRequest.loading;
    update();
    var response = await adminData.getSchool(centerId: centerId);
    if (response is Map && response['status'] == 'success') {
      schools.assignAll(
        (response['data'] as List)
            .map((data) => SchoolModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل المدرس.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> addAdmin() async {
    if (formState.currentState!.validate()) {
      if (isProcessing.value) {
        return;
      }

      isProcessing.value = true;
      statusRequest = StatusRequest.loading;
      update();

      var response = await adminData.postData(
        adminNameController.text,
        adminPhoneController.text,
        adminEmailController.text,
        isAdminActive.value ? "1" : "0",
        dateController.text,
      );

      newAdding();
      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم إضافة المدير بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchAdmins();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "البريد الإلكتروني موجود مسبقًا.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء إضافة المدير. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

      isProcessing.value = false;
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

  Future<void> addOrEdit() async {
    if (dataEditAdmin == null) {
      await addAdmin();
    } else {
      await editAdmin(dataEditAdmin!);
      dataEditAdmin = null;
    }
  }

  // دالة لتعديل بيانات مدير
  Future<void> editAdmin(AdminModel admin) async {
    if (formState.currentState!.validate()) {
      if (isProcessing.value) {
        return;
      }
      isProcessing.value = true;
      statusRequest = StatusRequest.loading;
      update();

      var response = await adminData.editPostData(
        admin.id,
        adminNameController.text,
        adminPhoneController.text,
        adminEmailController.text,
        isAdminActive.value ? "1" : "0",
        dateController.text,
      );

      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          newAdding();
          Get.snackbar(
            "نجاح",
            "تم تعديل المدير بنجاح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchAdmins();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء تعديل المدير.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء تعديل المدير. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
      isProcessing.value = false;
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

  void editDataAdmin(AdminModel admin) {
    dataEditAdmin = admin;
    adminNameController.text = dataEditAdmin!.name;
    adminPhoneController.text = dataEditAdmin!.phone ?? '';
    adminEmailController.text = dataEditAdmin!.email;
    isAdminActive.value = dataEditAdmin!.isActive == "1" ? true : false;
    dateController.text = dataEditAdmin!.date;
    update();
  }

  // دالة لحذف مدير
  Future<void> deleteAdmin(String adminId) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف المدير؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        var response = await adminData.deleteAdmin(adminId);
        if (response is Map && response['status'] == 'success') {
          Get.back();
          Get.snackbar(
            "نجاح",
            "تم حذف المدير بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchAdmins(); // تحديث القائمة بعد الحذف
        } else {
          Get.snackbar(
            "خطأ",
            "لم يتم حذف المدير. حاول مرة أخرى.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  Future<void> selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text = "${pickedDate.toLocal()}".split(' ')[0];
    }
  }
}
