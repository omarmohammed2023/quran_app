import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:flutter_swiper_view/flutter_swiper_view.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/core/constant/imageasset.dart';
import 'package:system_quran/core/constant/routes.dart';
import '../../attendance/controller/attendance_controller.dart';
import '../../change_color/change_color.dart';
import '../../core/function/alertexitapp.dart';
import '../../linkapi.dart';
import '../../profile/view/profile_screen.dart';
import '../../updates/updates_screen.dart';
import '../controller/homepage_controller.dart';

// ignore: must_be_immutable
class HomePage extends StatelessWidget {
  HomepageController homepageController = Get.put(HomepageController());

  HomePage({super.key});

  final List<String> imageList = [
    AppImageAsset.onBoardingImageOne,
    AppImageAsset.onBoardingImageTwo,
    AppImageAsset.onBoardingImageThree,
    AppImageAsset.quran1,
    AppImageAsset.quran2,
    AppImageAsset.onBoardingImageFour,
  ];
// ضع هذا في أعلى الكلاس مع المتغيرات الأخرى
  final List<Map<String, dynamic>> motivationalQuotes = [
    {
      'text': "﴿ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا ﴾ 📖",
      'color': Colors.white,
      'fontWeight': FontWeight.w700,
    },
    {
      'text': "كل حرف بحسنة.. والحسنة بعشر أمثالها 🌟",
      'color': Colors.amber,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "نور القرآن يضيء قلبك وبيتك 🕋",
      'color': Colors.lightGreen,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "القرآن يرفعك في الدنيا والآخرة 📈",
      'color': Colors.lightGreen,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "خيركم من تعلم القرآن وعلمه 📚",
      'color': Colors.cyan,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "اقرأوا القرآن فإنه يأتي شفيعًا 📜",
      'color': Colors.cyan,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "القرآن شفاء ورحمة للمؤمنين 🍃",
      'color': Colors.lightBlue,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "اقرأ وارتقِ في الجنة مع كل آية 🏞️",
      'color': Colors.purpleAccent,
      'fontWeight': FontWeight.w600,
    },
    {
      'text': "حافظ على وردك اليومي من القرآن 🌅",
      'color': Colors.orangeAccent,
      'fontWeight': FontWeight.w600,
    },
  ];
  @override
  Widget build(BuildContext context) {
    String userType = homepageController.myServices.sharedPreferences.getString("role") ?? "parent";
    String isCenterManager = homepageController.myServices.sharedPreferences.getString("isCenterManager") ?? "";
    String canAddStudents = homepageController.myServices.sharedPreferences.getString("canAddStudents") ?? "";

    return WillPopScope(
      onWillPop: () async {
        return await alertExitApp(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          toolbarHeight: 60, // زيادة ارتفاع الـ AppBar
          backgroundColor: Colors.white,
          elevation: 5, // إضافة ظل
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.primaryColor,
                  AppColor.primaryColor.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(30), // جعل الحواف السفلية مستديرة
            ),
          ),
          title: Text(
            homepageController.myServices.sharedPreferences.getString("schoolNameAr") ?? "الصفحة الرئيسية",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          )
              .animate(
                onPlay: (controller) => controller.repeat(), // 👈 أنميشن مستمر
              )
              .shimmer(
                // وميض متدرج
                duration: 2500.ms,
              )
              .scale(
                begin: const Offset(0.98, 0.98), // نبض خفيف
                end: const Offset(1, 1),
                duration: 3000.ms,
                curve: Curves.easeInOut,
              ),

          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.white),
              onPressed: () {
                Get.toNamed(AppRoutes.notifications);
              },
            )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                  // تأخير عشوائي لكل أيقونة
                )
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                  // duration: 3000.ms, // ✅ مدة 3 ثواني
                  curve: Curves.easeInOut,
                )
                .shimmer(
                    // duration: 3000.ms,
                    )
                .rotate(
                  begin: -0.04, // تقريبًا -2°
                  end: 0.04, // تقريبًا +2°
                  duration: 1000.ms, // ✅ نفس المدة 3 ثواني
                  curve: Curves.easeInOut,
                ),
          ],
        ),
        drawer: _buildDrawer(userType),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildSliderFromDatabase(),
                        SizedBox(
                          height: 60,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            child: ShaderMask(
                              shaderCallback: (Rect bounds) {
                                return LinearGradient(
                                  colors: [
                                    AppColor.primaryColor,
                                    Colors.grey.shade700,
                                    AppColor.primaryColor,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds);
                              },
                              child: AnimatedTextKit(
                                animatedTexts: motivationalQuotes.map((quote) {
                                  return FadeAnimatedText(
                                    quote['text'],
                                    textStyle: TextStyle(
                                      color: quote['color'],
                                      fontSize: 18,
                                      fontWeight: quote['fontWeight'],
                                    ),
                                    duration: const Duration(seconds: 7),
                                    fadeInEnd: 0.3,
                                    fadeOutBegin: 0.7,
                                  );
                                }).toList(),
                                totalRepeatCount: 10,
                                pause: const Duration(milliseconds: 500),
                                displayFullTextOnTap: false,
                                stopPauseOnTap: false,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        _buildOptionsGrid(context, userType, isCenterManager, canAddStudents),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            'تم برمجة هذا التطبيق بواسطة المهندس عمر محمد حمود',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurvedBackground() {
    return Positioned(
      top: 0,
      child: Container(
        height: 300,
        width: MediaQuery.of(Get.context!).size.width,
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 248, 179, 51),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(60),
            bottomRight: Radius.circular(60),
          ),
        ),
      ),
    );
  }

  Widget _buildSliderFromDatabase() {
    return Obx(() {
      if (homepageController.sliderController.isLoading.value) {
        return SizedBox(
          height: 250,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (homepageController.sliderController.sliderImages.isEmpty) {
        return SizedBox(
          height: 250,
          child: Center(child: Text("لا توجد صور متاحة")),
        );
      }

      return SizedBox(
        height: 270.0,
        child: Swiper(
          itemBuilder: (BuildContext context, int index) {
            final image = homepageController.sliderController.sliderImages[index];
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.0, vertical: 10.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25.0),
                child: CachedNetworkImage(
                  imageUrl: "${AppLink.apiImage}/${image.imageUrl}",
                  imageBuilder: (context, imageProvider) => Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColor.primaryColor,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(25.0),
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ).animate().fadeIn(duration: 800.ms, curve: Curves.easeInOut).scale(
                        begin: const Offset(1.1, 1.1), // يبدأ مكبر
                        end: const Offset(1, 1), // يصغر للقياس الطبيعي
                        duration: 3000.ms, // حركة بطيئة جميلة
                        curve: Curves.easeOut,
                      ),
                  placeholder: (context, url) => Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: Icon(Icons.error),
                  ),
                ),
              ),
            );
          },
          itemCount: homepageController.sliderController.sliderImages.length,
          autoplay: true,
          autoplayDelay: 3000,
          duration: 1000,
          viewportFraction: 0.85,
          scale: 0.9,
          pagination: SwiperPagination(
            alignment: Alignment.bottomCenter,
            margin: EdgeInsets.only(bottom: 10),
            builder: DotSwiperPaginationBuilder(
              activeColor: AppColor.primaryColor,
              color: AppColor.grey,
              size: 8.0,
              activeSize: 10.0,
            ),
          ),
          control: SwiperControl(
            color: AppColor.primaryColor,
            size: 20,
          ),
        ),
      );
    });
  }

  Widget _buildOptionsGrid(BuildContext context, String userType, String isCenterManager, String canAddStudents) {
    List<Map<String, dynamic>> options = [];
    RxBool showLessonsOnly = false.obs; // متغير لتحديد عرض خيارات الدروس فقط
    RxBool showExamOnly = false.obs; // متغير لتحديد عرض خيارات الدروس فقط

    if (userType == "Admin") {
      options = [
        {"title": "المستخدمون".tr, "icon": FontAwesomeIcons.userPlus, "route": AppRoutes.users},
        {"title": "ادارة الجداول المحليه".tr, "icon": FontAwesomeIcons.accusoft, "route": AppRoutes.sQLiteAdminScreen},
        {"title": "الاشعارات".tr, "icon": Icons.notification_add, "route": AppRoutes.sendNotificationView},
        {"title": "الاشتراكات ".tr, "icon": FontAwesomeIcons.subscript, "route": AppRoutes.subscriptionScreen},
        {"title": "عرض الطلاب".tr, "icon": Icons.view_list_sharp, "route": AppRoutes.viewStudents},
        {"title": "المراكز".tr, "icon": FontAwesomeIcons.building, "route": AppRoutes.centerScreen},
        {"title": "اختيار مدرسة".tr, "icon": FontAwesomeIcons.schoolCircleCheck, "route": AppRoutes.adminDashboard},
        {"title": "المدارس".tr, "icon": FontAwesomeIcons.school, "route": AppRoutes.schoolScreen},
        {"title": "المدرسون".tr, "icon": FontAwesomeIcons.chalkboardUser, "route": AppRoutes.techerScreen},
        {
          "title": "تحضير المدرسين".tr,
          "icon": FontAwesomeIcons.clipboardCheck,
          "route": AppRoutes.attendanceTeacherScreen
        },
        {"title": "الطلاب".tr, "icon": FontAwesomeIcons.userGraduate, "route": AppRoutes.studentScreen},
        {
          "title": "تحضير الطلاب ".tr,
          "icon": FontAwesomeIcons.listCheck, // أيقونة تقارير
          "route": AppRoutes.attendanceScreen
        },
        {
          "title": "أختيار مدرس للحلقة".tr,
          "icon": FontAwesomeIcons.handPointUp,
          "route": AppRoutes.sessionTeacherScreen
        },
        {
          "title": "أضافة الطلاب الى الحلقات".tr,
          "icon": FontAwesomeIcons.userPlus, // أيقونة إضافة
          "route": AppRoutes.studentSessionScreen
        },
        {"title": "أولياء الأمور".tr, "icon": FontAwesomeIcons.userGroup, "route": AppRoutes.parentScreen},
        {"title": "الحلقات".tr, "icon": Icons.people_alt, "route": AppRoutes.session},
        {
          "title": "التقارير".tr,
          "icon": FontAwesomeIcons.fileAlt, // أيقونة تقارير
          "route": AppRoutes.dailyReportScreen
        },
        {
          "title": "التقارير الشهريه",
          "icon": FontAwesomeIcons.calendarAlt, // أيقونة تقارير شهرية
          "route": AppRoutes.mothReportScreen
        },
        {
          "title": "ارسال التقارير ",
          "icon": Icons.send, // أيقونة تقارير شهرية
          "route": AppRoutes.sendReportScreen
        },
        {
          "title": "الصور المتحركه",
          "icon": FontAwesomeIcons.photoFilm, // أيقونة تقارير شهرية
          "route": AppRoutes.sliderManagementScreen
        },
        {
          "title": "أختبار الحفظ",
          "icon": FontAwesomeIcons.bookQuran, // أيقونة تقارير شهرية
          "route": AppRoutes.typeQuranTestScreen
        },
        {"title": "خطة الحفظ", "icon": FontAwesomeIcons.clipboardList, "route": AppRoutes.planStudentScreen},
        {
          "title": "الدروس",
          "icon": FontAwesomeIcons.book,
          "action": () {
            showLessonsOnly.value = true; // عرض خيارات الدروس فقط
          }
        },
        {
          "title": "الاختبارات",
          "icon": Icons.quiz,
          "action": () {
            showExamOnly.value = true; // عرض خيارات الدروس فقط
          }
        }
      ];
    } else if (userType == "teacher") {
      options = [
        {"title": "عرض الطلاب".tr, "icon": Icons.view_list_sharp, "route": AppRoutes.viewStudents},
        {"title": "تحضير الطلاب".tr, "icon": Icons.check, "route": AppRoutes.attendanceScreen},
        {"title": "التقارير".tr, "icon": Icons.analytics, "route": AppRoutes.dailyReportScreen},
        {
          "title": "التقارير الشهريه",
          "icon": FontAwesomeIcons.calendarAlt, // أيقونة تقارير شهرية
          "route": AppRoutes.mothReportScreen
        },
        {
          "title": "ارسال التقارير ",
          "icon": Icons.send, // أيقونة تقارير شهرية
          "route": AppRoutes.sendReportScreen
        },
        {"title": "الاشعارات".tr, "icon": Icons.notification_add, "route": AppRoutes.sendNotificationView},
        {
          "title": "أختبار الحفظ",
          "icon": FontAwesomeIcons.bookQuran, // أيقونة تقارير شهرية
          "route": AppRoutes.typeQuranTestScreen
        },
        {"title": "خطة الحفظ", "icon": FontAwesomeIcons.clipboardList, "route": AppRoutes.planStudentScreen},
        {
          "title": "الدروس",
          "icon": FontAwesomeIcons.book,
          "action": () {
            showLessonsOnly.value = true; // عرض خيارات الدروس فقط
          }
        },
        {
          "title": "الاختبارات",
          "icon": Icons.quiz,
          "action": () {
            showExamOnly.value = true; // عرض خيارات الدروس فقط
          }
        }
      ];
      if (canAddStudents == "1") {
        options.addAll([
          {"title": "أولياء الأمور".tr, "icon": FontAwesomeIcons.userGroup, "route": AppRoutes.parentScreen},
          {
            "title": "الطلاب".tr,
            "icon": FontAwesomeIcons.userGraduate, // أيقونة تمثل الطلاب
            "route": AppRoutes.studentScreen
          },
          {
            "title": "أضافة الطلاب الى الحلقات".tr,
            "icon": FontAwesomeIcons.userPlus, // أيقونة إضافة
            "route": AppRoutes.studentSessionScreen
          },
        ]);
      }
    } else if (userType == "parent") {
      options = [
        {"title": "بيانات الطلاب".tr, "icon": Icons.data_usage_rounded, "route": AppRoutes.parentHomeScreen},
        {"title": "تقارير اليومي".tr, "icon": Icons.report, "route": AppRoutes.parentDashboardScreen},
        {
          "title": "تقارير الحضور".tr,
          "icon": Icons.report_gmailerrorred,
          "route": AppRoutes.attendanceReportParentScreen
        },
        {"title": "تقارير المتابعة".tr, "icon": Icons.report, "route": AppRoutes.reportStudentToParent},
        {"title": "أختبار الحفظ", "icon": FontAwesomeIcons.bookQuran, "route": AppRoutes.typeQuranTestScreen},
        //عرض اختبار الابناء
        // {
        //   "title": "الاختبارات",
        //   "icon": Icons.quiz,
        //   "route": "/exam_types_screen"
        // }
      ];
    } else if (userType == "manager") {
      options = [
        {"title": "ادارة الجداول المحليه".tr, "icon": FontAwesomeIcons.accusoft, "route": AppRoutes.sQLiteAdminScreen},
        {"title": "الحلقات".tr, "icon": Icons.people_alt, "route": AppRoutes.session},
        {"title": "المدرسون".tr, "icon": FontAwesomeIcons.chalkboardTeacher, "route": AppRoutes.techerScreen},
        {
          "title": "تحضير المدرسين".tr,
          "icon": FontAwesomeIcons.clipboardCheck, // أيقونة للتحضير
          "route": AppRoutes.attendanceTeacherScreen
        },
        {
          "title": "أختيار مدرس للحلقة".tr,
          "icon": FontAwesomeIcons.handPointUp, // أيقونة اختيار
          "route": AppRoutes.sessionTeacherScreen
        },
        {"title": "أولياء الأمور".tr, "icon": FontAwesomeIcons.userGroup, "route": AppRoutes.parentScreen},
        {
          "title": "الطلاب".tr,
          "icon": FontAwesomeIcons.userGraduate, // أيقونة تمثل الطلاب
          "route": AppRoutes.studentScreen
        },
        {
          "title": "أضافة الطلاب الى الحلقات".tr,
          "icon": FontAwesomeIcons.userPlus, // أيقونة إضافة
          "route": AppRoutes.studentSessionScreen
        },
        {"title": "عرض الطلاب".tr, "icon": Icons.view_list_sharp, "route": AppRoutes.viewStudents},
        {
          "title": "تحضير الطلاب ".tr,
          "icon": FontAwesomeIcons.listCheck, // أيقونة تقارير
          "route": AppRoutes.attendanceScreen
        },
        {
          "title": "التقارير".tr,
          "icon": FontAwesomeIcons.fileAlt, // أيقونة تقارير
          "route": AppRoutes.dailyReportScreen
        },
        {
          "title": "التقارير الشهريه",
          "icon": FontAwesomeIcons.calendarAlt, // أيقونة تقارير شهرية
          "route": AppRoutes.mothReportScreen
        },
        {
          "title": "ارسال التقارير ",
          "icon": Icons.send, // أيقونة تقارير شهرية
          "route": AppRoutes.sendReportScreen
        },
        {"title": "المستخدمون".tr, "icon": FontAwesomeIcons.userPlus, "route": AppRoutes.users},
        {"title": "الاشعارات".tr, "icon": Icons.notification_add, "route": AppRoutes.sendNotificationView},
        {
          "title": "أختبار الحفظ",
          "icon": FontAwesomeIcons.bookQuran, // أيقونة تقارير شهرية
          "route": AppRoutes.typeQuranTestScreen
        },
        {
          "title": "خطة الحفظ",
          "icon": FontAwesomeIcons.clipboardList, // أيقونة تقارير شهرية
          "route": AppRoutes.planStudentScreen
        },
        {
          "title": "الدروس",
          "icon": FontAwesomeIcons.book,
          "action": () {
            showLessonsOnly.value = true; // عرض خيارات الدروس فقط
          }
        },
        {
          "title": "الاختبارات",
          "icon": Icons.quiz,
          "action": () {
            showExamOnly.value = true; // عرض خيارات الدروس فقط
          }
        },
        {
          "title": "الصور المتحركه",
          "icon": FontAwesomeIcons.photoFilm, // أيقونة تقارير شهرية
          "route": AppRoutes.sliderManagementScreen
        },
      ];
      if (isCenterManager == "1") {
        options.add({
          "title": "اختيار مدرسة".tr,
          "icon": FontAwesomeIcons.schoolCircleCheck,
          "route": AppRoutes.adminDashboard
        });
      }
    }

    // خيارات الدروس فقط
    List<Map<String, dynamic>> lessonOptions = [
      {"title": "الاقسام", "icon": FontAwesomeIcons.layerGroup, "route": AppRoutes.subjects},
      {"title": "المنهج المصاحب", "icon": FontAwesomeIcons.bookOpen, "route": AppRoutes.subjectBooks},
      {"title": "أضافة دروس", "icon": FontAwesomeIcons.chalkboardTeacher, "route": AppRoutes.sessionLessons},
      {
        "title": "العودة",
        "icon": Icons.arrow_back,
        "action": () {
          showLessonsOnly.value = false; // العودة إلى القائمة السابقة
        }
      },
    ];
    List<Map<String, dynamic>> ExamOptions = [
      {"title": "انواع الاختبارات ", "icon": FontAwesomeIcons.chalkboardTeacher, "route": AppRoutes.examTypesScreen},
      {
        "title": "معااير تقيم الاختبارات",
        "icon": FontAwesomeIcons.clipboardCheck,
        "route": AppRoutes.evaluationCriteriaScreen
      },
      {"title": "إدارة الاختبارات", "icon": FontAwesomeIcons.tasks, "route": AppRoutes.exams},
      {"title": "عرض الاختبارات", "icon": FontAwesomeIcons.usersViewfinder, "route": AppRoutes.examViewerScreen},
      {
        "title": "العودة",
        "icon": Icons.arrow_back,
        "action": () {
          showExamOnly.value = false; // العودة إلى القائمة السابقة
        }
      },
    ];

    return Obx(() {
      // عرض الخيارات بناءً على حالة `showLessonsOnly`
      final currentOptions = showLessonsOnly.value
          ? lessonOptions
          : showExamOnly.value
              ? ExamOptions
              : options;

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              spreadRadius: 0,
              blurRadius: 3,
              offset: Offset(0, -0.2),
            )
          ],
          color: Colors.white.withOpacity(1),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          itemCount: currentOptions.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final option = currentOptions[index];
            return GestureDetector(
              onTap: () {
                if (option.containsKey("action")) {
                  option["action"](); // تنفيذ الإجراء إذا كان موجودًا
                } else if (option.containsKey("route")) {
                  Get.toNamed(option["route"]);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black,
                      spreadRadius: 0,
                      blurRadius: 2,
                      offset: Offset(0, 1.5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(option["icon"], size: 40, color: AppColor.primaryColor),
                    const SizedBox(height: 10),
                    Text(
                      option["title"],
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: "Schyler",
                        color: AppColor.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
                  .animate(
                    onPlay: (controller) => controller.repeat(reverse: true),
                    delay: (index * 300).ms, // تأخير عشوائي لكل أيقونة
                  )
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                    duration: 3000.ms, // ✅ مدة 3 ثواني
                    curve: Curves.easeInOut,
                  )
                  .shimmer(
                    duration: 4000.ms,
                  )
                  .rotate(
                    begin: -0.001, // تقريبًا -2°
                    end: 0.001, // تقريبًا +2°
                    duration: 3000.ms, // ✅ نفس المدة 3 ثواني
                    curve: Curves.easeInOut,
                  ),
            );
          },
        ),
      );
    });
  }

  Widget _buildDrawer(userType) {
    return Drawer(
      width: 250,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: AppColor.primaryColor, // لون الخلفية
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 30.h,
                  ),
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    backgroundImage: userType == "teacher" &&
                            homepageController.myServices.sharedPreferences.getString("teacherImage") != null &&
                            homepageController.myServices.sharedPreferences.getString("teacherImage")!.isNotEmpty
                        ? CachedNetworkImageProvider(
                            "${AppLink.apiImageRoute}${homepageController.myServices.sharedPreferences.getString("schoolName")}/${homepageController.myServices.sharedPreferences.getString("teacherImage")!}",
                          )
                        : homepageController.myServices.sharedPreferences.getString("schoolImage") != null &&
                                homepageController.myServices.sharedPreferences.getString("schoolImage")!.isNotEmpty
                            ? CachedNetworkImageProvider(
                                "${AppLink.apiImageRoute}images_school/${homepageController.myServices.sharedPreferences.getString("schoolImage")!}",
                              )
                            : const AssetImage("assets/images/logo.png") as ImageProvider,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    userType == "parent"
                        ? homepageController.myServices.sharedPreferences.getString("parentName") ??
                            "اسم المستخدم غير متوفر"
                        : homepageController.myServices.sharedPreferences.getString("username") ??
                            "اسم المستخدم غير متوفر",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    userType == "parent"
                        ? homepageController.myServices.sharedPreferences.getString("parentPhone") ??
                            "اسم المستخدم غير متوفر"
                        : homepageController.myServices.sharedPreferences.getString("email") ??
                            "البريد الإلكتروني غير متوفر",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          // الجزء السفلي - عناصر القائمة
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  title: const Text(
                    'الملف الشخصي',
                    style: TextStyle(fontSize: 16),
                  ),
                  leading: Icon(Icons.person, color: AppColor.primaryColor),
                  onTap: () {
                    Get.to(ProfileScreen());
                  },
                ),
                ListTile(
                  title: const Text(
                    'الإعدادات',
                    style: TextStyle(fontSize: 16),
                  ),
                  leading: Icon(Icons.settings, color: AppColor.primaryColor),
                  onTap: () {
                    Get.toNamed(AppRoutes.settingScreen);
                  },
                ),
                ListTile(
                  title: const Text(
                    'عن التطبيق',
                    style: TextStyle(fontSize: 16),
                  ),
                  leading: Icon(Icons.info, color: AppColor.primaryColor),
                  onTap: () {
                    Get.toNamed(AppRoutes.aboutApp);
                  },
                ),
                ListTile(
                  title: const Text(
                    'تجديد الإشتراك',
                  ),
                  leading: Icon(Icons.autorenew, color: AppColor.primaryColor),
                  onTap: () async {
                    await Get.toNamed(AppRoutes.renewSubscriptionScreen);
                  },
                ),
                ListTile(
                  title: const Text('تغيير الألوان'),
                  leading: Icon(Icons.color_lens_outlined, color: AppColor.primaryColor),
                  onTap: () async {
                    await Get.to(ColorPickerScreen());
                  },
                ),
                ListTile(
                  title: const Text('التحديثات'),
                  leading: Icon(Icons.update, color: AppColor.primaryColor),
                  onTap: () async {
                    await Get.toNamed(AppRoutes.updateScreen);
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text(
                    'تسجيل الخروج',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                  ),
                  leading: const Icon(Icons.exit_to_app, color: Colors.red),
                  onTap: () async {
                    await homepageController.logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOptionCard(BuildContext context, String title, IconData icon, String route) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(route);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              spreadRadius: 0,
              blurRadius: 2,
              offset: Offset(0, 1.5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: AppColor.primaryColor),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                fontFamily: "Schyler",
                color: AppColor.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// class LoadingDialog extends StatelessWidget {
//   const LoadingDialog({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async => false, // يمنع الرجوع
//       child: Dialog(
//         backgroundColor: Colors.black.withOpacity(0.5),
//         elevation: 0,
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: const [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text(
//                 'جاري تسجيل الخروج...',
//                 style: TextStyle(fontSize: 16),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
