import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({super.key});

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  bool _isChecking = true;
  bool _updateAvailable = false;
  bool _hasError = false;
  String _errorMessage = "";
  String _appVersion = "";
  String _appVersionNew = "";
  String? _updateUrl;
  String _updateNotes = "";

  @override
  void initState() {
    super.initState();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    try {
      setState(() {
        _isChecking = true;
        _hasError = false;
      });

      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;
      final currentVersion = packageInfo.version;

      setState(() {
        _appVersion = "الإصدار الحالي $currentVersion (Build $currentBuild)";
      });

      // جلب معلومات التحديث
      final response = await http.get(Uri.parse("https://appquran.fun/updates/update.json"));

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        final latestVersion = data["latest_version"];
        final latestBuild = data["latest_build"];
        final apkUrl = data["apk_url"];
        final notes = data["notes"] ?? "";
        setState(() {
          _appVersionNew = "الإصدار الجديد $latestVersion (Build $latestBuild)";
        });
        if (latestBuild > currentBuild || latestVersion != currentVersion) {
          setState(() {
            _updateAvailable = true;
            _updateUrl = apkUrl;
            _updateNotes = notes;
          });
        } else {
          setState(() {
            _updateAvailable = false;
            _updateNotes = "التطبيق محدث إلى آخر إصدار";
          });
        }
      } else {
        throw Exception("فشل في جلب بيانات التحديث");
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = "خطأ في التحقق من التحديثات: $e";
      });
    } finally {
      setState(() {
        _isChecking = false;
      });
    }
  }

  Future<void> _openDownloadInBrowser() async {
    if (_updateUrl != null) {
      final uri = Uri.parse(_updateUrl!);

      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("التحديثات"),
        centerTitle: true,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // أيقونة التحديث
            Icon(
              Icons.system_update,
              size: 80,
              color: _isChecking
                  ? Colors.grey
                  : _updateAvailable
                      ? Colors.red
                      : Colors.blue,
            ),
            const SizedBox(height: 20),

            // حالة التحميل
            if (_isChecking) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              const Text("جاري التحقق من التحديثات..."),
            ],

            // في حالة وجود خطأ
            if (_hasError) _buildErrorSection(),

            // في حالة عدم وجود تحديث
            if (!_isChecking && !_hasError && !_updateAvailable) _buildNoUpdateSection(),

            // في حالة وجود تحديث
            if (!_isChecking && !_hasError && _updateAvailable) _buildUpdateAvailableSection(),

            const Spacer(),

            // أزرار التحكم

            if (!_isChecking && !_hasError && _updateAvailable) _buildUpdateButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorSection() {
    return Column(
      children: [
        const Icon(Icons.error_outline, size: 50, color: Colors.red),
        const SizedBox(height: 16),
        const Text("حدث خطأ", style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(_errorMessage, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildNoUpdateSection() {
    return Column(
      children: [
        const Text("لا توجد تحديثات متاحة", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(_appVersion, style: TextStyle(color: Colors.grey[600])),
        const SizedBox(height: 16),
        const Text("التطبيق محدث إلى آخر إصدار", style: TextStyle(fontSize: 16)),
      ],
    );
  }

  Widget _buildUpdateAvailableSection() {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text("تحديث جديد متوفر!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 8),
            Text(_appVersion, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text(_appVersionNew, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 20),
            const Text("ملاحظات التحديث:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_updateNotes, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 20),
            const Text("سيتم فتح المتصفح لتحميل التحديث", style: TextStyle(color: Colors.blue)),
          ],
        ),
      ),
    );
  }

  Widget _buildUpdateButtons() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _openDownloadInBrowser,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            minimumSize: const Size(double.infinity, 50),
          ),
          child: const Text("تحميل التحديث",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

// كيفية الاستخدام من أي مكان في التطبيق
  void openUpdateScreen(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const UpdateScreen()));
  }
}
