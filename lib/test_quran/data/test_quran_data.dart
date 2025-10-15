import 'dart:math';
import 'package:quran/quran.dart' as quran;
import 'test_quran_model.dart';

class QuranRepository {
  final Random _random = Random();
  final Set<String> _usedAyahs = {};
  int _bufferDistance = 3; // المسافة الدنيا بين الآيات المختارة

  Future<QuranAyah> getRandomAyahFromSurah(int surahNumber) async {
    final ayahCount = quran.getVerseCount(surahNumber);
    final List<int> availableAyahs = [];

    // تجميع الآيات المتاحة التي تفي بالشروط
    for (int ayah = 1; ayah <= ayahCount; ayah++) {
      final ayahKey = '$surahNumber:$ayah';

      if (!_usedAyahs.contains(ayahKey) &&
          _isAyahFarEnough(surahNumber, ayah)) {
        availableAyahs.add(ayah);
      }
    }

    // إذا لم توجد آيات متاحة، نعيد تعيين القائمة أو نخفف الشروط
    if (availableAyahs.isEmpty) {
      return _handleNoAvailableAyahs(surahNumber);
    }

    final selectedAyah = availableAyahs[_random.nextInt(availableAyahs.length)];
    _markAyahAsUsed(surahNumber, selectedAyah);

    return _buildAyahObject(surahNumber, selectedAyah);
  }

  Future<QuranAyah> getRandomAyahFromPages(int startPage, int endPage) async {
    final List<QuranAyah> availableAyahs = [];

    for (int surahNumber = 1; surahNumber <= 114; surahNumber++) {
      final ayahCount = quran.getVerseCount(surahNumber);

      for (int ayahNumber = 1; ayahNumber <= ayahCount; ayahNumber++) {
        final page = quran.getPageNumber(surahNumber, ayahNumber);
        final ayahKey = '$surahNumber:$ayahNumber';

        if (page >= startPage &&
            page <= endPage &&
            !_usedAyahs.contains(ayahKey) &&
            _isAyahFarEnough(surahNumber, ayahNumber, page)) {
          availableAyahs.add(_buildAyahObject(surahNumber, ayahNumber));
        }
      }
    }

    if (availableAyahs.isEmpty) {
      return _handleNoAvailableAyahsInPages(startPage, endPage);
    }

    final selectedAyah = availableAyahs[_random.nextInt(availableAyahs.length)];
    _markAyahAsUsed(selectedAyah.surahNumber, selectedAyah.ayahNumber);

    return selectedAyah;
  }

  // === الدوال المساعدة ===

  bool _isAyahFarEnough(int surahNumber, int ayahNumber, [int? page]) {
    for (String usedKey in _usedAyahs) {
      final parts = usedKey.split(':');
      final usedSurah = int.parse(parts[0]);
      final usedAyah = int.parse(parts[1]);

      // التحقق من التباعد في نفس السورة
      if (surahNumber == usedSurah &&
          (ayahNumber - usedAyah).abs() < _bufferDistance) {
        return false;
      }

      // التحقق من التباعد في الصفحات (إذا كانت متاحة)
      if (page != null) {
        final usedPage = quran.getPageNumber(usedSurah, usedAyah);
        if ((page - usedPage).abs() < _bufferDistance) {
          return false;
        }
      }
    }
    return true;
  }

  QuranAyah _buildAyahObject(int surahNumber, int ayahNumber) {
    return QuranAyah(
      surahNumber: surahNumber,
      surahName: quran.getSurahNameArabic(surahNumber),
      ayahNumber: ayahNumber,
      ayahText: quran.getVerse(surahNumber, ayahNumber, verseEndSymbol: false),
      pageNumber: quran.getPageNumber(surahNumber, ayahNumber),
    );
  }

  void _markAyahAsUsed(int surahNumber, int ayahNumber) {
    _usedAyahs.add('$surahNumber:$ayahNumber');

    // نحد من حجم القائمة للحفاظ على الأداء
    if (_usedAyahs.length > 50) {
      _usedAyahs.remove(_usedAyahs.first);
    }
  }

  Future<QuranAyah> _handleNoAvailableAyahs(int surahNumber) async {
    // إما نعيد تعيين القائمة أو نخفف شروط التباعد
    if (_bufferDistance > 0) {
      _bufferDistance--;
      return getRandomAyahFromSurah(surahNumber);
    } else {
      _usedAyahs.clear();
      _bufferDistance = 3;
      return getRandomAyahFromSurah(surahNumber);
    }
  }

  Future<QuranAyah> _handleNoAvailableAyahsInPages(
      int startPage, int endPage) async {
    if (_bufferDistance > 0) {
      _bufferDistance--;
      return getRandomAyahFromPages(startPage, endPage);
    } else {
      _usedAyahs.clear();
      _bufferDistance = 3;
      return getRandomAyahFromPages(startPage, endPage);
    }
  }

  void resetUsedAyahs() {
    _usedAyahs.clear();
    _bufferDistance = 3;
  }

  void updateMemorizationStatus(QuranAyah ayah, bool isMemorized) {
    // هنا يمكنك حفظ حالة الحفظ في قاعدة البيانات
  }
}
