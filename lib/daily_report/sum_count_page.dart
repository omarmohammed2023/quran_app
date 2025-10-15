import 'package:quran/quran.dart' as quran;

class QuranPageCalculator {
  // 📄 الحصول على أول صفحة في السورة بدقة
  static int getStartPageOfSurah(int surah) {
    if (surah < 1 || surah > 114) return 1;
    return quran.getPageNumber(surah, 1);
  }

  // 📄 الحصول على آخر صفحة في السورة بدقة
  static int getEndPageOfSurah(int surah) {
    if (surah < 1 || surah > 114) return 604;
    int lastAyah = quran.getVerseCount(surah);
    return quran.getPageNumber(surah, lastAyah);
  }

  // 🔁 حساب الصفحات للاتجاه العكسي (من الأعلى إلى الأسفل) - الإصدار المصحح
  static double calculateTotalPagesReverse({
    required int fromSurah,
    required int fromAyah,
    required int toSurah,
    required int toAyah,
  }) {
    // التحقق من صحة المدخلات
    if (fromSurah < toSurah || (fromSurah == toSurah && fromAyah < toAyah)) {
      return calculateTotalPagesForward(
        fromSurah: fromSurah,
        fromAyah: fromAyah,
        toSurah: toSurah,
        toAyah: toAyah,
      );
    }

    double totalPages = 0;
    if (toAyah == 1) {
      toSurah++;
      toAyah = quran.getVerseCount(toSurah);
    }

    // 1. من الآية الحالية إلى نهاية السورة الحالية
    int startPageCurrent = quran.getPageNumber(fromSurah, fromAyah);
    int endPageCurrent = getEndPageOfSurah(fromSurah);
    totalPages += (endPageCurrent - startPageCurrent) + 1;

    // طرح جزء الصفحة الأول غير المستخدم
    totalPages -= calculatePageFraction(fromSurah, fromAyah);
    // اذا كانت السور متتاليه
    if (toSurah + 1 != fromSurah) {
      int startPage = quran.getPageNumber(fromSurah, fromAyah);
      int endPage = quran.getPageNumber(toSurah, toAyah);

      // حساب عدد الصفحات الكاملة
      int fullPages = (startPage - endPage);
      totalPages += fullPages - 1;
    }

    // 3. من بداية السورة الهدف إلى الآية الهدف
    int startPageTarget = getStartPageOfSurah(toSurah);
    int endPageTarget = quran.getPageNumber(toSurah, toAyah);
    totalPages += (endPageTarget - startPageTarget) + 1;
    /////// خصم بقيه السورة من السورة الهدف
    int endPageInSurah = quran.getPageNumber(toSurah, quran.getVerseCount(toSurah));
    int currentAyaInSurah = quran.getPageNumber(toSurah, toAyah);
    totalPages -= (endPageInSurah - currentAyaInSurah) + 1;
    ////////

    totalPages -= (1.0 - calculatePageFraction(toSurah, toAyah));

    return totalPages;
  }

  // 🔁 حساب الصفحات للاتجاه الطبيعي (من الأسفل إلى الأعلى)
  static double calculateTotalPagesForward({
    required int fromSurah,
    required int fromAyah,
    required int toSurah,
    required int toAyah,
  }) {
    // التحقق من صحة المدخلات
    if (fromSurah > toSurah || (fromSurah == toSurah && fromAyah > toAyah)) {
      return calculateTotalPagesReverse(
        fromSurah: fromSurah,
        fromAyah: fromAyah,
        toSurah: toSurah,
        toAyah: toAyah,
      );
    }

    // الحصول على رقم الصفحة للبداية والنهاية
    int startPage = quran.getPageNumber(fromSurah, fromAyah);
    int endPage = quran.getPageNumber(toSurah, toAyah);

    // حساب عدد الصفحات الكاملة
    int fullPages = (endPage - startPage);

    // حساب الجزء من الصفحة الأولى
    double startPageFraction = calculatePageFraction(fromSurah, fromAyah);

    // حساب الجزء من الصفحة الأخيرة
    double endPageFraction = calculatePageFraction(toSurah, toAyah);

    // إذا كانت البداية والنهاية في نفس الصفحة
    if (startPage == endPage) {
      return endPageFraction - startPageFraction;
    }

    // حساب إجمالي الصفحات مع الأجزاء
    return (1.0 - startPageFraction) + fullPages - 1 + endPageFraction;
  }

  // دالة مساعدة لحساب جزء الصفحة الذي تشغله الآية (محسنة)
  static double calculatePageFraction(int surah, int ayah) {
    int page = quran.getPageNumber(surah, ayah);

    // الحصول على جميع الآيات في هذه الصفحة
    List<int> ayahsInPage = [];
    for (int s = 1; s <= 114; s++) {
      for (int a = 1; a <= quran.getVerseCount(s); a++) {
        if (quran.getPageNumber(s, a) == page) {
          ayahsInPage.add(a);
        } else if (quran.getPageNumber(s, a) > page) {
          break;
        }
      }
    }

    if (ayahsInPage.isEmpty) return 0.0;

    // ترتيب الآيات
    ayahsInPage.sort();

    // العثور على موضع الآية في الصفحة
    int position = ayahsInPage.indexOf(ayah);
    if (position == -1) return 0.0;

    // حساب الكسر (افتراض توزيع متساوي)
    return position / (ayahsInPage.length - 1);
  }

  // 📝 تحويل عدد الأوجه إلى وصف نصي مفهوم بدقة عالية
  static String getMemorizationAmount(double memorizedPages) {
    if (memorizedPages <= 0) return "لم يتم التسميع بعد";

    // تقريب إلى أقرب ربع
    double rounded = (memorizedPages * 4).round() / 4;

    // التعامل مع الأوجه الكاملة والأجزاء
    if (rounded >= 1.0) {
      int full = rounded.floor();
      double fraction = rounded - full;

      String fractionText = "";
      if (fraction >= 0.75) {
        fractionText = " وثلاثة أرباع";
      } else if (fraction >= 0.5) {
        fractionText = " ونصف";
      } else if (fraction >= 0.25) {
        fractionText = " وربع";
      }

      if (full == 1) {
        return "وجه كامل$fractionText";
      } else if (full == 2) {
        return "وجهان$fractionText";
      } else if (full >= 3 && full <= 10) {
        return "$full أوجه$fractionText";
      } else {
        return "$full وجه$fractionText";
      }
    } else if (rounded >= 0.75) {
      return "ثلاثة أرباع وجه";
    } else if (rounded >= 0.5) {
      return "نصف وجه";
    } else if (rounded >= 0.25) {
      return "ربع وجه";
    } else {
      return "أقل من ربع وجه";
    }
  }

  // 🧮 الدالة الرئيسية لحساب مقدار التسميع
  static String calculateMemorization({
    required String fromSurah,
    required String fromAyah,
    required String toSurah,
    required String toAyah,
  }) {
    try {
      // تحويل القيم النصية إلى أرقام
      int forSurah = int.parse(fromSurah);
      int forAyah = int.parse(fromAyah);
      int toSurahNum = int.parse(toSurah);
      int toAyahNum = int.parse(toAyah);

      // التحقق من صحة المدخلات
      if (forSurah < 1 || forSurah > 114 || toSurahNum < 1 || toSurahNum > 114) {
        return "رقم السورة غير صحيح (يجب بين 1 و 114)";
      }

      if (forAyah < 1 ||
          forAyah > quran.getVerseCount(forSurah) ||
          toAyahNum < 1 ||
          toAyahNum > quran.getVerseCount(toSurahNum)) {
        return "رقم الآية غير صحيح";
      }

      // معرفة إذا كان التسميع من الأعلى للأسفل أم العكس
      bool isReverse = (forSurah > toSurahNum) || (forSurah == toSurahNum && forAyah > toAyahNum);

      // حساب عدد الصفحات
      double memorizedPages = isReverse
          ? calculateTotalPagesReverse(
              fromSurah: forSurah,
              fromAyah: forAyah,
              toSurah: toSurahNum,
              toAyah: toAyahNum,
            )
          : calculateTotalPagesForward(
              fromSurah: forSurah,
              fromAyah: forAyah,
              toSurah: toSurahNum,
              toAyah: toAyahNum,
            );

      // إخراج المقدار النصي
      return getMemorizationAmount(memorizedPages);
    } catch (e) {
      return "حدث خطأ في الحساب: ${e.toString()}";
    }
  }
}
