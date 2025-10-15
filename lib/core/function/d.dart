import 'package:quran/quran.dart' as quran;

String calculateMemorizationAmountText({
  required int forSurah,
  required int forAyah,
  required int toSurah,
  required int toAyah,
}) {
  // معرفة إذا كان التسميع من الأعلى للأسفل أم العكس
  bool isReverse =
      (forSurah > toSurah) || (forSurah == toSurah && forAyah > toAyah);

  // تحديد البداية والنهاية حسب الترتيب القرآني
  int startSurah = isReverse ? toSurah : forSurah;
  int startAyah = isReverse ? toAyah : forAyah;
  int endSurah = isReverse ? forSurah : toSurah;
  int endAyah = isReverse ? forAyah : toAyah;

  int startPage = quran.getPageNumber(startSurah, startAyah);
  int endPage = quran.getPageNumber(endSurah, endAyah);

  // دالة داخلية لحساب عدد الآيات في صفحة معينة
  int calculateAyatCountInPage(int page) {
    var pageData = quran.getPageData(page);
    int ayatCountInPage = 0;
    for (var surahData in pageData) {
      int start = surahData["start"];
      int end = surahData["end"];
      ayatCountInPage += (end - start + 1);
    }
    return ayatCountInPage;
  }

  // دالة داخلية لحساب مقدار التسميع بالصفحات
  double calculateMemorizedPages(int startPage, int endPage) {
    double memorizedAmount = 0.0;
    for (int page = startPage; page <= endPage; page++) {
      var pageData = quran.getPageData(page);
      if (pageData.isNotEmpty) {
        int ayatCountInPage = calculateAyatCountInPage(page);

        if (page == startPage || page == endPage) {
          int startAyah = (page == startPage)
              ? (isReverse ? toAyah : forAyah)
              : pageData.first["start"];

          int endAyah = (page == endPage)
              ? (isReverse ? forAyah : toAyah)
              : pageData.last["end"];

          int memorizedAyatCount = (endAyah - startAyah + 1);
          double fraction = memorizedAyatCount / ayatCountInPage;
          memorizedAmount += fraction;
        } else {
          memorizedAmount += 1.0;
        }
      }
    }
    return memorizedAmount;
  }

  // تقريب إلى أقرب ربع وجه وتحويله إلى نص
  String getMemorizationText(double memorizedPages) {
    double roundedMemorizedPages = (memorizedPages * 4).round() / 4;

    if (roundedMemorizedPages >= 1.0) {
      int fullPages = roundedMemorizedPages.floor();
      double fraction = roundedMemorizedPages - fullPages;

      String fractionText = "";
      if (fraction >= 0.75) {
        fractionText = " وثلاثة أرباع";
      } else if (fraction >= 0.5) {
        fractionText = " ونصف";
      } else if (fraction >= 0.25) {
        fractionText = " وربع";
      }

      if (fullPages == 1) {
        return "وجه كامل$fractionText";
      } else {
        return "$fullPages أوجه$fractionText";
      }
    } else if (roundedMemorizedPages >= 0.75) {
      return "ثلاثة أرباع وجه";
    } else if (roundedMemorizedPages >= 0.5) {
      return "نصف وجه";
    } else if (roundedMemorizedPages >= 0.25) {
      return "ربع وجه";
    } else {
      return "أقل من ربع وجه";
    }
  }

  // حساب النتيجة النهائية
  double memorizedPages = calculateMemorizedPages(startPage, endPage);
  return getMemorizationText(memorizedPages);
}
