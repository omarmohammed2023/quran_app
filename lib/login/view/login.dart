import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/statusrequest.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/login/controller/login_controller.dart';
import 'package:flutter_animate/flutter_animate.dart'; // إضافة مكتبة الأنيميشن

import '../../core/function/alertexitapp.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import 'widget/custom_logo_auth.dart';
import 'widget/custombuttonauth.dart';
import 'widget/customtextform.dart';

class Login extends StatelessWidget {
  Login({super.key});

  final LoginControllerImp controller = Get.put(LoginControllerImp());

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          return await alertExitApp(context);
        },
        child: Scaffold(
            body: Form(
                key: controller.formState1, // استخدام المفتاح الجديد هنا
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 20),
                          CustomLogoAuth().animate().fadeIn(duration: 500.ms).slideY(begin: -0.5, end: 0),
                          // Container(height: 20),
                          Text("9".tr, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold))
                              .animate()
                              .fadeIn(delay: 200.ms)
                              .slideX(begin: -0.5, end: 0),
                          Container(height: 10),
                          const Text("Login To Continue Using The App", style: TextStyle(color: Colors.grey))
                              .animate()
                              .fadeIn(delay: 400.ms)
                              .slideX(begin: -0.5, end: 0),
                          Container(height: 20),
                          Text(
                            "اسم المستخدم".tr,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.5, end: 0),
                          Container(height: 10),
                          CustomTextForm(
                            icon: Icon(FontAwesomeIcons.user, color: AppColor.primaryColor),
                            hinttext: "ادخل اسم المستخدم",
                            mycontroller: controller.email,
                            valid: (value) {
                              if (value!.isEmpty) {
                                return 'يرجى إدخال اسم المستخدم';
                              }
                              return null;
                            },
                          ).animate().fadeIn(delay: 800.ms).slideX(begin: -0.5, end: 0),
                          Container(height: 10),
                          Text(
                            "19".tr,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ).animate().fadeIn(delay: 1000.ms).slideX(begin: -0.5, end: 0),
                          Container(height: 10),
                          CustomTextForm(
                            isPass: true,
                            icon: Icon(
                              FontAwesomeIcons.lock,
                              color: AppColor.primaryColor,
                            ),
                            hinttext: "13".tr,
                            mycontroller: controller.password,
                            valid: (value) {
                              if (value!.isEmpty) {
                                return 'يرجى إدخال كلمة المرور';
                              }
                              return null;
                            },
                          ).animate().fadeIn(delay: 1200.ms).slideX(begin: -0.5, end: 0),
                          const SizedBox(height: 10).animate().fadeIn(delay: 1400.ms),
                        ],
                      ),
                      GetBuilder<LoginControllerImp>(
                        builder: (controller) {
                          return controller.statusRequest == StatusRequest.loading
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const CircularProgressIndicator(),
                                    const SizedBox(height: 20),
                                    AnimatedTextKit(
                                      repeatForever: true,
                                      pause: const Duration(milliseconds: 2000),
                                      animatedTexts: [
                                        FadeAnimatedText(
                                          'جارٍ محاولة تسجيل الدخول...',
                                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        FadeAnimatedText(
                                          'لا تقلق، حتى لو كان الاتصال ضعيفًا سنستمر بالمحاولة 🚀',
                                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        FadeAnimatedText(
                                          'تحلَّ بالصبر قليلاَ 💡',
                                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    // زر تسجيل الدخول
                                    Expanded(
                                      flex: 2,
                                      child: CustomButtonAuth(
                                        title: "9".tr,
                                        onPressed: () async {
                                          controller.login(
                                            controller.email.text,
                                            controller.password.text,
                                          );
                                        },
                                      )
                                          .animate(
                                            onPlay: (controller) =>
                                                controller.repeat(reverse: true), // تكرار ذهاب وعودة
                                          )
                                          .fadeIn(duration: 800.ms) // ظهور ناعم
                                          .scale(
                                            duration: 2000.ms, // زمن الحركة
                                            begin: const Offset(0.9, 0.9), // الحجم الطبيعي
                                            end: const Offset(1, 1), // تكبير خفيف جداً
                                            curve: Curves.easeInOut, // حركة ناعمة
                                          ),
                                    ),

                                    // زر البصمة
                                    Expanded(
                                      flex: 1,
                                      child: Obx(
                                        () => controller.isBiometricAvailable.value
                                            ? Padding(
                                                padding: const EdgeInsets.only(top: 15),
                                                child: InkWell(
                                                  onTap: () {
                                                    controller.authenticateWithBiometrics();
                                                  },
                                                  child: Icon(
                                                    Icons.fingerprint,
                                                    size: 50,
                                                    color: AppColor.primaryColor,
                                                  ),
                                                ),
                                              )
                                            : const SizedBox(),
                                      ),
                                    )
                                        .animate(
                                          onPlay: (controller) => controller.repeat(reverse: true),
                                        )
                                        .scale(
                                          duration: 2000.ms, // زمن الحركة
                                          begin: const Offset(0.9, 0.9), // الحجم الطبيعي

                                          end: Offset(1, 1), // تكبير خفيف جداً
                                          curve: Curves.easeInOut, // حركة ناعمة
                                        ),
                                  ],
                                );
                        },
                      ),

// زر دخول ولي الأمر
                      Container(height: 20),
                      MaterialButton(
                        height: 40,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        color: const Color.fromARGB(255, 235, 72, 8),
                        textColor: Colors.white,
                        onPressed: () async {
                          showParentLoginDialog(context);
                        },
                        child: Text(
                          "دخول ولي الأمر",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 1800.ms)
                          .slideY(begin: 0.3, end: 0, duration: 1200.ms, curve: Curves.easeOut),
                      Container(height: 20),

                      // إضافة قسم معلومات التواصل للاشتراك
                      Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "للتواصل والاشتراك في التطبيق",
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.primaryColor,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 10.h),
                              _buildContactInfoRow(
                                colorIcons: Colors.green,
                                Icons.phone,
                                "الهاتف 1: 775894594",
                                showCopy: true,
                                onCopy: () => copyToClipboard("775894594"),
                              ),
                              _buildContactInfoRow(
                                colorIcons: Colors.green,
                                Icons.phone,
                                "الهاتف 2: 738558725",
                                showCopy: true,
                                onCopy: () => copyToClipboard("775894594"),
                              ),
                              SizedBox(height: 8.h),
                              _buildContactInfoRow(
                                Icons.email,
                                "البريد الإلكتروني: ulv201288@gmail.com",
                                showCopy: true,
                                onCopy: () => copyToClipboard("ulv201288@gmail.com"),
                              ),
                              SizedBox(height: 8.h),
                              _buildContactInfoRow(
                                colorIcons: Colors.blue,
                                Icons.location_on,
                                "العنوان:اليمن  تعز حوض صافر",
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                "متاح من الساعة 8 صباحاً حتى 8 مساءً كل أيام ",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 15.h),
                              // إضافة زر الانتقال إلى صفحة عن التطبيق
                              InkWell(
                                onTap: () {
                                  // استبدل هذا بالدالة التي تنقلك للصفحة المطلوبة
                                  Get.toNamed('/aboutApp');
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
                                  decoration: BoxDecoration(
                                    color: AppColor.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.info_outline, color: AppColor.primaryColor),
                                      SizedBox(width: 8.w),
                                      Text(
                                        "تعرف أكثر على التطبيق",
                                        style: TextStyle(
                                          color: AppColor.primaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 2000.ms).slideY(begin: 0.5, end: 0),
                    ],
                  ),
                ))));
  }
}

void copyToClipboard(String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  Get.snackbar(
    'تم النسخ',
    'تم نسخ النص إلى الحافظة',
    backgroundColor: Colors.green,
    colorText: Colors.white,
  );
}

Widget _buildContactInfoRow(
  IconData icon,
  String text, {
  Color? colorIcons,
  bool showCopy = false,
  VoidCallback? onCopy,
}) {
  return Row(
    children: [
      Icon(icon, size: 20.sp, color: colorIcons ?? AppColor.primaryColor),
      SizedBox(width: 10.w),
      Expanded(
        child: Text(
          text,
          style: TextStyle(fontSize: 14.sp),
        ),
      ),
      if (showCopy)
        IconButton(
          icon: Icon(Icons.copy, size: 20.sp, color: Colors.grey),
          onPressed: onCopy,
        ),
    ],
  );
}

void showParentLoginDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Center(
        child: SingleChildScrollView(
          child: GetBuilder<LoginControllerImp>(builder: (controller) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: const Text(
                'مرحباً بولي الأمر',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
              content: SizedBox(
                height: 300,
                child: Column(
                  children: [
                    const Text(
                      'يرجى اختيار المدرسة وإدخال رقم هاتفك لتسجيل الدخول.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.5, end: 0),
                    const SizedBox(height: 20),
                    Obx(() {
                      return CustomDropdown(
                        label: "أختيار المدرسة",
                        selectedItem: controller.selectSchool.value.isEmpty ? null : controller.selectSchool.value,
                        items: controller.schools.map((stu) {
                          return DropdownMenuItem<String>(
                            value: stu.id,
                            child: Text(stu.name),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          controller.selectSchool.value = newValue!;
                        },
                      ).animate().fadeIn(delay: 600.ms).slideY(begin: -0.5, end: 0);
                    }),
                    const SizedBox(height: 20),
                    CustomTextFormAuth(
                      hintText: '51'.tr,
                      labelText: '52'.tr,
                      icondata: Icons.phone,
                      myController: controller.schoolPhoneController,
                      keyboardType: TextInputType.phone,
                      valid: (value) {
                        if (value!.isEmpty) {
                          return '53'.tr;
                        }
                        return null;
                      },
                    ).animate().fadeIn(delay: 800.ms).slideY(begin: -0.5, end: 0),
                    const SizedBox(height: 20),
                    controller.statusRequest2 == StatusRequest.loading
                        ? const CircularProgressIndicator().animate().fadeIn(delay: 1000.ms)
                        : ElevatedButton(
                            onPressed: () {
                              if (controller.schoolPhoneController.text.isEmpty) {
                                Get.snackbar(
                                  'خطأ',
                                  'يرجى اختيار المدرسة وإدخال رقم الهاتف.',
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              } else if (controller.schoolPhoneController.text.length <= 5) {
                                Get.snackbar(
                                  'خطأ',
                                  'يرجى إدخال رقم هاتف صحيح يحتوي على أكثر من 5 أرقام.',
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              controller.handleParentLogin();
                            },
                            child: const Text('تسجيل الدخول'),
                          ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.5, end: 0),
                  ],
                ),
              ),
            );
          }),
        ),
      );
    },
  );
}
