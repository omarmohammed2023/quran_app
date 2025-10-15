import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:system_quran/linkapi.dart';

Future<void> saveFcmToken(
    String userId, String userType, String schoolId) async {
  String? token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM Token: $token");

  if (token != null) {
    var url = Uri.parse(AppLink.addToken);

    var response = await http.post(url, body: {
      "id_user": userId,
      "user_type": userType,
      "fcm_token": token,
      "school_id": schoolId
    }
        // headers: {"Content-Type": "application/json"},
        );
    print(response.body);
    if (response.statusCode == 200) {
      print("✅ تم حفظ التوكين بنجاح.");
    } else {
      print("❌ فشل في حفظ التوكين.");
    }
  }
}

Future<void> deleteFcmToken(String userId, String userType) async {
  var url = Uri.parse(AppLink.deleteToken);
  var response = await http.post(
    url,
    body: {
      "id_user": userId,
      "user_type": userType,
    },
  );

  if (response.statusCode == 200) {
    var responseData = jsonDecode(response.body);
    if (responseData["status"] == "success") {
      print("🗑️ تم حذف التوكين بنجاح: ${responseData["message"]}");
    } else {
      print("⚠️ فشل في حذف التوكين: ${responseData["message"]}");
    }
  } else {
    print("❌ خطأ في الاتصال بالسيرفر. كود الحالة: ${response.statusCode}");
  }
}
