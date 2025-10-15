import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_quran/center&school/data/model/school_model.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/login/data/login_data.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/handingdatacontroller.dart';
import '../data/model/sub_model.dart';
import '../data/sub_data.dart';

class SubscriptionController extends GetxController {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController paymentDateController = TextEditingController();
  final TextEditingController statusPaymentController = TextEditingController();
  final TextEditingController statusController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  RxString btnAddText = "أضافة".obs;
  RxString selectSchool = "".obs;
  RxString stateSup = "".obs;
  RxBool isPaid = false.obs;
  List<SchoolModel> schools = <SchoolModel>[].obs;
  late MyServices myServices;

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  SubscriptionData subscriptionData;

  SubscriptionController()
      : subscriptionData = SubscriptionData(Get.put(Crud()));

  RxList<SubscriptionModel> subscriptions = <SubscriptionModel>[].obs;
  var selectedSubscriptionId = ''.obs;
  StatusRequest statusRequest = StatusRequest.none;
  SubscriptionModel? dataEditSubscription;

  newAdding() {
    dataEditSubscription = null;
    startDateController.clear();
    endDateController.clear();
    amountController.clear();
    paymentDateController.clear();
    statusPaymentController.clear();
    statusController.clear();
    notesController.clear();
    selectSchool.value = "";
    btnAddText.value = "أضافة";
    update();
  }

  @override
  void onInit() {
    super.onInit();
    fetchSubscriptions();
  }

  Future<void> getDataSub(String schoolId, SharedPreferences prefs) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await subscriptionData.getDataSub(schoolId);

    if (response['status'] == 'success') {
      var singleData = response['data'] as Map<String, dynamic>;

      subscriptions.assignAll([SubscriptionModel.fromJson(singleData)]);

      if (subscriptions.isNotEmpty) {
        String endDate = subscriptions.first.endDate ?? "";
        await prefs.setString("subscriptionEndDate", endDate);
        print(
            "تم تخزين تاريخ الانتهاء: ${prefs.getString("subscriptionEndDate")}");
      } else {
        print("لا توجد اشتراكات متاحة لتخزين تاريخ الانتهاء.");
      }

      statusRequest = StatusRequest.success;
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل الاشتراكات.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  Future<void> fetchSubscriptions() async {
    statusRequest = StatusRequest.loading;
    update();

    var response2 = await LoginData(Crud()).getSchools();
    if (response2['status'] == 'success') {
      schools.assignAll(
        (response2['data'] as List)
            .map((data) => SchoolModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل قائمة المدارس .",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    var response = await subscriptionData.getSubscriptions();
    if (response['status'] == 'success') {
      subscriptions.assignAll(
        (response['data'] as List)
            .map((data) => SubscriptionModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل الاشتراكات.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  // تحديد التاريخ
  Future<void> selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime now = DateTime.now();
    DateTime lastDate =
        DateTime(now.year + 20, now.month, now.day); // 20 سنة بعد اليوم

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: lastDate,
    );

    if (pickedDate != null) {
      controller.text = "${pickedDate.toLocal()}".split(' ')[0]; // صيغة التاريخ
    }
  }

  // إضافة اشتراك
  Future<void> addSubscription() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await subscriptionData.postSubscription(
        selectSchool.value,
        startDateController.text,
        endDateController.text,
        amountController.text,
        paymentDateController.text,
        isPaid.value ? "paid" : "unpaid",
        "1",
        notesController.text,
      );
      newAdding();
      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم إضافة الاشتراك بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchSubscriptions();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء إضافة الاشتراك.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء إضافة الاشتراك. حاول مرة أخرى.",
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

  // إضافة أو تعديل الاشتراك
  Future<void> addOrEdit() async {
    if (dataEditSubscription == null) {
      addSubscription();
    } else {
      editSubscription(dataEditSubscription!);
      dataEditSubscription = null;
      btnAddText.value = "أضافة";
      print("----------edit------");
    }
  }

  // تعديل الاشتراك
  Future<void> editSubscription(SubscriptionModel subscription) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      var response = await subscriptionData.editSubscription(
          subscription.id,
          subscription.schoolId,
          startDateController.text,
          endDateController.text,
          amountController.text,
          paymentDateController.text,
          isPaid.value ? "paid" : "unpaid",
          stateSup.value,
          notesController.text);

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          newAdding();
          Get.snackbar(
            "نجاح",
            "تم تعديل الاشتراك بنجاح",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchSubscriptions();
        } else if (response['status'] == 'error') {
          Get.defaultDialog(
            title: "تحذير",
            middleText: response['message'] ?? "حدث خطأ أثناء تعديل الاشتراك.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء تعديل الاشتراك.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء تعديل الاشتراك. حاول مرة أخرى.",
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

  // تعديل بيانات الاشتراك
  void editDataSubscription(SubscriptionModel subscription) {
    dataEditSubscription = subscription;
    startDateController.text = dataEditSubscription!.startDate;
    endDateController.text = dataEditSubscription!.endDate;
    amountController.text = dataEditSubscription!.amount.toString();
    paymentDateController.text = dataEditSubscription!.paymentDate;
    isPaid.value = dataEditSubscription!.statusPayment == "paid" ? true : false;
    stateSup.value = dataEditSubscription!.status;
    notesController.text = dataEditSubscription!.notes;
    selectSchool.value = dataEditSubscription!.schoolId;
    btnAddText.value = "تعديل";
    update();
  }

  // حذف الاشتراك
  Future<void> deleteSubscription(String subscriptionId) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف الاشتراك؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        var response =
            await subscriptionData.deleteSubscription(subscriptionId);
        if (response['status'] == 'success') {
          Get.back(); // إغلاق حوار الحذف
          Get.snackbar(
            "نجاح",
            "تم حذف الاشتراك بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchSubscriptions();
          update(); // تحديث القائمة بعد الحذف
        } else {
          Get.snackbar(
            "خطأ",
            "لم يتم حذف الاشتراك. حاول مرة أخرى.",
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
