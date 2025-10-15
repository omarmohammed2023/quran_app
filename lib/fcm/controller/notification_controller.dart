import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/constant/routes.dart';
import '../../attendance/controller/attendance_controller.dart';
import '../../attendance/data/attendance_data.dart';
import '../../attendance_teacher/controller/attendance_tech_controller.dart';
import '../../attendance_teacher/data/attendance_teach_data.dart';
import '../../core/function/checkinternet.dart';
import '../../core/service/services.dart';
import '../../daily_report/controller/dailt_report_controller.dart';
import '../../daily_report/data/daily_report_data.dart';
import '../../exam/exams/controller/exam_controller.dart';
import '../../main.dart';
import '../../month_report/data/month_report_data.dart';
import '../../plans/controller/plans_controller.dart';
import '../../plans/data/plans_data.dart';
import '../../session/data/model/session_model.dart';
import '../../subscriptions/controller/sub_controller.dart';
import '../data/model/notification_model.dart';
import '../data/notification_data.dart';

class NotificationController extends GetxController {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  ApiService apiService = Get.put(ApiService());
  final MyServices myServices = Get.find();
  final RxString selectedSession = "".obs;
  final RxList<SessionModel> sessions = <SessionModel>[].obs;
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  bool listenersInitialized = false;
  final RxList<Map<String, dynamic>> parentsWithTokens =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoadingParents = false.obs;
  final RxList<Map<String, dynamic>> teachersWithTokens =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoadingTeachers = false.obs;

  @override
  void onInit() {
    super.onInit();
    initializeFCM();
    loadLocalSessions();
    _loadSavedNotifications();
  }

  Future<void> loadParentsWithTokens(String sessionId) async {
    try {
      if (sessionId.isEmpty) {
        throw Exception('Session ID cannot be empty');
      }

      isLoadingParents.value = true;
      update();
      parentsWithTokens.clear();

      final sharedPrefs = myServices.sharedPreferences;
      final schoolId =
          int.tryParse(sharedPrefs.getString("schoolId") ?? "0") ?? 0;

      if (schoolId <= 0) {
        throw Exception('Invalid school ID');
      }

      final response = await apiService.getParentsWithTokens(
        sessionId: sessionId,
        schoolId: schoolId,
      );

      if (response['status']?.toString().toLowerCase() == 'success') {
        final data = response['data'];
        if (data is List) {
          parentsWithTokens.assignAll(data.cast<Map<String, dynamic>>());
        } else {
          throw Exception('Invalid data format received from API');
        }
      } else {
        final errorMessage = response['message']?.toString() ??
            'فشل في جلب بيانات أولياء الأمور';
        throw Exception(errorMessage);
      }
    } on Exception catch (e) {
      Get.snackbar(
        '❌ خطأ',
        'حدث خطأ أثناء جلب بيانات أولياء الأمور: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoadingParents.value = false;
      update();
    }
  }

  Future<void> loadTeachersWithTokens() async {
    try {
      isLoadingTeachers.value = true;
      update();
      teachersWithTokens.clear();

      final sharedPrefs = myServices.sharedPreferences;
      final schoolId =
          int.tryParse(sharedPrefs.getString("schoolId") ?? "0") ?? 0;

      if (schoolId <= 0) {
        throw Exception('Invalid school ID');
      }

      final response =
          await apiService.getTeachersWithTokens(schoolId: schoolId);

      if (response['status']?.toString().toLowerCase() == 'success') {
        final data = response['data'];
        if (data is List) {
          teachersWithTokens.assignAll(data.cast<Map<String, dynamic>>());
        } else {
          throw Exception('Invalid data format received from API');
        }
      } else {
        final errorMessage =
            response['message']?.toString() ?? 'فشل في جلب بيانات المدرسين';
        throw Exception(errorMessage);
      }
    } on Exception catch (e) {
      Get.snackbar(
        '❌ خطأ',
        'حدث خطأ أثناء جلب بيانات المدرسين: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoadingTeachers.value = false;
      update();
    }
  }

  Future<void> loadLocalSessions() async {
    final sessionData = await MonthReportData(Crud()).getSessionsFromLocal();
    sessions.assignAll(sessionData.map((data) => SessionModel.fromJson(data)));
  }

  Future<void> initializeFCM() async {
    if (listenersInitialized) return;

    print("🛠️ جاري تهيئة إدارة الإشعارات...");

    final NotificationSettings settings =
        await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("🔑 صلاحية الإشعارات: ${settings.authorizationStatus}");

    final String? token = await _firebaseMessaging.getToken();
    print("📱 FCM Token: $token");

    // تهيئة الإشعارات المحلية
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/icon');

    // final DarwinInitializationSettings initializationSettingsIOS =
    //     DarwinInitializationSettings(
    //   requestAlertPermission: true,
    //   requestBadgePermission: true,
    //   requestSoundPermission: true,
    //   onDidReceiveLocalNotification: (id, title, body, payload) async {
    //     print('📲 تم استقبال إشعار محلي على iOS:');
    //     print('   - ID: $id');
    //     print('   - Title: $title');
    //     print('   - Body: $body');
    //     print('   - Payload: $payload');
    //   },
    // );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,

      // iOS: initializationSettingsIOS,
    );

    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        try {
          if (response.payload != null) {
            final payload = jsonDecode(response.payload!);
            print('   - Payload مفكوك: $payload');
            _handleNotificationNavigation(payload['screen']);

            // إضافة الإشعار إلى القائمة إذا لزم الأمر
            if (payload['data'] != null) {
              final notification = NotificationModel.fromMap(payload['data']);
              addNotification(notification);
            }
          } else {
            print('   - لا يوجد payload');
            _handleNotificationNavigation(null);
          }
        } catch (e) {
          print('❌ خطأ في تحليل payload: $e');
          _handleNotificationNavigation(null);
        }
      },
    );

    // معالجة الإشعارات في الواجهة الأمامية
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      handleBackgroundMessage(message);
      if (message.notification != null) {
        _handleForegroundNotification(message);
      }
    });

    // معالجة عند النقر على الإشعار والتطبيق في الخلفية
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data.isNotEmpty) {
        _handleNotificationNavigation(message.data['screen']);
      } else {
        _handleNotificationNavigation(null);
      }
    });

    // معالجة الإشعار عند فتح التطبيق من حالة الإغلاق
    final RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationNavigation(initialMessage.data['screen']);
    }

    listenersInitialized = true;
  }

  void _handleForegroundNotification(RemoteMessage message) {
    final notification = NotificationModel(
      title: message.notification?.title ?? '🔔 إشعار',
      body: message.notification?.body ?? '',
      receivedAt: DateTime.now(),
      targetScreen: message.data['screen'],
    );

    addNotification(notification);

    if (message.notification != null) {
      _showLocalNotification(notification);
    }
  }

  Future<void> _showLocalNotification(NotificationModel notification) async {
    final int notificationId =
        DateTime.now().millisecondsSinceEpoch.remainder(100000);

    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'هذا القناة للإشعارات الهامة',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      colorized: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    final payload = jsonEncode({
      'screen': notification.targetScreen,
      'data': notification.toMap(),
    });

    await _localNotificationsPlugin.show(
      notificationId,
      notification.title,
      notification.body,
      notificationDetails,
      payload: payload,
    );
  }

  Future<void> addNotification(NotificationModel notification) async {
    notifications.insert(0, notification);
    await _saveNotifications();
    print('💾 تم حفظ الإشعار في التخزين المحلي');
  }

  Future<void> _saveNotifications() async {
    final prefs = myServices.sharedPreferences;
    final notificationList = notifications.map((n) => n.toMap()).toList();
    prefs.setString('notifications', jsonEncode(notificationList));
  }

  Future<void> _loadSavedNotifications() async {
    final prefs = myServices.sharedPreferences;
    final data = prefs.getString('notifications');

    if (data != null) {
      try {
        final List<dynamic> decoded = jsonDecode(data);
        notifications.assignAll(
          decoded.map(
              (map) => NotificationModel.fromMap(map as Map<String, dynamic>)),
        );
        print("✅ تم تحميل ${notifications.length} إشعارات محفوظة.");
      } catch (e) {
        print('❌ خطأ في تحليل الإشعارات المحفوظة: $e');
      }
    } else {
      print("🚫 لا توجد إشعارات محفوظة.");
    }
  }

  Future<void> deleteNotification(int index) async {
    if (index >= 0 && index < notifications.length) {
      final deleted = notifications.removeAt(index);
      await _saveNotifications();
      print("🗑️ تم حذف الإشعار:");
      print('   - الفهرس: $index');
      print('   - العنوان: ${deleted.title}');
      print('   - الوقت: ${deleted.receivedAt}');
    }
  }

  Future<void> clearNotifications() async {
    print("🧹 جاري مسح جميع الإشعارات...");
    notifications.clear();
    final prefs = myServices.sharedPreferences;
    prefs.remove('notifications');
    print("✅ تم حذف جميع الإشعارات.");
  }

  void _handleNotificationNavigation(String? screen) {
    print('''
    🧭 معالجة تنقل الإشعار:
    - الشاشة المطلوبة: $screen
    - المسار الحالي: ${Get.currentRoute}
    ''');

    if (screen == null) {
      print('🚫 لا يوجد شاشة محددة في الإشعار');
      return;
    }

    final Map<String, String> routes = {
      'notifications': AppRoutes.notifications,
      'attendance': AppRoutes.attendanceScreen,
      'AttendanceReportParentScreen': AppRoutes.parentDashboardScreen,
    };

    if (routes.containsKey(screen)) {
      final route = routes[screen]!;
      print('🔄 جاري التنقل إلى: $route');

      if (Get.currentRoute != route) {
        Get.toNamed(route);
        print('✅ تم التنقل بنجاح إلى: $route');
      } else {
        print('ℹ️ نحن بالفعل على الصفحة المطلوبة: $route');
      }
    } else {
      print('🚫 لا يوجد مسار مطابق لـ: $screen');
      Get.snackbar(
        '🔔 إشعار',
        'تم الضغط على الإشعار، ولكن لم يتم تحديد شاشة.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
