import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constant/color.dart';
import '../controller/test_quran_controller.dart';
import '../data/test_quran_model.dart';

class QuranTestScreen extends StatelessWidget {
  final QuranTestController _controller = Get.find();

  QuranTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: Obx(() => Text(
              ' سورة ${_controller.currentAyah.value.surahName} ',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Amiri',
              ),
            )),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.text_decrease,
              size: 18,
            ),
            onPressed: _controller.decreaseFontSize,
          ),
          IconButton(
            icon: Icon(
              Icons.text_increase,
              size: 18,
            ),
            onPressed: _controller.increaseFontSize,
          ),
          IconButton(
            icon: Icon(
              Icons.info_outline,
              color: Colors.white,
            ),
            onPressed: _showTestInfo,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF5F5F5)],
          ),
        ),
        child: Obx(() {
          if (_controller.showResult.value) {
            return _buildResultScreen();
          }
          if (_controller.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          }
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: ListView(
              // crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'السؤال رقم ${_controller.currentIndex.value + 1}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Amiri',
                    color: Color.fromARGB(255, 245, 55, 55),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'أكمل من قوله تعالى',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    fontFamily: 'Amiri',
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // ... عناصر أخرى
                        _buildZoomableAyahText(),
                        // ... عناصر أخرى
                      ],
                    ),
                  ),
                ),
                Card(
                  color: AppColor.background,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bookmark_border,
                            size: 16, color: Colors.grey),
                        SizedBox(width: 5),
                        Text(
                          'سورة ${_controller.currentAyah.value.surahName} - الصفحة ${_controller.currentAyah.value.pageNumber}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[900],
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // أزرار التحكم الرئيسية
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _controller.previousAyah,
                        icon: Icon(Icons.arrow_back),
                        label: Text('الآية السابقة',
                            style: TextStyle(fontFamily: 'Tajawal')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _controller.nextAyah,
                        icon: Text('الآية التالية',
                            style: TextStyle(fontFamily: 'Tajawal')),
                        label: Icon(Icons.arrow_forward),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),

                // أزرار الإجراءات
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAnswerDialog(isNewQuestion: true),
                        icon: Icon(Icons.refresh),
                        label: Text('سؤال جديد',
                            style: TextStyle(fontFamily: 'Tajawal')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _showAnswerDialog(isNewQuestion: false),
                        icon: Icon(
                          Icons.flag,
                          color: Colors.black,
                        ),
                        label: Text('إنهاء الاختبار',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Tajawal')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _showAnswerDialog({required bool isNewQuestion}) {
    Get.defaultDialog(
      title: 'تقييم الإجابة',
      titleStyle: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
      content: Column(
        children: [
          Text('هل كانت إجابتك صحيحة؟',
              style: TextStyle(fontFamily: 'Tajawal')),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  _controller.markAnswer(true);

                  if (isNewQuestion) {
                    _controller.getNewRandomAyah();
                  } else {
                    _controller.endTest();
                  }
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('نعم', style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () {
                  _controller.markAnswer(false);

                  if (isNewQuestion) {
                    _controller.getNewRandomAyah();
                  } else {
                    _controller.endTest();
                  }
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('لا', style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('إلغاء'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events, size: 60, color: Colors.amber),
                    SizedBox(height: 20),
                    Text('نتيجة الاختبار',
                        style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold)),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatCard(
                            'الإجابات الصحيحة',
                            '${_controller.correctAnswers.value}',
                            Colors.green),
                        _buildStatCard('الإجابات الخاطئة',
                            '${_controller.wrongAnswers.value}', Colors.red),
                      ],
                    ),
                    SizedBox(height: 20),
                    LinearProgressIndicator(
                      value: _controller.correctAnswers.value /
                          _controller.totalQuestions.value,
                      minHeight: 10,
                      backgroundColor: Colors.red[100],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                    SizedBox(height: 20),
                    Text(
                        'النسبة المئوية: ${(_controller.correctAnswers.value / _controller.totalQuestions.value * 100).toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            if (_controller.weakAyahs.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text('الآيات التي تحتاج مراجعة:',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              SizedBox(height: 10),
              ..._controller.weakAyahs.map((ayah) => _buildWeakAyahCard(ayah)),
              SizedBox(height: 20),
              // ElevatedButton(
              //   onPressed: _controller.retestWrongAnswers,
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: Colors.orange,
              //     padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              //   ),
              //   child: Text('إعادة الاختبار على الآيات الخاطئة',
              //       style: TextStyle(fontSize: 18)),
              // ),
              SizedBox(height: 10),
            ],
            ElevatedButton(
              onPressed: () {
                _controller.resetTest();
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF34B199),
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: Text('بدء اختبار جديد', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(fontSize: 16)),
        SizedBox(height: 5),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ),
      ],
    );
  }

  Widget _buildWeakAyahCard(QuranAyah ayah) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              'سورة ${ayah.surahName} - آية ${ayah.ayahNumber}',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              ayah.ayahText,
              style: TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }

  void _showTestInfo() {
    Get.defaultDialog(
      title: 'معلومات الاختبار',
      titleStyle: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
      content: Column(
        children: [
          Text('1. اضغط "الآية السابقة" أو "الآية التالية" للتنقل بين الآيات',
              style: TextStyle(fontFamily: 'Tajawal')),
          SizedBox(height: 10),
          Text('2. اضغط "سؤال جديد" للحصول على آية عشوائية',
              style: TextStyle(fontFamily: 'Tajawal')),
          SizedBox(height: 10),
          Text('3. استخدم أزرار حجم الخط لتعديل حجم النص',
              style: TextStyle(fontFamily: 'Tajawal')),
        ],
      ),
      confirm: ElevatedButton(
        onPressed: () => Get.back(),
        child: Text('حسناً', style: TextStyle(fontFamily: 'Tajawal')),
      ),
    );
  }

  Widget _buildZoomableAyahText() {
    return SizedBox(
      height: 400,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: (details) {
          _controller.saveInitialFontSize();
        },
        onScaleUpdate: (details) {
          _controller.updateFontSizeByScale(details.scale);
        },
        child: Obx(() => SingleChildScrollView(
              child: Text(
                _controller.currentAyah.value.ayahText,
                style: TextStyle(
                  fontSize: _controller.fontSize.value,
                  fontFamily: 'PlayfairDisplay',
                  height: 1.8,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            )),
      ),
    );
  }
}
