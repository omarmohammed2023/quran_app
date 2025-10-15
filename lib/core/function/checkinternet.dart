import 'dart:io';
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

final Connectivity _connectivity = Connectivity();
final Connectivity _connectivity2 = Connectivity();

/// 🔹 فحص سريع لمعرفة إذا كان هناك إنترنت فعلي بالـ DNS (Google)
checkInternet() async {
  try {
    var result = await InternetAddress.lookup("google.com");
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      print("Connected: true");
      return true;
    }
  } on SocketException catch (_) {
    print("Connected: false");
    return false;
  }
  return false;
}

/// 🔹 فحص هل هناك اتصال بشبكة (WiFi أو بيانات)
Future<bool> hasNetworkConnection() async {
  var connectivityResult = await _connectivity2.checkConnectivity();
  print("حالة الاتصال: $connectivityResult");
  return connectivityResult != ConnectivityResult.none;
}

class InternetChecker extends GetxController {
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  RxBool isConnected = true.obs; // هل هناك إنترنت فعلي
  RxBool isHasConnected = true.obs; // هل هناك اتصال بالشبكة
  final List<Function(bool)> _callbacks = []; // قائمة لتخزين الدوال المسجلة

  @override
  void onInit() {
    super.onInit();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    _checkInitialConnection(); // ✅ فحص أولي عند التشغيل
  }

  /// 🔹 فحص أولي عند بداية التطبيق
  Future<void> _checkInitialConnection() async {
    var result = await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);
  }

  /// 🔹 تحدّث حالة الاتصال تلقائيًا عند تغير الشبكة
  void _updateConnectionStatus(ConnectivityResult result) async {
    // هل الجهاز متصل بشبكة (WiFi أو بيانات)؟
    bool hasConnection = result != ConnectivityResult.none;
    isHasConnected.value = hasConnection;

    // إذا متصل بشبكة، نتحقق بذكاء من الإنترنت الفعلي
    bool connected = false;
    if (hasConnection) {
      connected = await _hasInternetConnectionSmart();
    }

    isConnected.value = connected;

    // تنفيذ جميع الدوال المسجلة في حال تغير الحالة
    for (var callback in _callbacks) {
      callback(connected);
    }

    print("📶 شبكة: $hasConnection | 🌐 إنترنت فعلي: $connected");
  }

  /// 🔍 فحص ذكي للإنترنت — يتحمل ضعف الشبكة
  Future<bool> _hasInternetConnectionSmart() async {
    const testUrls = ['https://www.google.com', 'https://www.cloudflare.com', 'https://1.1.1.1'];

    for (int attempt = 0; attempt < 2; attempt++) {
      for (var url in testUrls) {
        try {
          final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
          if (response.statusCode == 200) return true;
        } catch (_) {
          // نتابع للمحاولة التالية
        }
      }
      await Future.delayed(const Duration(seconds: 2)); // انتظار بسيط قبل الإعادة
    }
    return false;
  }

  // تسجيل دالة جديدة لمراقبة التغيرات
  void registerCallback(Function(bool) callback) {
    _callbacks.add(callback);
  }

  // إلغاء تسجيل دالة
  void unregisterCallback(Function(bool) callback) {
    _callbacks.remove(callback);
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
