import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:system_quran/linkapi.dart';

import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';

class ApiService {
  /// 🚀 إرسال إشعار إلى السيرفر
  static Future<Map<String, dynamic>> sendNotification({
    String? role,
    String? userId,
    int? schoolId,
    String? sessionId,
    String? title,
    String? body,
    String? target // options: 'teachers', 'parents', 'all'
    ,
    required List<String> excludedTokens,
  }) async {
    final url = Uri.parse(AppLink.sendNotification);

    try {
      final response = await http.post(url, body: {
        "target": target,
        "role": role,
        "user_id": userId ?? "",
        "school_id": schoolId.toString(),
        "session_id": sessionId ?? 0.toString(),
        "title": title ?? "📢 إشعار جديد",
        "body": body ?? "لديك رسالة جديدة.",
        'excluded_tokens': jsonEncode(excludedTokens),
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          print("✅ الإشعار أُرسل بنجاح: ${data['message']}");
          return {
            "status": "success",
            "message": data['message'],
            "sent": data['sent']
          };
        } else {
          print("⚠️ فشل في الإرسال: ${data['message']}");
          return {"status": "failure", "message": data['message']};
        }
      } else {
        print("❌ خطأ في الاستجابة: ${response.statusCode}");
        return {"status": "failure", "message": "خطأ في الاتصال بالسيرفر."};
      }
    } catch (e) {
      print("❌ استثناء أثناء الإرسال: $e");
      return {"status": "failure", "message": "حدث خطأ غير متوقع."};
    }
  }

  Future<Map<String, dynamic>> getParentsWithTokens({
    required String sessionId,
    required int schoolId,
  }) async {
    try {
      var response = await Crud().postData(
        AppLink.getParentsWithTokens,
        {
          'session_id': sessionId,
          'school_id': schoolId.toString(),
        },
      );

      return response.fold(
        (left) {
          // Handle error cases
          if (left == StatusRequest.offlineFailure) {
            throw Exception('No internet connection');
          } else {
            throw Exception('Server error occurred');
          }
        },
        (right) {
          // Return the successful response
          return right as Map<String, dynamic>;
        },
      );
    } catch (e) {
      throw Exception('Failed to load parents with tokens: $e');
    }
  }

  Future<Map<String, dynamic>> getTeachersWithTokens({
    required int schoolId,
  }) async {
    try {
      var response = await Crud().postData(
        AppLink.getTeachersWithTokens,
        {
          'school_id': schoolId.toString(),
        },
      );

      return response.fold(
        (left) {
          // Handle error cases
          if (left == StatusRequest.offlineFailure) {
            throw Exception('No internet connection');
          } else {
            throw Exception('Server error occurred');
          }
        },
        (right) {
          // Return the successful response
          return right as Map<String, dynamic>;
        },
      );
    } catch (e) {
      throw Exception('Failed to load teachers with tokens: $e');
    }
  }
}
