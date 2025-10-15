import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/center&school/data/model/identity_model.dart';

import 'package:system_quran/center&school/data/model/sociol_model.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/linkapi.dart';

import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/handingdatacontroller.dart';
import '../../sqldata/function/fun_storage.dart';
import '../data/model/teacher_model.dart';
import '../data/techer_data.dart';

class TeacherController extends GetxController {
  final TextEditingController teacherNameController = TextEditingController();

  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController identityNumController = TextEditingController();
  final TextEditingController qualificationController = TextEditingController();
  final TextEditingController qualificationDateController =
      TextEditingController();
  final TextEditingController childrenCountController = TextEditingController();
  final TextEditingController lastJobController = TextEditingController();
  final TextEditingController workAddressController = TextEditingController();
  final TextEditingController homeAddressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  RxBool gender = true.obs;
  RxBool canAddStudents = false.obs;
  RxList<TeacherModel> teachers = <TeacherModel>[].obs;
  TeacherData teacherData;
  final List<IdentityTypeModel> ident = [
    IdentityTypeModel(id: '1', name: 'البطاقة الشخصية'),
    IdentityTypeModel(id: '2', name: 'جواز السفر'),
    IdentityTypeModel(id: '3', name: 'انتخابية'),
    IdentityTypeModel(id: '4', name: 'رقم جلوس'),
    IdentityTypeModel(id: '5', name: ' جامعية'),
    IdentityTypeModel(id: '6', name: ' غير'),
  ];
  final List<SocialStatusModel> social = [
    SocialStatusModel(id: '1', status: 'متزوج'),
    SocialStatusModel(id: '2', status: 'عازب'),
    SocialStatusModel(id: '3', status: 'خاطب'),
    SocialStatusModel(id: '4', status: 'مطلق'),
    SocialStatusModel(id: '5', status: 'ماته زوجته'),
    SocialStatusModel(id: '6', status: 'غير'),
  ];
  RxString? selectedIdentityId = ''.obs;
  RxString? selectedSocialId = ''.obs;
  GlobalKey<FormState> formState = GlobalKey<FormState>();
  TeacherModel? dataEditTeacher;
  StatusRequest statusRequest = StatusRequest.none;
  File? myFile;
  RxString btnAddText = "أضافة".obs;
  var selectedImage = ''.obs;
  TeacherController() : teacherData = TeacherData(Get.put(Crud()));
  MyServices myServices = Get.find();
  final InternetChecker internetChecker = Get.find<InternetChecker>();

  @override
  void onInit() {
    fetchTeachers();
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
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة المدرسين.");
      fetchTeachers();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة المدرسين.");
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

  Future<void> fetchTeachers() async {
    statusRequest = StatusRequest.loading;
    update();

    // محاولة جلب البيانات من الذاكرة المحلية أولاً
    var localTeachers = await teacherData.getTeachersFromLocal();
    teachers.assignAll(
      localTeachers.map((data) => TeacherModel.fromJson(data)).toList(),
    );

    // التحقق من وجود اتصال بالإنترنت
    bool isConn = await checkInternet();
    if (isConn) {
      var response = await teacherData.getTeachers();

      if (response is Map && response['status'] == 'success') {
        var data = response['data'];
        if (data is List) {
          try {
            var teacherData = data.cast<Map<String, dynamic>>();
            teachers.assignAll(
              data.map((data) => TeacherModel.fromJson(data)).toList(),
            );

            // حفظ البيانات المحلية بعد جلبها من الخادم
            // await _saveTeachersLocally(teacherData);
            await FunStorage().saveDataWithCheck(
              "teacher",
              teacherData,
              ["id"],
            );
          } catch (e) {
            print('Error processing teacher data: $e');
            Get.snackbar(
              "خطأ",
              "حدث خطأ أثناء معالجة البيانات.$e",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          Get.snackbar(
            "خطأ",
            "تنسيق بيانات المدرسين غير صحيح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          "خطأ",
          "لم يتم تحميل المدرسين.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // في حالة عدم وجود اتصال بالإنترنت، يمكنك إظهار رسالة أو التعامل مع الحالة بشكل آخر
      // Get.snackbar(
      //   "خطأ",
      //   "لا يوجد اتصال بالإنترنت.",
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
    }

    statusRequest = StatusRequest.success;
    update();
  }

// formState.currentState!.validate(
  Future<void> addTeacher() async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      if (myFile == null) {
        Get.snackbar(
          "خطأ",
          "يرجى اختيار صورة الأستاذ.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      var response = await teacherData.postRequestWithFail(
          AppLink.addTecher,
          {
            'teacher_name': teacherNameController.text,
            'gender': gender.value == true ? "1" : "0",
            'can_add_students': canAddStudents.value == true ? "1" : "0",
            'date_of_birth': dateOfBirthController.text,
            'identity_type': selectedIdentityId!.value,
            'identity_num': identityNumController.text,
            'qualification': qualificationController.text,
            'qualification_date': qualificationDateController.text,
            'scoil_state': selectedSocialId!.value,
            'children_count': childrenCountController.text,
            'work_address': workAddressController.text,
            'home_address': homeAddressController.text,
            'last_job': lastJobController.text,
            'phone': phoneController.text,
            'teacher_image': selectedImage.value,
            'school_ID': myServices.sharedPreferences.getString("schoolId"),
            'school_Name_Quran':
                myServices.sharedPreferences.getString("schoolName"),
          },
          myFile!);

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response is Map && response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم إضافة المدرس بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          clearForm();
          await fetchTeachers();
        } else {
          Get.snackbar('خطأ', "${response['message']}",
              backgroundColor: Colors.amber,
              duration: const Duration(seconds: 4));
          statusRequest = StatusRequest.failure;
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء إضافة المدرس. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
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
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> addOrEdit() async {
    if (dataEditTeacher == null) {
      addTeacher();
    } else {
      editTeacher(dataEditTeacher!);
    }
  }

  Future<void> editTeacher(TeacherModel teacher) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      var response;
      if (myFile == null) {
        print("Gender Sent: ${gender.value == true ? "1" : "0"}");
        response = await teacherData.editPostData(
            teacher.id,
            teacherNameController.text,
            gender.value ? "1" : "0",
            canAddStudents.value ? "1" : "0",
            dateOfBirthController.text,
            selectedIdentityId!.value,
            identityNumController.text,
            qualificationController.text,
            qualificationDateController.text,
            selectedSocialId!.value,
            childrenCountController.text,
            lastJobController.text,
            workAddressController.text,
            homeAddressController.text,
            phoneController.text,
            selectedImage.value,
            myServices.sharedPreferences.getString("schoolId").toString(),
            myServices.sharedPreferences.getString("schoolName").toString());
      } else {
        response = await teacherData.postRequestWithFail(
            AppLink.editTecher,
            {
              "teacher_id": teacher.id,
              'teacher_name': teacherNameController.text,
              'gender': gender.value == true ? "1" : "0",
              'can_add_students': canAddStudents.value == true ? "1" : "0",
              'date_of_birth': dateOfBirthController.text,
              'identity_type': selectedIdentityId!.value,
              'identity_num': identityNumController.text,
              'qualification': qualificationController.text,
              'qualification_date': qualificationDateController.text,
              'scoil_state': selectedSocialId!.value,
              'children_count': childrenCountController.text,
              'work_address': workAddressController.text,
              'home_address': homeAddressController.text,
              'last_job': lastJobController.text,
              'phone': phoneController.text,
              'teacher_image': teacher.teacherImage,
              'school_ID': myServices.sharedPreferences.getString("schoolId"),
              'school_Name_Quran':
                  myServices.sharedPreferences.getString("schoolName"),
            },
            myFile!);
      }

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          dataEditTeacher = null;
          btnAddText.value = "أضافة";
          Get.snackbar(
            "نجاح",
            "تم تعديل المدرس بنجاح",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          clearForm();
          await fetchTeachers();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء تعديل المدرس.",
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
          "حدث خطأ أثناء تعديل المدرس. حاول مرة أخرى.",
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
    dataEditTeacher = null;
    teacherNameController.clear();
    dateOfBirthController.clear();
    selectedIdentityId!.value = "";
    selectedSocialId!.value = "";
    identityNumController.clear();
    qualificationController.clear();
    qualificationDateController.clear();
    selectedImage.value = "";
    childrenCountController.clear();
    lastJobController.clear();
    workAddressController.clear();
    homeAddressController.clear();
    myFile = null;
    phoneController.clear();
    canAddStudents.value = false;
    btnAddText.value = "أضافة";
    update();
  }

  void editDataTeacher(TeacherModel teacher) {
    statusRequest == StatusRequest.loading;
    update();
    btnAddText.value = "تعديل";
    dataEditTeacher = teacher;
    canAddStudents.value = teacher.canAddStudents == "1" ? true : false;
    teacherNameController.text = teacher.name;
    gender.value = teacher.gender == "1" ? true : false;
    dateOfBirthController.text = teacher.dateOfBirth;
    selectedIdentityId!.value = teacher.identityId; // تعيين هوية المدرس
    identityNumController.text = teacher.identityNum;
    qualificationController.text = teacher.qualification;
    qualificationDateController.text = teacher.qualificationDate;
    selectedSocialId!.value = teacher.scoilState; // تعيين الحالة الاجتماعية
    childrenCountController.text = teacher.childrenCount.toString();
    lastJobController.text = teacher.lastJob;
    workAddressController.text = teacher.workAddress;
    homeAddressController.text = teacher.homeAddress;
    phoneController.text = teacher.phone;
    if (teacher.teacherImage.isNotEmpty) {
      selectedImage.value = teacher.teacherImage;
      statusRequest == StatusRequest.success;
    } else {
      selectedImage.value = '';
      statusRequest == StatusRequest.serverException;
    }

    update();
  }

  Future<void> deleteTeacher(String teacherId, String imageName) async {
    bool isConn = await checkInternet();
    if (isConn) {
      Get.defaultDialog(
        title: "تحذير",
        middleText: "هل تريد الاستمرار في حذف المدرس؟",
        textConfirm: "موافق",
        textCancel: "إلغاء",
        onConfirm: () async {
          var response = await teacherData.deleteTeacher(teacherId, imageName);
          if (response is Map) {
            if (response['status'] == 'success') {
              Get.back();
              Get.defaultDialog(
                title: "نجاح",
                middleText: "تم حذف المدرس بنجاح!",
                textConfirm: "موافق",
                backgroundColor: Colors.green,
                onConfirm: () {
                  Get.back();
                },
              );
              await fetchTeachers(); // تحديث البيانات
            } else if (response['status'] == 'failure' &&
                response['message'] == "لم يتم العثور على الصورة.") {
              // إذا لم يتم العثور على الصورة، أطلب تأكيد الحذف بدون صورة
              Get.defaultDialog(
                title: "تحذير",
                middleText:
                    "لم يتم العثور على صورة لهذا المدرس، هل تريد الاستمرار بالحذف؟",
                textConfirm: "نعم، احذف المدرس",
                textCancel: "إلغاء",
                onConfirm: () async {
                  var deleteResponse =
                      await teacherData.deleteTeacher(teacherId, "");
                  if (deleteResponse is Map &&
                      deleteResponse['status'] == 'success') {
                    Get.back();
                    Get.back();
                    Get.snackbar("نجاح", "تم حذف المدرس بنجاح!",
                        backgroundColor: Colors.green, colorText: Colors.white);
                    await fetchTeachers();
                  } else {
                    Get.snackbar("خطأ", "حدث خطأ أثناء حذف المدرس.",
                        backgroundColor: Colors.red, colorText: Colors.white);
                  }
                },
                onCancel: () {
                  Get.back();
                },
              );
            } else {
              Get.snackbar(
                "خطأ",
                "لم يتم حذف المدرس. حاول مرة أخرى.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          } else {
            Get.snackbar(
              "خطأ",
              "خطأ في البيانات العائدة من قاعدة البيانات.",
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
    } else {
      Get.snackbar('خطأ', "يجب توفر الاتصال بالإنترنت لحذف المدرس.");
    }
    clearForm();
  }

  Future<File> compressImage(File imageFile) async {
    // قراءة الصورة الأصلية
    Uint8List imageBytes = await imageFile.readAsBytes();

    // فك تشفير الصورة باستخدام مكتبة image
    final img.Image? image = img.decodeImage(imageBytes);

    if (image == null) {
      throw Exception("تعذر قراءة الصورة. تحقق من صحة الملف.");
    }

    // تحديد الجودة المطلوبة (يمكن تعديلها حسب الحاجة)
    int quality = 80; // جودة الصورة بعد الضغط

    // ضغط الصورة مع التأكد من أن الحجم أقل من 2 ميجابايت
    Uint8List compressedBytes =
        Uint8List.fromList(img.encodeJpg(image, quality: quality));

    // كتابة الصورة المضغوطة إلى ملف جديد
    File compressedFile = File(imageFile.path);
    await compressedFile.writeAsBytes(compressedBytes);

    // التحقق من حجم الصورة
    if (compressedFile.lengthSync() > 2 * 1024 * 1024) {
      // إذا كانت الصورة أكبر من 2 ميجابايت، يمكن تقليل الجودة أكثر
      quality = 70; // أو أي قيمة أخرى
      compressedBytes =
          Uint8List.fromList(img.encodeJpg(image, quality: quality));
      await compressedFile.writeAsBytes(compressedBytes);
    }

    return compressedFile;
  }
}
