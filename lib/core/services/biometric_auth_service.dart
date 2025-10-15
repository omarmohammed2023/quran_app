import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:shared_preferences/shared_preferences.dart';

class BiometricAuthService {
  final LocalAuthentication _auth = LocalAuthentication();
  final RxBool isAvailable = false.obs;
  final RxBool isEnabled = false.obs;

  // مفتاح لتخزين حالة تفعيل البصمة في التخزين المحلي
  static const String _biometricEnabledKey = 'show_biometric_prompt_on_start';

  // مفاتيح لتخزين بيانات تسجيل الدخول
  static const String _usernameKey = 'biometric_username';
  static const String _passwordKey = 'biometric_password';

  // تهيئة الخدمة
  Future<void> init() async {
    // التحقق من توفر البصمة في الجهاز
    isAvailable.value = await _checkBiometricAvailability();
    // التحقق من تفعيل البصمة للتسجيل
    isEnabled.value = await isBiometricEnabled();
  }

  // التحقق مما إذا كان الجهاز يدعم البصمة
  Future<bool> _checkBiometricAvailability() async {
    try {
      // التحقق من توفر المصادقة البيومترية
      final canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final canAuthenticate =
          canAuthenticateWithBiometrics || await _auth.isDeviceSupported();

      return canAuthenticate;
    } on PlatformException catch (e) {
      print('خطأ في التحقق من توفر البصمة: $e');
      return false;
    }
  }

  // التحقق من أنواع البصمات المتاحة
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      print('خطأ في جلب أنواع البصمات المتاحة: \$e');
      return [];
    }
  }

  // تنفيذ المصادقة بالبصمة
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'قم بوضع إصبعك على قارئ البصمة للدخول',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
          useErrorDialogs: true,
        ),
      );
    } on PlatformException catch (e) {
      print('خطأ في المصادقة بالبصمة: ${e.message}');

      if (e.code == auth_error.notEnrolled) {
        // المستخدم ليس لديه بصمات مسجلة
        Get.snackbar(
          'البصمة غير مفعلة',
          'يرجى تسجيل البصمة في إعدادات الجهاز أولاً',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        // تم قفل المصادقة بسبب محاولات خاطئة كثيرة
        Get.snackbar(
          'تم قفل المصادقة',
          'يرجى إعادة تفعيل البصمة من إعدادات الجهاز',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        // أي خطأ آخر
        Get.snackbar(
          'خطأ في البصمة',
          'حدث خطأ أثناء المصادقة: ${e.message}',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return false;
    }
  }

  // تخزين بيانات تسجيل الدخول لاستخدامها مع البصمة
  Future<void> saveBiometricCredentials(
      String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    String? oldUsername = prefs.getString(_usernameKey);

    // إذا كان هناك حساب قديم ومختلف عن الجديد
    if (oldUsername != null && oldUsername != username) {
      // عرض رسالة تأكيد للمستخدم
      bool? keepNewAccount = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('تغيير الحساب'),
          content: const Text('هل تريد استبدال الحساب القديم بالحساب الجديد؟'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false), // إلغاء
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true), // نعم
              child: const Text('نعم'),
            ),
          ],
        ),
      );

      // إذا المستخدم رفض التغيير
      if (keepNewAccount != true) {
        return;
      } else {
        Get.back();
      }
    }

    // تخزين الحساب الجديد
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_passwordKey, password);
    await prefs.setBool(_biometricEnabledKey, true);
    isEnabled.value = true;

    print('تم حفظ الحساب الجديد للبصمة: $username');
  }

  // حذف بيانات تسجيل الدخول المرتبطة بالبصمة
  Future<void> clearBiometricCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usernameKey);
    await prefs.remove(_passwordKey);
    await prefs.setBool(_biometricEnabledKey, false);
    isEnabled.value = false;
  }

  // التحقق مما إذا كان المستخدم مفعل لتسجيل الدخول بالبصمة
  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    bool isEnabled = prefs.getBool(_biometricEnabledKey) ?? false;
    return isEnabled;
  }

  // استرداد بيانات تسجيل الدخول المرتبطة بالبصمة
  Future<Map<String, String?>> getBiometricCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'username': prefs.getString(_usernameKey),
      'password': prefs.getString(_passwordKey),
    };
  }
}
