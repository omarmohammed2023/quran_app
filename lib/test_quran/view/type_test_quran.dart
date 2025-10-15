import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quran/quran.dart' as quran;
import 'package:system_quran/core/constant/routes.dart';
import '../../core/constant/color.dart';
import '../controller/test_quran_controller.dart';

class TestTypeSelectionScreen extends StatelessWidget {
  final QuranTestController _controller = Get.put(QuranTestController());
  final TextEditingController start = TextEditingController();
  final TextEditingController end = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  TestTypeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          //  Color(0xFF34B199)
          backgroundColor: AppColor.primaryColor,
          title: Text('أختبار حفظك من القرآن الكريم',
              style: TextStyle(
                  fontFamily: 'Tajawal', fontSize: 18, color: Colors.black)),
          centerTitle: true,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
        ),
        body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Colors.white, Color(0xFFF5F5F5)]),
            ),
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height -
                          40, // 40 هو قيمة البادينج
                    ),
                    child: Column(
                      // توزيع المساحة بين العناصر
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('اختر طريقة الاختبار:',
                                style: TextStyle(
                                  fontSize: 22,
                                  color: const Color.fromARGB(255, 54, 48, 48),
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Tajawal',
                                )),
                            SizedBox(height: 20),
                            Obx(() => _buildTestTypeCard(
                                  'اختبار سورة معينة',
                                  'اختبر حفظك لسورة محددة',
                                  Icons.bookmark,
                                  TestType.surah,
                                  _controller.testType.value == TestType.surah,
                                )),
                            SizedBox(height: 20),
                            Obx(() => _buildTestTypeCard(
                                  'اختبار صفحات معينة',
                                  'اختبر حفظك لنطاق صفحات محددة',
                                  Icons.book,
                                  TestType.page,
                                  _controller.testType.value == TestType.page,
                                )),
                            SizedBox(height: 40),
                            Obx(() => AnimatedSwitcher(
                                  duration: Duration(milliseconds: 300),
                                  child: _controller.testType.value ==
                                          TestType.surah
                                      ? _buildSurahSelection()
                                      : _buildPageRangeSelection(),
                                )),
                          ],
                        ),
                        SizedBox(height: 20),
                        Obx(() => _controller.isLoading.value
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: () async {
                                  if (_formKey.currentState!.validate()) {
                                    await _controller.startNewTest();
                                    if (_controller
                                        .errorMessage.value.isEmpty) {
                                      Get.toNamed(AppRoutes.quranTestScreen);
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColor.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 40),
                                ),
                                child: Text('بدء الاختبار',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: 'Tajawal',
                                    )),
                              )),
                        Obx(() => _controller.errorMessage.value.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.only(top: 0),
                                child: Text(
                                  _controller.errorMessage.value,
                                  style: TextStyle(color: Colors.red),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : SizedBox(height: 0)),
                      ],
                    ),
                  ),
                ),
              ),
            )));
  }

  Widget _buildTestTypeCard(String title, String subtitle, IconData icon,
      TestType type, bool isSelected) {
    return InkWell(
      onTap: () => _controller.testType(type),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: isSelected
              ? BorderSide(color: AppColor.primaryColor, width: 2)
              : BorderSide.none,
        ),
        color: isSelected ? Color(0xFFE1F5FE) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: AppColor.primaryColor),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
                        )),
                    Text(subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontFamily: 'Tajawal',
                        )),
                  ],
                ),
              ),
              Radio<TestType>(
                value: type,
                groupValue: _controller.testType.value,
                onChanged: (value) => _controller.testType(value!),
                activeColor: AppColor.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahSelection() {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('اختر السورة:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Tajawal',
                )),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Obx(() => DropdownButton<int>(
                    isExpanded: true,
                    value: _controller.selectedSurah.value,
                    items: List.generate(114, (index) => index + 1)
                        .map((surahNum) => DropdownMenuItem(
                              value: surahNum,
                              child: Text(
                                'سورة ${quran.getSurahNameArabic(surahNum)}',
                                style: TextStyle(fontFamily: 'Tajawal'),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) => _controller.selectedSurah(value!),
                    underline: SizedBox(),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageRangeSelection() {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('حدد الصفحات التي تريد الاختبار بها:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Tajawal',
                )),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildPageInputField(
                    label: 'من',
                    con: start,
                    onChanged: (value) {
                      if (value != null) {
                        // _controller.endPage(value);
                        _controller.startPage(value);
                        start.text = value.toString();
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يجب إدخال رقم الصفحة';
                      }
                      final number = int.tryParse(value);
                      if (number == null) {
                        return 'يجب إدخال رقم صحيح';
                      }
                      if (number < 1 || number > 604) {
                        return 'يجب أن يكون بين 1 و 604';
                      }
                      if (_controller.endPage.value < number) {
                        return 'يجب أن يكون ≤ ${_controller.endPage.value}';
                      }
                      return null;
                    },
                    // maxValue: _controller.endPage.value,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _buildPageInputField(
                    label: 'إلى',
                    con: end,
                    onChanged: (value) {
                      if (value != null) {
                        // _controller.startPage(value);
                        _controller.endPage(value);
                        end.text = value.toString();
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يجب إدخال رقم الصفحة';
                      }
                      final number = int.tryParse(value);
                      if (number == null) {
                        return 'يجب إدخال رقم صحيح';
                      }
                      if (number < 1 || number > 604) {
                        return 'يجب أن يكون بين 1 و 604';
                      }
                      if (_controller.startPage.value > number) {
                        return 'يجب أن يكون أقل ${_controller.startPage.value}';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageInputField({
    required String label,
    required Function(int?) onChanged,
    required TextEditingController con,
    required String? Function(String?)? validator,
    int minValue = 1,
    int maxValue = 604,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontFamily: 'Tajawal')),
        SizedBox(height: 5),
        TextFormField(
          controller: con,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            suffixText: 'صفحة',
          ),
          onChanged: (text) {
            if (text.isEmpty) {
              onChanged(null);
              return;
            }
            final number = int.tryParse(text);
            if (number != null) {
              if (number >= minValue && number <= maxValue) {
                onChanged(number);
              }
            }
          },
          validator: validator,
        ),
      ],
    );
  }
}
