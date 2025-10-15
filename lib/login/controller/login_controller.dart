import 'dart:async';
import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/center&school/data/model/school_model.dart';
import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/routes.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/handingdatacontroller.dart';
import '../../core/function/save_token.dart';
import '../../core/service/services.dart';
import '../../core/services/biometric_auth_service.dart';
import '../data/login_data.dart';

abstract class LoginController extends GetxController {
  login(String username, String password);
  goToSingeUp();
  goToForgetPassword();
}

class LoginControllerImp extends LoginController {
  final InternetChecker internetChecker = Get.find<InternetChecker>(); // استخدام InternetChecker كخدمة مركزية
  late TextEditingController email = TextEditingController();
  late TextEditingController password = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController schoolPhoneController = TextEditingController();
  LoginData loginData = LoginData(Crud());
  bool showPass = true;
  MyServices myServices = Get.find();
  StatusRequest statusRequest = StatusRequest.none;
  StatusRequest statusRequest2 = StatusRequest.none;
  RxString selectSchool = "".obs;
  List<SchoolModel> schools = <SchoolModel>[].obs;

  // إضافة خدمة البصمة
  final BiometricAuthService biometricAuthService = BiometricAuthService();
  final RxBool isBiometricAvailable = false.obs;

  final RxBool isBiometricEnabled = false.obs;

  void showPassword() {
    showPass = !showPass;
    update();
  }

  GlobalKey<FormState> formState1 = GlobalKey<FormState>();

  @override
  @override
  Future<void> login(
    String username,
    String password, {
    bool skipValidation = false,
    int retryCount = 0, // عدد المحاولات
  }) async {
    // إذا لم نُمرّر skipValidation نتحقق من صحة الفورم
    if (!skipValidation) {
      if (formState1.currentState == null || !formState1.currentState!.validate()) {
        return;
      }
    }

    statusRequest = StatusRequest.loading;
    update();

    try {
      var response = await loginData.login(username, password).timeout(const Duration(seconds: 8), onTimeout: () {
        throw TimeoutException("Timeout");
      });

      statusRequest = handlingData(response);

      if (statusRequest == StatusRequest.success) {
        if (response['status'] == "success") {
          /// نجاح تسجيل الدخول
          await handleSuccessLogin(response);

          Map<String, String?> existingCredentials = await biometricAuthService.getBiometricCredentials();
          String? existingUsername = existingCredentials['username'];

          // التحقق إذا كان هناك حساب آخر مختلف
          if (existingUsername != null && existingUsername.isNotEmpty && existingUsername != email.text) {
            bool? confirm = await Get.dialog<bool>(
                  AlertDialog(
                    title: const Text('تغيير حساب البصمة'),
                    content: Text('يوجد حساب محفوظ للبصمة: $existingUsername\nهل ترغب في استبداله بالحساب الحالي؟'),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(result: false),
                        child: const Text('إلغاء'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await saveBiometricLogin();
                          Get.back(result: true);
                        },
                        child: const Text(
                          'تحديث',
                          style: TextStyle(color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                ) ??
                false;

            if (!confirm) {
              return;
            }
          }

          if (isBiometricAvailable.value && !isBiometricEnabled.value) {
            Future.delayed(Duration(seconds: 1), () {
              AwesomeDialog(
                context: Get.context!,
                dialogType: DialogType.question,
                animType: AnimType.scale,
                title: 'تفعيل تسجيل الدخول بالبصمة',
                desc: 'هل ترغب في تفعيل تسجيل الدخول بالبصمة للمرات القادمة؟',
                btnOkText: 'نعم',
                btnOkOnPress: () async {
                  await saveBiometricLogin();
                },
                btnCancelText: 'لا',
                btnCancelOnPress: () {},
              ).show();
            });
          }
        } else {
          handleError(response);
        }
      } else {
        handleFailure(response);
      }
    } catch (e) {
      /// لو فشل بسبب ضعف النت أو timeout
      if (retryCount < 2) {
        // إعادة المحاولة بعد ثانيتين
        await Future.delayed(const Duration(seconds: 2));
        await login(username, password, skipValidation: true, retryCount: retryCount + 1);
        return;
      } else {
        // بعد 3 محاولات (الأصل + مرتين) يرجع فشل
        Get.snackbar(
          "خطأ",
          "فشل تسجيل الدخول بعد عدة محاولات. تحقق من اتصالك بالإنترنت.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        statusRequest = StatusRequest.failure;
      }
    }

    update();
  }

  @override
  void onInit() {
    super.onInit();

    fetchSchools(); // جلب البيانات عند بدء التشغيل

    // تهيئة خدمة البصمة
    _initBiometricAuth();

    internetChecker.registerCallback(_handleInternetChange);
  }

  // تهيئة خدمة البصمة والتحقق من توفرها
  Future<void> _initBiometricAuth() async {
    await biometricAuthService.init();
    isBiometricAvailable.value = biometricAuthService.isAvailable.value;
    isBiometricEnabled.value = biometricAuthService.isEnabled.value;

    // لن يتم عرض مربع حوار البصمة تلقائيًا عند بدء التشغيل
    // ولكن سيظل الزر متاحًا للمستخدم إذا أراد استخدام البصمة
  }

  // تنفيذ المصادقة بالبصمة
  Future<void> authenticateWithBiometrics() async {
    print("بدء المصادقة بالبصمة...");

    // التحقق من أن البصمة مفعلة في الإعدادات
    bool isEnabled = await biometricAuthService.isBiometricEnabled();
    if (!isEnabled) {
      print("البصمة غير مفعلة في الإعدادات!");
      Get.snackbar(
        'البصمة غير مفعلة',
        'يرجى تسجيل الدخول أولاً ثم تفعيل خاصية البصمة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.withOpacity(0.7),
      );
      return;
    }

    // التحقق من توفر البصمة في الجهاز
    if (!biometricAuthService.isAvailable.value) {
      print("البصمة غير متوفرة في هذا الجهاز!");
      Get.snackbar(
        'البصمة غير مدعومة',
        'جهازك لا يدعم المصادقة بالبصمة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
      return;
    }

    if (await biometricAuthService.authenticate()) {
      print("تمت المصادقة بالبصمة بنجاح!");

      // استرجاع بيانات الدخول المحفوظة
      Map<String, String?> credentials = await biometricAuthService.getBiometricCredentials();
      String? username = credentials['username'];
      String? password = credentials['password'];

      print(
          "بيانات المستخدم المسترجعة - اسم المستخدم: ${username != null ? 'موجود' : 'غير موجود'}, كلمة المرور: ${password != null ? 'موجودة' : 'غير موجودة'}");

      if (username != null && password != null && username.isNotEmpty && password.isNotEmpty) {
        // تعبئة بيانات الدخول
        print("تعبئة بيانات الدخول تلقائياً...");
        email.text = username;
        this.password.text = password;
        // محاولة تسجيل الدخول تلقائيًا
        login(username, password);
      } else {
        print("لم يتم العثور على بيانات محفوظة صالحة للبصمة!");
        Get.snackbar(
          'خطأ في بيانات البصمة',
          'لم يتم العثور على بيانات الدخول المحفوظة للبصمة. يرجى تسجيل الدخول يدوياً ثم إعادة تفعيل البصمة',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.7),
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
        // محاولة إعادة ضبط حالة البصمة
        await biometricAuthService.clearBiometricCredentials();
      }
    } else {
      print("فشلت المصادقة بالبصمة - تم رفض المستخدم أو حدث خطأ");
    }
  }

  // حفظ بيانات تسجيل الدخول للاستخدام المستقبلي بالبصمة
  Future<void> saveBiometricLogin() async {
    if (isBiometricAvailable.value && email.text.isNotEmpty && password.text.isNotEmpty) {
      await biometricAuthService.saveBiometricCredentials(email.text, password.text);
      isBiometricEnabled.value = true;

      // تفعيل البصمة ولكن بدون عرضها تلقائيًا عند بدء التطبيق
      await myServices.sharedPreferences.setBool("show_biometric_prompt_on_start", false);

      // تحقق من أن البيانات تم حفظها بنجاح
      Map<String, String?> savedCredentials = await biometricAuthService.getBiometricCredentials();
      if (savedCredentials['username'] != null && savedCredentials['password'] != null) {
        Get.snackbar(
          'تم تفعيل البصمة',
          'يمكنك الآن تسجيل الدخول باستخدام البصمة من خلال زر البصمة',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'خطأ',
          'لم يتم حفظ بيانات الدخول للبصمة بشكل صحيح',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.7),
          colorText: Colors.white,
        );
      }
    } else {
      Get.snackbar(
        'تحذير',
        'يجب إدخال اسم المستخدم وكلمة المرور أولاً',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber,
        colorText: Colors.black,
      );
    }
  }

  // إلغاء تسجيل الدخول بالبصمة
  Future<void> disableBiometricLogin() async {
    await biometricAuthService.clearBiometricCredentials();
    isBiometricEnabled.value = false;

    // إلغاء عرض موجه البصمة تلقائيًا
    await myServices.sharedPreferences.setBool("show_biometric_prompt_on_start", false);

    Get.snackbar(
      'تم إلغاء تفعيل البصمة',
      'تم إلغاء تسجيل الدخول بالبصمة بنجاح',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة اللوجن.");
      fetchSchools();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة اللوجن.");
    }
  }

  @override
  goToSingeUp() {
    // Get.offNamed(AppRoutes.singeUp);
  }

  @override
  goToForgetPassword() {
    // Get.toNamed(AppRoutes.forgetpassword);
  }
  Future<void> handleSuccessLogin(Map<String, dynamic> response) async {
    var userData = response['userData'];
    myServices.sharedPreferences.setString("username", userData["name"]);
    myServices.sharedPreferences.setString("role", response['role']);
    myServices.sharedPreferences.setString("step", "2");

    // إذا كان الدور Admin لا يتم التحقق من الاشتراك
    if (response['role'] != "Admin") {
      if (response['subscriptionEndDate'] != null && response['subscriptionEndDate'].isNotEmpty) {
        String subscriptionEndDate = response['subscriptionEndDate'];
        myServices.sharedPreferences.setString("subscriptionEndDate", subscriptionEndDate);

        // التحقق من انتهاء الاشتراك
        DateTime endDate = DateTime.parse(subscriptionEndDate);
        DateTime today = DateTime.now();
        if (today.isAfter(endDate)) {
          // إذا انتهى الاشتراك
          // if (Get.context != null) {
          //   await showDialog(
          //     context: Get.context!,
          //     barrierDismissible:
          //         false, // يمنع إغلاق الحوار بالنقر خارج الصندوق
          //     builder: (BuildContext context) {
          //       return AlertDialog(
          //         title: const Text('الاشتراك منتهي'),
          //         content: const Text('يرجى تجديد الاشتراك للمتابعة.'),
          //         actions: [
          //           TextButton(
          //             onPressed: () {
          //               print("انتقال إلى صفحة تجديد الاشتراك");
          //               Get.offAllNamed(AppRoutes
          //                   .renewSubscriptionScreen); // الانتقال إلى صفحة التجديد
          //             },
          //             child: const Text(
          //               "تجديد الاشتراك",
          //               style: TextStyle(color: Colors.red),
          //             ),
          //           ),
          //           TextButton(
          //             onPressed: () {
          //               Get.back(); // العودة إلى الشاشة السابقة
          //             },
          //             child: const Text(
          //               "لاحقًا",
          //               style: TextStyle(color: Colors.grey),
          //             ),
          //           ),
          //         ],
          //       );
          //     },
          //   );
          //   return; // إيقاف التنفيذ بعد عرض الحوار
          // }
        }

        Duration difference = endDate.difference(today);
        if (difference.inDays <= 5) {
          if (Get.context != null) {
            await AwesomeDialog(
              context: Get.context!,
              dialogType: DialogType.warning,
              animType: AnimType.bottomSlide,
              title: 'تنبيه انتهاء الاشتراك',
              desc: 'تبقى ${difference.inDays} يوم/أيام لانتهاء الاشتراك.',
              btnOkText: "تجديد الآن",
              btnOkOnPress: () {
                print("انتقال إلى صفحة تجديد الاشتراك");
                Get.toNamed(AppRoutes.renewSubscriptionScreen);
              },
              btnOkColor: Colors.orange,
              btnOkIcon: Icons.autorenew,
              btnCancelText: "حسناَ",
              btnCancelOnPress: () {
                Get.back(); // العودة إلى الشاشة السابقة
              },
              btnCancelColor: Colors.red,
            ).show();
          }
        }
      }
    }

    switch (response['role']) {
      case "manager":
        await handleManagerLogin(response);

        break;
      case "teacher":
        await handleTeacherLogin(response);
        break;
      case "Admin":
        await handleAdminLogin(response);
        break;
      default:
        Get.snackbar("Error", "Invalid role");
    }

    ////////////
  }

  Future<void> handleManagerLogin(Map<String, dynamic> response) async {
    var managerData = response['managerData'];
    var schoolData = response['schoolData'];

    myServices.sharedPreferences.setString("schoolId", schoolData['school_id'].toString());
    myServices.sharedPreferences.setString("schoolName", schoolData['school_name_en']);
    myServices.sharedPreferences.setString("schoolNameAr", schoolData['school_name']);
    myServices.sharedPreferences.setString("schoolAddress", schoolData['school_address']);
    myServices.sharedPreferences.setString("schoolImage", schoolData['school_image']);
    myServices.sharedPreferences.setString("managerId", managerData['id'].toString());
    myServices.sharedPreferences.setString("isCenterManager", managerData['is_center_manager'].toString());
    myServices.sharedPreferences.setString("centerId", schoolData['center_id'].toString());
    myServices.sharedPreferences.setString("email", managerData['email']);
    await saveFcmToken(managerData["id"].toString(), response['role'], schoolData['school_id'].toString());
    Get.toNamed(AppRoutes.home);
  }

  Future<void> handleTeacherLogin(Map<String, dynamic> response) async {
    var teacherData = response['additionalData'];
    var schoolData = response['schoolData'];
    var sessionData = response['sessionData'];

    myServices.sharedPreferences.setString("schoolId", schoolData['school_id'].toString());
    myServices.sharedPreferences.setString("schoolName", schoolData['school_name_en']);
    myServices.sharedPreferences.setString("schoolNameAr", schoolData['school_name']);
    myServices.sharedPreferences.setString("schoolImage", schoolData['school_image']);
    myServices.sharedPreferences.setString("teacherId", teacherData['id'].toString());
    myServices.sharedPreferences.setString("teacherName", teacherData['tech_name']);
    myServices.sharedPreferences.setString("canAddStudents", teacherData['can_add_students'].toString());
    myServices.sharedPreferences.setString("teacherImage", teacherData['image_Name']);

    for (var data in sessionData) {
      myServices.sharedPreferences.setString("sessionId", data["session_id"].toString());
    }
    await saveFcmToken(teacherData["id"].toString(), response['role'], schoolData['school_id'].toString());
    Get.toNamed(AppRoutes.home);
  }

  Future<void> handleAdminLogin(Map<String, dynamic> response) async {
    var adminData = response['adminData'];

    myServices.sharedPreferences.setString("email", response['userData']['email'] ?? "");
    for (var data in adminData) {
      myServices.sharedPreferences.setString("adminId", data["admin_id"].toString());
      myServices.sharedPreferences.setString("adminName", data['admin_name']);

      await saveFcmToken(data["admin_id"].toString(), response['role'], "0");
    }
    Get.offAllNamed(AppRoutes.home);
  }

  void handleError(Map<String, dynamic> response) async {
    if (response['status'] == "no_sessions") {
      Get.defaultDialog(
        title: "⚠️ خطأ",
        middleText: "${response['message']} قم بالتواصل مع مدير المدرسة لإعطائك صلاحيات حلقة معينة.",
      );
    } else if (response['status'] == "error" && response.containsKey('messageSup')) {
      await AwesomeDialog(
        context: Get.context!,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'الاشتراك منتهي',
        desc: 'يرجى تجديد الاشتراك للمتابعة.',
        btnOkText: "تجديد الاشتراك", // نص الزر
        btnOkOnPress: () {
          Get.toNamed(AppRoutes.renewSubscriptionScreen); // الانتقال إلى شاشة تجديد الاشتراك
        },
        btnOkColor: Colors.red, // لون الزر
        btnOkIcon: Icons.autorenew, // أيقونة الزر
        btnCancelText: "لاحقًا", // نص زر الإلغاء
        btnCancelOnPress: () {
          // إجراء عند الضغط على زر الإلغاء
          Get.back(); // العودة إلى الشاشة السابقة
        },
        btnCancelColor: Colors.grey, // لون زر الإلغاء
      ).show();
      return;
    } else {
      AwesomeDialog(
        context: Get.context!,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'خطأ',
        desc: '${response['message']}',
      ).show();
    }
  }

  void handleFailure(Map<String, dynamic> response) {
    Get.snackbar("Error", "حدث خطأ أثناء الاتصال بالخادم. الرجاء المحاولة مرة أخرى.");
  }

  Future<void> fetchSchools() async {
    var response = await loginData.getSchools();
    if (response is Map && response['status'] == 'success') {
      schools.assignAll(
        (response['data'] as List).map((data) => SchoolModel.fromJson(data)).toList(),
      );
    } else {
      Get.snackbar("خطأ", "لم يتم تحميل قائمة المدارس.");
    }
  }

  void handleParentLogin() async {
    bool isConnected = await checkInternet();
    if (!isConnected) {
      AwesomeDialog(
        context: Get.context!,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'خطأ',
        desc: "تأكد من توفر الانترنت",
      ).show();
      return;
    }

    var response = await loginData.loginParent(selectSchool.value, schoolPhoneController.text);

    statusRequest2 = handlingData(response);

    if (statusRequest2 == StatusRequest.success) {
      if (response['status'] == "success") {
        handleParentSuccessLogin(response);
      } else {
        Get.snackbar("خطا", "لم يتم العثور على بيانات الأب.");
      }
    } else {
      Get.snackbar("خطا", "حدث خطأ أثناء الاتصال بالخادم.");
    }

    schoolPhoneController.clear();
    selectSchool.value = "";
  }

  void handleParentSuccessLogin(Map<String, dynamic> response) async {
    myServices.sharedPreferences.setString("step", "2");
    var schoolData = response['school'];
    myServices.sharedPreferences.setString("schoolId", schoolData['school_id'].toString());
    myServices.sharedPreferences.setString("schoolName", schoolData['school_name_en']);
    myServices.sharedPreferences.setString("schoolNameAr", schoolData['school_name']);
    myServices.sharedPreferences.setString("schoolImage", schoolData['school_image']);
    var parentData = response['parent'];
    var students = response['students'];
    myServices.sharedPreferences.setString("role", response['role']);
    myServices.sharedPreferences.setString('parentName', parentData['PARENT_NAME']);
    myServices.sharedPreferences.setString('parentId', parentData['PARENT_ID'].toString());
    myServices.sharedPreferences.setString('parentPhone', parentData['TEL'].toString());
    if (students.isNotEmpty) {
      String studentsJson = jsonEncode(students);
      myServices.sharedPreferences.setString('students', studentsJson);
    } else {
      myServices.sharedPreferences.setString('students', "[]");
    }
    await saveFcmToken(parentData['PARENT_ID'].toString(), "parent", schoolData['school_id'].toString());
    Get.offAllNamed(AppRoutes.home);
    Get.snackbar("Success", "تم تسجيل الدخول بنجاح.");
  }
}
