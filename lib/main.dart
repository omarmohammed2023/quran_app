import 'dart:math';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:intl/date_symbol_data_local.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_quran/change_color/change_con.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/controller/theme_controller.dart';
import 'package:system_quran/exam/exams/controller/exam_controller.dart';
import 'package:system_quran/plans/data/plans_data.dart';
import 'package:system_quran/route.dart';
import 'package:workmanager/workmanager.dart';
import 'attendance/controller/attendance_controller.dart';
import 'attendance/data/attendance_data.dart';
import 'attendance_teacher/controller/attendance_tech_controller.dart';
import 'attendance_teacher/data/attendance_teach_data.dart';
import 'core/function/checkinternet.dart';
import 'core/function/update_checker.dart';
import 'core/localization/chengelocal.dart';
import 'core/localization/translation.dart';
import 'core/service/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/theme/app_theme.dart';
import 'daily_report/controller/dailt_report_controller.dart';
import 'daily_report/data/daily_report_data.dart';
import 'fcm/controller/notification_controller.dart';
import 'fcm/data/model/notification_model.dart';
import 'plans/controller/plans_controller.dart';
import 'subscriptions/controller/sub_controller.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// تهيئة قناة الإشعارات (لـ Android)
void createNotificationChannel() async {
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'your_channel_id',
    'Your Channel Name',
    importance: Importance.max,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

// عرض الإشعارات
void showNotification(String title, String body) async {
  int notificationId = Random().nextInt(100000);

  const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
    'your_channel_id',
    'Your Channel Name',
    importance: Importance.max,
    priority: Priority.high,
    playSound: true, // تشغيل الصوت
    enableVibration: true, // الاهتزاز عند الإشعار
  );

  const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);

  await flutterLocalNotificationsPlugin.show(
    notificationId,
    title, // عنوان الإشعار
    body, // محتوى الإشعار
    platformChannelSpecifics,
  );
}

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print("تم تنفيذ المهمة في الخلفية: $task");
    try {
      await Get.putAsync(() => MyServices().init());

      if (!Get.isRegistered<InternetChecker>()) {
        Get.put(InternetChecker());
      }

      switch (task) {
        case "send_reports":
          final controller = Get.put(StudentDailyReportController(ReportData(Crud())), permanent: true);
          await controller.sendStoredReports();
          break;

        case "send_attendance":
          final controller = Get.put(
            StudentAttendanceController(AttendanceData(Crud())),
          );
          await controller.sendStoredAttendance();
          break;

        case "send_edit_attendance":
          final controller = Get.put(
            StudentAttendanceController(AttendanceData(Crud())),
          );
          await controller.sendEditAttendance();
          break;

        case "send_plans":
          final controller = Get.put(
            PlanController(PlanData(Crud())),
          );
          await controller.sendStoredPlans();
          break;

        case "send_teacher_attendance":
          final controller = Get.put(TeacherAttendanceController(TeacherAttendanceData(Crud())), permanent: true);
          await controller.sendStoredAttendance();
          break;
        case "send_exams":
          final controller = Get.put(ExamController(), permanent: true);
          await controller.sendStoredExams();
          break;
      }
    } catch (e) {
      print("⚠ خطأ أثناء تنفيذ المهمة: $e");
    }

    return Future.value(true);
  });
}

Future<void> requestNotificationPermission() async {
  var status = await Permission.notification.status;
  if (status.isDenied) {
    await Permission.notification.request();
  } else if (status.isPermanentlyDenied) {
    openAppSettings();
  }
}

Future<void> handleBackgroundFcm(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initialServices(); // هذا يسجل MyServices مع التهيئة الصحيحة
  Get.put(InternetChecker());
  MyServices myServices = Get.put(MyServices()); // تأكد من تهيئة MyServices قبل استخدامه

  try {
    String? type = message.data['type'];
    String? schoolId = message.data['school_id'];
    switch (type) {
      case "sync":
        final attendanceController = Get.put(StudentAttendanceController(AttendanceData(Crud())));
        await attendanceController.sendStoredAttendance();

        final reportController = Get.put(StudentDailyReportController(ReportData(Crud())));
        await reportController.sendStoredReports();

        final editAttendanceController = Get.put(StudentAttendanceController(AttendanceData(Crud())));
        await editAttendanceController.sendEditAttendance();

        final teacherAttendanceController = Get.put(TeacherAttendanceController(TeacherAttendanceData(Crud())));
        await teacherAttendanceController.sendStoredAttendance();

        final plansController = Get.put(PlanController(PlanData(Crud())));
        await plansController.sendStoredPlans();

        final examsController = Get.put(ExamController(), permanent: true);
        await examsController.sendStoredExams();

        break;
      case "sync_subscription":
        SharedPreferences prefs = myServices.sharedPreferences;

        final subController = Get.put(SubscriptionController(), permanent: true);
        await subController.getDataSub(schoolId!, prefs);
        break;

      default:
        // لا تفعل شيء أو أضف سلوك افتراضي هنا
        break;
    }

    /// إذا كان إشعارًا عاديًا يمكن عرضه
    if (message.notification != null) {
      final notification = NotificationModel(
        title: message.notification?.title ?? '🔔 إشعار',
        body: message.notification?.body ?? '',
        receivedAt: DateTime.now(),
        targetScreen: message.data['screen'],
      );
      NotificationController().addNotification(notification);
    }
  } catch (e) {
    print("⚠️ خطأ في تنفيذ المزامنة الخلفية: $e");
  }
  print('رسالة في الخلفية: ${message.messageId}');
}

Future<void> handleBackgroundMessage(RemoteMessage message) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
    await initialServices(); // تهيئة الخدمات
    Get.put(InternetChecker());
    MyServices myServices = Get.put(MyServices());

    String? type = message.data['type'];
    String? schoolId = message.data['school_id'];

    switch (type) {
      case "sync":
        final attendanceController = Get.put(StudentAttendanceController(AttendanceData(Crud())));
        await attendanceController.sendStoredAttendance();

        final reportController = Get.put(StudentDailyReportController(ReportData(Crud())));
        await reportController.sendStoredReports();

        final editAttendanceController = Get.put(StudentAttendanceController(AttendanceData(Crud())));
        await editAttendanceController.sendEditAttendance();

        final teacherAttendanceController = Get.put(TeacherAttendanceController(TeacherAttendanceData(Crud())));
        await teacherAttendanceController.sendStoredAttendance();

        final plansController = Get.put(PlanController(PlanData(Crud())));
        await plansController.sendStoredPlans();

        final examsController = Get.put(ExamController(), permanent: true);
        await examsController.sendStoredExams();

        break;

      case "sync_subscription":
        SharedPreferences prefs = myServices.sharedPreferences;

        final subController = Get.put(SubscriptionController(), permanent: true);
        await subController.getDataSub(schoolId!, prefs);
        break;

      default:
        break;
    }

    /// إذا كان إشعارًا عاديًا يمكن عرضه
    if (message.notification != null) {
      final notification = NotificationModel(
        title: message.notification?.title ?? '🔔 إشعار',
        body: message.notification?.body ?? '',
        receivedAt: DateTime.now(),
        targetScreen: message.data['screen'],
      );
      NotificationController().addNotification(notification);
    }

    print('📥 تم استقبال إشعار في الخلفية: ${message.messageId}');
  } catch (e) {
    print("⚠️ خطأ أثناء تنفيذ رسالة الخلفية: $e");
  }
}

final UpdateChecker updateChecker = UpdateChecker();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await requestNotificationPermission();
  await initializeDateFormatting('ar');
  await initialServices();
  await Get.putAsync(() async {
    MyServices myServices = MyServices();
    myServices.sharedPreferences = await SharedPreferences.getInstance();
    return myServices;
  });
  await Firebase.initializeApp();
  NotificationController().initializeFCM();
  // FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  FirebaseMessaging.onBackgroundMessage(handleBackgroundFcm);
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/icon'); // أيقونة الإشعار
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  createNotificationChannel();
  Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: false,
  );

  runApp(const MyApp());

  // عرض الإشعار عند بدء التشغيل
  // showNotification("Welcome", "The app has started successfully!");
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    Get.put(InternetChecker());
    Get.put(MyServices());
    ThemeController themeController = Get.put(ThemeController());
    LocalController controller = Get.put(LocalController());
    Get.put(ColorController());

    return ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (context, child) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeController.theme,
            title: 'حلقتي',
            getPages: routes,
            translations: MyTranslation(),
            locale: controller.language,
            fallbackLocale: const Locale('en'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('ar', ''),
              Locale('en', ''),
            ],
          );
        });
  }
}
