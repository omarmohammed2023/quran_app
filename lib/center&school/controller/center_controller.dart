import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/center&school/data/model/centers_model.dart';
import 'package:system_quran/core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/handingdatacontroller.dart';
import '../data/center_data.dart';

class CenterController extends GetxController {
  final TextEditingController centerNameController = TextEditingController();
  final TextEditingController centerPhoneController = TextEditingController();
  final TextEditingController centerAddressController = TextEditingController();
  final TextEditingController centerEmailController = TextEditingController();
  final TextEditingController centerDateController = TextEditingController();

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  CenterData centerData;

  CenterController() : centerData = CenterData(Get.put(Crud()));

  RxList<CenterModel> centers = <CenterModel>[].obs;
  var selectedCenterId = ''.obs;
  StatusRequest statusRequest = StatusRequest.none;
  CenterModel? dataEditCenter;
  newAdding() {
    dataEditCenter = null;
    centerNameController.clear();
    centerPhoneController.clear();
    centerAddressController.clear();
    centerEmailController.clear();
    centerDateController.clear();
  }

  final InternetChecker internetChecker = Get.find<InternetChecker>();

  @override
  void onInit() {
    fetchCenters();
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
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة المراكز.");
      fetchCenters();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة المراكز.");
    }
  }

  Future<void> fetchCenters() async {
    var response = await centerData.getCenters();
    if (response is Map && response['status'] == 'success') {
      centers.assignAll(
        (response['data'] as List)
            .map((data) => CenterModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل المراكز.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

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

  Future<void> addCenter() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await centerData.postData(
        centerNameController.text,
        centerPhoneController.text,
        centerAddressController.text,
        centerEmailController.text,
        centerDateController.text,
      );
      newAdding();
      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم إضافة المركز بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchCenters();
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
          "حدث خطأ أثناء إضافة المركز. حاول مرة أخرى.",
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

  Future<void> addOrEdit() async {
    if (dataEditCenter == null) {
      addCenter();
    } else {
      editCenter(dataEditCenter!);
      dataEditCenter = null;
      print("----------edit------");
    }
  }

  Future<void> editCenter(CenterModel center) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      var response = await centerData.editPostData(
        center.id,
        centerNameController.text,
        centerPhoneController.text,
        centerAddressController.text,
        centerEmailController.text,
        centerDateController.text,
      );

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          newAdding();
          Get.snackbar(
            "نجاح",
            "تم تعديل المركز بنجاح",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchCenters();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء تعديل المركز.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء تعديل المركز. حاول مرة أخرى.",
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

  void editDataCenter(dataEditCenter2) {
    dataEditCenter = dataEditCenter2;
    centerNameController.text = dataEditCenter!.name;
    centerPhoneController.text = dataEditCenter!.phone;
    centerAddressController.text = dataEditCenter!.address;
    centerEmailController.text = dataEditCenter!.email;
    centerDateController.text = dataEditCenter!.dateAdding;
    update();
  }

  Future<void> deleteCenter(String centerId) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف المركز؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        var response = await centerData.deleteCenter(centerId);
        if (response['status'] == 'success') {
          Get.back(); // إغلاق حوار الحذف
          Get.snackbar(
            "نجاح",
            "تم حذف المركز بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchCenters(); // تحديث القائمة بعد الحذف
        } else {
          Get.snackbar(
            "خطأ",
            "لم يتم حذف المركز. حاول مرة أخرى.",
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
}
