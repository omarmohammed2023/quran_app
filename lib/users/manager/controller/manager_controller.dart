import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../center&school/data/model/school_model.dart';
import '../../../core/class/crud.dart';
import '../../../core/class/statusrequest.dart';
import '../../../core/function/handingdatacontroller.dart';
import '../data/manager_data.dart';
import '../data/model/manager_model.dart';

class ManagerController extends GetxController {
  final TextEditingController managerNameController = TextEditingController();
  final TextEditingController schoolIdController = TextEditingController();
  final TextEditingController managerEmailController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController managerPhoneController = TextEditingController();

  GlobalKey<FormState> formState = GlobalKey<FormState>();
  RxBool isManagerActive = true.obs;
  RxBool isManagerCenter = false.obs;
  ManagerData managerData;

  ManagerController() : managerData = ManagerData(Get.put(Crud()));

  RxList<ManagerModel> managers = <ManagerModel>[].obs;
  RxList<SchoolModel> school = <SchoolModel>[].obs;
  var selectedManagerId = ''.obs;
  var selectedSchoolId = ''.obs;
  StatusRequest statusRequest = StatusRequest.none;
  ManagerModel? dataEditManager;

  var isProcessing = false.obs; // متغير لتعقب حالة العملية

  newAdding() {
    dataEditManager = null;
    managerNameController.clear();
    schoolIdController.clear();
    managerEmailController.clear();
    managerPhoneController.clear();
  }

  @override
  void onInit() {
    super.onInit();
    fetchManagers();
  }

  Future<void> fetchManagers() async {
    statusRequest = StatusRequest.loading;
    update();
    var response = await managerData.getManagers();
    if (response['status'] == 'success' && response is Map) {
      managers.assignAll(
        (response['data'] as List)
            .map((data) => ManagerModel.fromJson(data))
            .toList(),
      );
      school.assignAll(
        (response['schoolData'] as List)
            .map((data) => SchoolModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل المديرين.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  // دالة لإضافة مدير جديد
  Future<void> addManager() async {
    if (formState.currentState!.validate()) {
      if (isProcessing.value)
        return; // إذا كانت العملية قيد التنفيذ، لا يتم تنفيذ الإضافة

      isProcessing.value = true; // تفعيل حالة المعالجة
      statusRequest = StatusRequest.loading;
      update();

      var response = await managerData.postData(
          managerNameController.text,
          selectedSchoolId.value,
          managerPhoneController.text,
          managerEmailController.text,
          isManagerActive == true ? "1" : "0",
          dateController.text,
          isManagerCenter.value);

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
          await fetchManagers();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "البريد الإلكتروني موجود سابقًا.",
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

      isProcessing.value = false; // إعادة تعيين حالة المعالجة بعد الانتهاء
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

  // دالة للتحقق من إضافة أو تعديل المدير
  Future<void> addOrEdit() async {
    if (dataEditManager == null) {
      addManager();
    } else {
      editManager(dataEditManager!);
      dataEditManager = null;
      print("----------edit------");
    }
  }

  // دالة لتعديل بيانات مدير
  Future<void> editManager(ManagerModel manager) async {
    if (formState.currentState!.validate()) {
      if (isProcessing.value)
        return; // إذا كانت العملية قيد التنفيذ، لا يتم تنفيذ التعديل

      isProcessing.value = true; // تفعيل حالة المعالجة
      statusRequest = StatusRequest.loading;
      update();

      var response = await managerData.editPostData(
          manager.id,
          managerNameController.text,
          selectedSchoolId.value,
          managerPhoneController.text,
          managerEmailController.text,
          isManagerActive.value == true ? "1" : "0",
          dateController.text,
          isManagerCenter.value);

      print(response);
      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          newAdding();
          Get.snackbar(
            "نجاح",
            "تم تعديل المدير بنجاح",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchManagers();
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

      isProcessing.value = false; // إعادة تعيين حالة المعالجة بعد الانتهاء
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

  // دالة لتحديد بيانات المدير للتحرير
  void editDataManager(dataEditManager2) {
    dataEditManager = dataEditManager2;
    managerNameController.text = dataEditManager!.name;
    selectedSchoolId.value = dataEditManager!.schoolId.toString();
    managerPhoneController.text = dataEditManager!.phone ?? '';
    managerEmailController.text = dataEditManager!.email;
    isManagerActive.value = dataEditManager!.isActive == "1" ? true : false;
    isManagerCenter.value =
        dataEditManager!.isCenterManager == "1" ? true : false;
    dateController.text = dataEditManager!.date;
    update();
  }

  // دالة لحذف مدير
  Future<void> deleteManager(String managerId) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف المدير؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        var response = await managerData.deleteManager(managerId);
        if (response['status'] == 'success') {
          Get.back(); // إغلاق حوار الحذف
          Get.snackbar(
            "نجاح",
            "تم حذف المدير بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchManagers(); // تحديث القائمة بعد الحذف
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

  Future<void> selectDate(
      BuildContext context, TextEditingController dateController) async {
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
