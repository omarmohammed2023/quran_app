// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// /// 🔔 دالة لمعالجة الإشعارات في الخلفية
// Future<void> handleBackgroundFcm(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   print("🔙 [Background] Title: ${message.notification?.title}");
//   print("🔙 [Background] Body: ${message.notification?.body}");
// }

// class FcmApi {
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   /// 🛠️ تهيئة الإشعارات
//   Future<void> initNotification() async {
//     await Firebase.initializeApp();

//     // 🚀 إعداد القناة للإشعارات المحلية
//     const AndroidNotificationChannel channel = AndroidNotificationChannel(
//       'high_importance_channel', // معرف القناة
//       'High Importance Notifications', // الاسم
//       description: 'This channel is used for important notifications.', // الوصف
//       importance: Importance.high,
//     );

//     // 🛡️ إعدادات Android
//     const AndroidInitializationSettings androidSettings =
//         AndroidInitializationSettings('@mipmap/icon');

//     // 🛡️ إعدادات iOS
//     // final IOSInitializationSettings iosSettings = IOSInitializationSettings(
//     //   requestAlertPermission: true,
//     //   requestBadgePermission: true,
//     //   requestSoundPermission: true,
//     // );

//     // 🔔 تهيئة الإشعارات المحلية
//     await _localNotificationsPlugin.initialize(
//       const InitializationSettings(android: androidSettings),
//       // onSelectNotification: (payload) => print("🔔 تم الضغط على الإشعار: $payload"),
//     );

//     // 🔥 إنشاء القناة (Android فقط)
//     await _localNotificationsPlugin
//         .resolvePlatformSpecificImplementation<
//             AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);

//     // 📝 طلب الأذونات
//     NotificationSettings settings = await _firebaseMessaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     print('🔑 إذن الإشعارات: ${settings.authorizationStatus}');

//     // 🎯 الحصول على التوكن
//     String? token = await _firebaseMessaging.getToken();
//     print("🔑 Token: $token");

//     // 📥 التعامل مع الإشعارات في الخلفية
//     FirebaseMessaging.onBackgroundMessage(handleBackgroundFcm);

//     // 📲 الإشعارات أثناء استخدام التطبيق
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       print("📲 [Foreground] Title: ${message.notification?.title}");
//       print("📲 [Foreground] Body: ${message.notification?.body}");

//       _showLocalNotification(message);
//     });

//     // 🚀 التعامل مع الضغط على الإشعار بعد فتح التطبيق
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       print("🚀 [OpenedApp] Title: ${message.notification?.title}");
//       print("🚀 [OpenedApp] Body: ${message.notification?.body}");
//     });
//   }

//   /// 🔔 عرض الإشعارات المحلية في المقدمة
//   Future<void> _showLocalNotification(RemoteMessage message) async {
//     const AndroidNotificationDetails androidDetails =
//         AndroidNotificationDetails(
//       'high_importance_channel',
//       'High Importance Notifications',
//       channelDescription: 'This channel is used for important notifications.',
//       importance: Importance.high,
//       priority: Priority.high,
//     );

//     const NotificationDetails notificationDetails =
//         NotificationDetails(android: androidDetails);

//     await _localNotificationsPlugin.show(
//       0, // معرف الإشعار
//       message.notification?.title ?? '🔔 إشعار',
//       message.notification?.body ?? '',
//       notificationDetails,
//       payload: 'بيانات مخصصة هنا',
//     );
//   }
// }
