import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/core/service/services.dart';
import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/handingdatacontroller.dart';
import '../../sqldata/function/fun_storage.dart';
import '../data/model/parent_model.dart';
import '../data/parent_data.dart';

class ParentController extends GetxController {
  final TextEditingController parentNameController = TextEditingController();
  final TextEditingController workController = TextEditingController();
  final TextEditingController addressWorkController = TextEditingController();
  final TextEditingController addressHomeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController secondaryPhoneController =
      TextEditingController();
  RxString btnText = "أضافة".obs;
  RxList<ParentModel> parents = <ParentModel>[].obs;
  RxList<ParentModel> filteredParents = <ParentModel>[].obs;
  ParentData parentData;
  MyServices myServices = Get.find();
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  ParentModel? dataEditParent;
  StatusRequest statusRequest = StatusRequest.none;
  final ScrollController scrollController = ScrollController();

  void scrollToTop() {
    scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  ParentController() : parentData = ParentData(Get.put(Crud()));
  void filterParents(String query) {
    if (query.isEmpty) {
      filteredParents.assignAll(parents);
    } else {
      filteredParents.value = parents.where((parent) {
        return parent.parentName.contains(query); // التصفية حسب الاسم
      }).toList();
    }
    update(); // تحديث الواجهة بعد التصفية
  }

  @override
  void onInit() async {
    Future.delayed(Duration(milliseconds: 500));

    await fetchParents();

    super.onInit();
  }

  Future<void> fetchParents() async {
    statusRequest = StatusRequest.loading;
    update();

    try {
      // جلب البيانات المحلية أولاً
      var localParents = await parentData.getParentsFromLocal();

      parents.assignAll(
        localParents.map((data) => ParentModel.fromJson(data)).toList(),
      );
      filteredParents.assignAll(parents);

      // التحقق من الاتصال بالإنترنت
      bool isConnected = await checkInternet();
      if (isConnected) {
        var response = await parentData.getParents(
          myServices.sharedPreferences.getString("schoolId").toString(),
        );

        if (response is Map && response['status'] == 'success') {
          var data = response['data'];

          if (data is List) {
            try {
              var parentsData = data.cast<Map<String, dynamic>>();

              // تحديث القوائم
              parents.assignAll(
                parentsData.map((data) => ParentModel.fromJson(data)).toList(),
              );
              filteredParents.assignAll(parents);

              // حفظ البيانات محلياً مع التحقق من التكرارات
              await FunStorage().saveDataWithCheck(
                "parents",
                parentsData,
                ["PARENT_ID"], // استخدام المعرف كمعيار للتحقق من التكرار
              );
            } catch (e) {
              print('Error processing parents data: $e');
              Get.snackbar(
                "خطأ",
                "حدث خطأ أثناء معالجة بيانات أولياء الأمور",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          } else {
            print('Expected parents data to be List, got ${data.runtimeType}');
            Get.snackbar(
              "تحذير",
              "تنسيق بيانات أولياء الأمور غير صحيح",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
          }
        } else {
          Get.snackbar(
            "تحذير",
            "لم يتم تحديث بيانات أولياء الأمور من الخادم",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
        }
      } else {
        // لا يوجد اتصال - الاكتفاء بالبيانات المحلية
        Get.snackbar(
          "ملاحظة",
          "يتم عرض البيانات المحلية لعدم وجود اتصال بالإنترنت",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error in fetchParents: $e');
      Get.snackbar(
        "خطأ",
        "حدث خطأ غير متوقع أثناء جلب بيانات أولياء الأمور",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      statusRequest = StatusRequest.success;
      update();
    }
  }

  Future<void> addParent(bool? goFotStudent) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      try {
        var response = await parentData.postData(
          parentNameController.text,
          workController.text,
          addressWorkController.text,
          addressHomeController.text,
          phoneController.text,
          secondaryPhoneController.text,
          myServices.sharedPreferences.getString("schoolId").toString(),
        );

        statusRequest = handlingData(response);
        if (StatusRequest.success == statusRequest) {
          if (response is Map && response['status'] == 'success') {
            Get.snackbar(
              "نجاح",
              "تم إضافة ولي الأمر بنجاح!",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            clearForm();

            if (goFotStudent == true && parents.isNotEmpty) {
              Navigator.of(Get.context!).pop(parents.last.parentId);
            } else {
              await fetchParents();
            }
          } else {
            String errorMessage =
                response['message'] ?? "حدث خطأ أثناء الإضافة.";
            Get.snackbar(
              "خطأ",
              errorMessage,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          Get.snackbar(
            "خطأ",
            "حدث خطأ أثناء الإضافة. حاول مرة أخرى.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        print("خطأ أثناء إضافة ولي الأمر: $e");
        Get.snackbar(
          "خطأ",
          "حدث خطأ غير متوقع: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        statusRequest = StatusRequest.success;
        update();
      }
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

  Future<void> addOrEdit(bool? goForStudent) async {
    if (dataEditParent == null) {
      await addParent(goForStudent);
      await fetchParents(); // Ensure data is updated before navigating back

      if (goForStudent == true) {
        await Future.delayed(const Duration(
            milliseconds: 500)); // Optional delay for smoother UX
        Get.back(
            result: parents.lastOrNull!.parentId); // Send the last parent ID
      }
    } else {
      await editParent(dataEditParent!);
    }
    btnText.value = "أضافة";
  }

  Future<void> editParent(ParentModel parent) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      var response = await parentData.editPostData(
          parent.parentId,
          parentNameController.text,
          workController.text,
          addressWorkController.text,
          addressHomeController.text,
          phoneController.text,
          secondaryPhoneController.text,
          myServices.sharedPreferences.getString("schoolId").toString());

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم تعديل ولي الأمر بنجاح",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          dataEditParent = null;
          clearForm();
          await fetchParents();
        } else {
          Get.defaultDialog(
            titleStyle: const TextStyle(fontWeight: FontWeight.w800),
            middleTextStyle: const TextStyle(
                fontWeight: FontWeight.w800, color: Colors.white),
            backgroundColor: AppColor.primaryColor,
            buttonColor: AppColor.primaryColor2,
            title: "تحذير",
            middleText: "قم بتعديل البيانات المطلوبة",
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
          "حدث خطأ أثناء تعديل ولي الأمر. حاول مرة أخرى.",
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

  void clearForm() {
    dataEditParent = null;
    parentNameController.clear();
    workController.clear();
    addressWorkController.clear();
    addressHomeController.clear();
    phoneController.clear();
    secondaryPhoneController.clear();
  }

  void editDataParent(ParentModel parent) {
    dataEditParent = parent;
    parentNameController.text = parent.parentName;
    workController.text = parent.work;
    addressWorkController.text = parent.addressWork;
    addressHomeController.text = parent.addressHome;
    phoneController.text = parent.tel;
    secondaryPhoneController.text = parent.tel2!;
    btnText.value = "تعديل";
    update();
  }

  var loadingDelete = false.obs;
  Future<void> deleteParent(String parentId) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف ولي الأمر؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        loadingDelete.value = true; // إظهار دائرة التحميل
        var response = await parentData.deleteParent(parentId);

        loadingDelete.value = false; // إخفاء دائرة التحميل

        if (response['status'] == 'success') {
          Get.back(); // إغلاق حوار التأكيد
          Get.defaultDialog(
            title: "نجاح",
            middleText: "تم حذف ولي الأمر بنجاح!",
            textConfirm: "موافق",
            backgroundColor: Colors.green,
            onConfirm: () {
              Get.back();
            },
          );
          await fetchParents(); // تحديث قائمة أولياء الأمور
        } else {
          Get.snackbar(
            "خطأ",
            "لم يتم حذف ولي الأمر. حاول مرة أخرى.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      },
      onCancel: () {
        // Get.back();
      },
      barrierDismissible: false,
      content: Obx(() => loadingDelete.value
          ? const Center(
              child: CircularProgressIndicator()) // عرض دائرة التحميل
          : const Text(
              "هل تريد الاستمرار في حذف ولي الأمر؟")), // إخفاؤها إذا لم يكن هناك تحميل
    );
  }
}
