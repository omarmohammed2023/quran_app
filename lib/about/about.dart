import 'package:flutter/material.dart';
import 'package:system_quran/core/constant/imageasset.dart';
// import 'package:share/share.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('عن التطبيق'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // الصورة الرمزية
            Image.asset(
              AppImageAsset.login, // استبدل بمسار الصورة الخاصة بك
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),

            // اسم التطبيق
            const Text(
              'تطبيق إدارة المركز القرآني',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 20),

            // وصف التطبيق
            Text(
              'تطبيق متكامل لإدارة المركز القرآني، يتيح لك تسجيل الطلاب، تتبع الحضور، إدارة الحلقات، وإنشاء تقارير مفصلة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 30),

            // قائمة الميزات
            _buildFeatureList(),
            const SizedBox(height: 30),

            // معلومات الاتصال
            _buildContactInfo(),
            const SizedBox(height: 20),

            // نسخة التطبيق
            Text(
              'الإصدار 1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),

            // زر المشاركة
            ElevatedButton(
              onPressed: () {
                // مشاركة التطبيق
                _shareApp(context);
              },
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text('مشاركة التطبيق'),
            ),
          ],
        ),
      ),
    );
  }

  // قائمة الميزات
  Widget _buildFeatureList() {
    return Column(
      children: [
        _buildFeatureItem(Icons.people, 'إدارة الطلاب'),
        _buildFeatureItem(Icons.calendar_today, 'تتبع الحضور'),
        _buildFeatureItem(Icons.book, 'إدارة الحلقات'),
        _buildFeatureItem(Icons.assessment, 'تقارير مفصلة'),
        _buildFeatureItem(Icons.notifications, 'إشعارات لأولياء الأمور'),
      ],
    );
  }

  // عنصر الميزة
  Widget _buildFeatureItem(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(
        text,
        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
      ),
    );
  }

  // معلومات الاتصال
  Widget _buildContactInfo() {
    return Column(
      children: [
        _buildContactItem(
            Icons.email, 'info@qurancenter.com', 'mailto:info@qurancenter.com'),
        _buildContactItem(Icons.language, 'www.qurancenter.com',
            'https://www.qurancenter.com'),
        _buildContactItem(Icons.facebook, 'QuranCenterApp',
            'https://facebook.com/QuranCenterApp'),
        _buildContactItem(Icons.phone, '967775894594 +', 'tel:+967775894594'),
        _buildContactItem(Icons.phone, '967738558725 +', 'tel:+967738558725'),
      ],
    );
  }

  // عنصر الاتصال
  Widget _buildContactItem(IconData icon, String text, String url) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(
        text,
        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
      ),
      onTap: () async {
        await launchUrl(Uri.parse(url));
      },
    );
  }

  // مشاركة التطبيق
  void _shareApp(BuildContext context) {
    // final RenderBox box = context.findRenderObject() as RenderBox;
    // Share.share(
    //   'تحميل تطبيق إدارة المركز القرآني: https://www.qurancenter.com',
    //   subject: 'تطبيق إدارة المركز القرآني',
    //   sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
    // );
  }
}
