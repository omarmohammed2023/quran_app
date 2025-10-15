import 'dart:math';

import 'package:get/get.dart';
import '../data/test_quran_data.dart';
import '../data/test_quran_model.dart';
import 'package:quran/quran.dart' as quran;

class QuranTestController extends GetxController {
  final QuranRepository _quranRepo = QuranRepository();
  var fontSize = 24.0.obs;
  var totalQuestions = 10.obs;
  var answeredQuestions = 0.obs;
  var correctAnswers = 0.obs;
  var wrongAnswers = 0.obs;
  var memorizedAyahs = <QuranAyah>[].obs;
  var weakAyahs = <QuranAyah>[].obs;
  var testAyahs = <QuranAyah>[].obs;

  double initialFontSize = 20.0;

  void saveInitialFontSize() {
    initialFontSize = fontSize.value;
  }

  void updateFontSizeByScale(double scale) {
    double newSize = initialFontSize * scale;
    fontSize.value = newSize.clamp(14.0, 40.0);
  }

  // أضف هذه الدوال
  void increaseFontSize() {
    if (fontSize.value < 32) fontSize(fontSize.value + 2);
  }

  void decreaseFontSize() {
    if (fontSize.value > 16) fontSize(fontSize.value - 2);
  }

  // حالة الآية الحالية
  var currentAyah = QuranAyah(
          surahNumber: 0,
          surahName: '',
          ayahNumber: 0,
          ayahText: '',
          pageNumber: 0)
      .obs;

  // تاريخ الاختبار
  var testHistory = <QuranAyah>[].obs;

  // النتائج
  var score = 0.obs;
  var totalAyahs = 0.obs;
  var currentIndex = 0.obs;

  // إعدادات الاختبار
  var testType = TestType.surah.obs;
  var selectedSurah = 1.obs;
  var startPage = 1.obs;
  var endPage = 1.obs;

  // حالة الاختبار
  var isAnswerCorrect = false.obs;
  var showResult = false.obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    startNewTest();
  }

  Future<void> previousAyah() async {
    try {
      // احفظ الآية الحالية في التاريخ
      testHistory.add(currentAyah.value);

      // احصل على الآية التالية في السورة
      final nextAyahNum = currentAyah.value.ayahNumber - 1;
      final surahNum = currentAyah.value.surahNumber;

      if (nextAyahNum <= quran.getVerseCount(surahNum)) {
        final ayah = QuranAyah(
          surahNumber: surahNum,
          surahName: quran.getSurahNameArabic(surahNum),
          ayahNumber: nextAyahNum,
          ayahText:
              quran.getVerse(surahNum, nextAyahNum, verseEndSymbol: false),
          pageNumber: quran.getPageNumber(surahNum, nextAyahNum),
        );
        currentAyah(ayah);
      } else {
        Get.snackbar('تنبيه', 'هذه آخر آية في السورة');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء جلب الآية التالية');
    }
  }

  Future<void> nextAyah() async {
    try {
      // احفظ الآية الحالية في التاريخ
      testHistory.add(currentAyah.value);

      // احصل على الآية التالية في السورة
      final nextAyahNum = currentAyah.value.ayahNumber + 1;
      final surahNum = currentAyah.value.surahNumber;

      if (nextAyahNum <= quran.getVerseCount(surahNum)) {
        final ayah = QuranAyah(
          surahNumber: surahNum,
          surahName: quran.getSurahNameArabic(surahNum),
          ayahNumber: nextAyahNum,
          ayahText:
              quran.getVerse(surahNum, nextAyahNum, verseEndSymbol: false),
          pageNumber: quran.getPageNumber(surahNum, nextAyahNum),
        );
        currentAyah(ayah);
      } else {
        Get.snackbar('تنبيه', 'هذه آخر آية في السورة');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء جلب الآية التالية');
    }
  }

  Future<void> getNewRandomAyah() async {
    const maxAttempts = 20;
    int attempts = 0;

    QuranAyah? newAyah;

    do {
      QuranAyah candidate;
      if (testType.value == TestType.surah) {
        candidate =
            await _quranRepo.getRandomAyahFromSurah(selectedSurah.value);
      } else {
        candidate = await _quranRepo.getRandomAyahFromPages(
            startPage.value, endPage.value);
      }

      bool isDuplicate = testHistory.any((ayah) =>
          ayah.surahNumber == candidate.surahNumber &&
          ayah.ayahNumber == candidate.ayahNumber);

      bool isTooClose = testHistory.any((ayah) =>
          ayah.surahNumber == candidate.surahNumber &&
          (ayah.ayahNumber - candidate.ayahNumber).abs() <= 2);

      if (!isDuplicate && !isTooClose) {
        newAyah = candidate;
        break;
      }

      attempts++;
    } while (attempts < maxAttempts);

    // إذا فشل في العثور على آية بعيدة وغير مكررة، نقبل آخر محاولة
    newAyah ??= await _quranRepo.getRandomAyahFromSurah(selectedSurah.value);
    currentAyah(newAyah);
    currentIndex(currentIndex.value + 1);
    totalAyahs(totalAyahs.value + 1);
  }

  void retestWrongAnswers() {
    if (weakAyahs.isEmpty) {
      Get.snackbar('تنبيه', 'لا توجد آيات خاطئة لإعادة الاختبار عليها');
      return;
    }

    // حفظ الآيات الخاطئة الحالية
    final wrongAyahs = List<QuranAyah>.from(weakAyahs);

    // إعادة تعيين الاختبار
    resetTestForRetest();

    // تعيين الآيات الخاطئة كأسئلة جديدة
    testAyahs.assignAll(wrongAyahs);
    currentIndex.value = 0;
    currentAyah.value = testAyahs.first;
    showResult.value = false;
    isLoading.value = false;

    Get.snackbar('تم', 'تم تحضير اختبار للآيات الخاطئة فقط');
  }

  void resetTestForRetest() {
    showResult(false);
    correctAnswers(0);
    wrongAnswers(0);
    score(0);
    currentIndex(0);
    testHistory.clear();
    // لا نمسح weakAyahs هنا لأننا نريد الاحتفاظ بها للاختبار
    memorizedAyahs.clear();
  }

  Future<void> startNewTest() async {
    try {
      isLoading(true);
      errorMessage('');
      showResult(false);
      score(0);
      currentIndex(0);
      testHistory.clear();

      if (testType.value == TestType.surah) {
        await _getRandomAyahFromSurah(selectedSurah.value);
      } else {
        await _getRandomAyahFromPages(startPage.value, endPage.value);
      }
      totalAyahs(1); // سيتم تحديثه عند إضافة آيات جديدة
    } catch (e) {
      errorMessage('حدث خطأ أثناء تحميل الآيات: ${e.toString()}');
    } finally {
      isLoading(false);
    }
  }

  Future<void> _getRandomAyahFromSurah(int surahNumber) async {
    final ayah = await _quranRepo.getRandomAyahFromSurah(surahNumber);
    currentAyah(ayah);
  }

  Future<void> _getRandomAyahFromPages(int start, int end) async {
    final ayah = await _quranRepo.getRandomAyahFromPages(start, end);
    currentAyah(ayah);
  }

  void markAnswer(bool isCorrect) {
    if (isCorrect) {
      correctAnswers.value++;
      score.value++;
      weakAyahs.removeWhere((ayah) =>
          ayah.surahNumber == currentAyah.value.surahNumber &&
          ayah.ayahNumber == currentAyah.value.ayahNumber);
    } else {
      wrongAnswers.value++;
      if (!weakAyahs.any((ayah) =>
          ayah.surahNumber == currentAyah.value.surahNumber &&
          ayah.ayahNumber == currentAyah.value.ayahNumber)) {
        weakAyahs.add(currentAyah.value);
      }
    }
    totalQuestions.value = correctAnswers.value + wrongAnswers.value;
  }

  void endTest() {
    showResult(true);
  }

  void resetTest() {
    showResult(false);
    correctAnswers(0);
    wrongAnswers(0);
    score(0);
    currentIndex(0);
    testHistory.clear();
    memorizedAyahs.clear();
    weakAyahs.clear();
    startNewTest();
  }
}

enum TestType { surah, page }
