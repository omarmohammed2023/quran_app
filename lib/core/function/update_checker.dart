import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constant/routes.dart';

// إدارة حالة التحميل عالمياً
class DownloadManager with ChangeNotifier {
  static final DownloadManager _instance = DownloadManager._internal();
  factory DownloadManager() => _instance;
  DownloadManager._internal();

  double _progress = 0;
  bool _isDownloading = false;
  String? _currentApkUrl;
  String? _currentFileName;
  Function(int received, int total)? _onProgressCallback;
  GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  double get progress => _progress;
  bool get isDownloading => _isDownloading;
  String? get currentFileName => _currentFileName;

  void reset() {
    _progress = 0;
    _isDownloading = false;
    _currentApkUrl = null;
    _currentFileName = null;
    _onProgressCallback = null;
    notifyListeners();
  }
}

class UpdateChecker {
  final String updateUrl = "https://appquran.fun/updates/update.json";
  final DownloadManager _downloadManager = DownloadManager();

  // دالة للتحقق من الأذونات
  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true;
  }

  Future<void> checkForUpdate(BuildContext context, {bool showIfNoUpdate = false}) async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      int currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;
      String currentVersion = packageInfo.version;

      final response = await http.get(Uri.parse(updateUrl));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        String latestVersion = data["latest_version"];
        int latestBuild = data["latest_build"];
        String apkUrl = data["apk_url"];
        bool mandatory = data["mandatory"] ?? false;
        String notes = data["notes"] ?? "";

        if (latestBuild > currentBuild || latestVersion != currentVersion) {
          _showUpdateDialog(context, apkUrl, notes, mandatory);
        } else if (showIfNoUpdate) {
          _showNoUpdateDialog(context);
        }
      }
    } catch (e) {
      debugPrint("❌ خطأ في التحقق من التحديث: $e");
      if (showIfNoUpdate) {
        _showErrorDialog(context, "فشل في التحقق من التحديثات");
      }
    }
  }

  void _showUpdateDialog(BuildContext context, String apkUrl, String notes, bool mandatory) {
    showDialog(
      context: context,
      barrierDismissible: !mandatory,
      builder: (context) => UpdateDialog(
        apkUrl: apkUrl,
        isMandatory: mandatory,
        notes: notes,
      ),
    );
  }

  void _showNoUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("لا توجد تحديثات"),
        content: Text("التطبيق محدث إلى آخر版本"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("موافق"),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("خطأ"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("موافق"),
          ),
        ],
      ),
    );
  }
}

class UpdateDialog extends StatefulWidget {
  final String apkUrl;
  final bool isMandatory;
  final String notes;

  const UpdateDialog({
    super.key,
    required this.apkUrl,
    required this.isMandatory,
    required this.notes,
  });

  @override
  _UpdateDialogState createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  final bool _hasError = false;
  final String _errorMessage = "";

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.update, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text("تحديث جديد متوفر", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(widget.notes, style: TextStyle(color: Colors.grey[700], height: 1.4)),
              SizedBox(height: 20),
              if (_hasError) ...[
                Icon(Icons.error, color: Colors.red, size: 40),
                SizedBox(height: 8),
                Text(_errorMessage, style: TextStyle(color: Colors.red)),
                SizedBox(height: 16),
                Row(
                  children: [
                    if (!widget.isMandatory)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("إلغاء", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                )
              ] else ...[
                Row(
                  children: [
                    if (!widget.isMandatory)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("لاحقًا", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                        ),
                      ),
                    SizedBox(
                      width: 8,
                    ),
                    Expanded(
                        child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => Get.toNamed(AppRoutes.updateScreen, arguments: widget.apkUrl),
                      child: Text("التحديث", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    )),
                  ],
                )
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// إضافة إلى التطبيق الرئيسي (مثال على كيفية الاستخدام)
