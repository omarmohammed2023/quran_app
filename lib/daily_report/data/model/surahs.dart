class DataQuran {
  static String getSurahName(int id) {
    try {
      return surahs.firstWhere((surah) => surah['id'] == id)['name'] ??
          'غير معروفة';
    } catch (e) {
      return 'غير معروفة';
    }
  }

  static final List<Map<String, dynamic>> surahs = [
    {"id": 1, "name": "الفاتحة", "total_ayat": 7},
    {"id": 2, "name": "البقرة", "total_ayat": 286},
    {"id": 3, "name": "آل عمران", "total_ayat": 200},
    {"id": 4, "name": "النساء", "total_ayat": 176},
    {"id": 5, "name": "المائدة", "total_ayat": 120},
    {"id": 6, "name": "الأنعام", "total_ayat": 165},
    {"id": 7, "name": "الأعراف", "total_ayat": 206},
    {"id": 8, "name": "الأنفال", "total_ayat": 75},
    {"id": 9, "name": "التوبة", "total_ayat": 129},
    {"id": 10, "name": "يونس", "total_ayat": 109},
    {"id": 11, "name": "هود", "total_ayat": 123},
    {"id": 12, "name": "يوسف", "total_ayat": 111},
    {"id": 13, "name": "الرعد", "total_ayat": 43},
    {"id": 14, "name": "إبراهيم", "total_ayat": 52},
    {"id": 15, "name": "الحجر", "total_ayat": 99},
    {"id": 16, "name": "النحل", "total_ayat": 128},
    {"id": 17, "name": "الإسراء", "total_ayat": 111},
    {"id": 18, "name": "الكهف", "total_ayat": 110},
    {"id": 19, "name": "مريم", "total_ayat": 98},
    {"id": 20, "name": "طه", "total_ayat": 135},
    {"id": 21, "name": "الأنبياء", "total_ayat": 112},
    {"id": 22, "name": "الحج", "total_ayat": 78},
    {"id": 23, "name": "المؤمنون", "total_ayat": 118},
    {"id": 24, "name": "النور", "total_ayat": 64},
    {"id": 25, "name": "الفرقان", "total_ayat": 77},
    {"id": 26, "name": "الشعراء", "total_ayat": 227},
    {"id": 27, "name": "النمل", "total_ayat": 93},
    {"id": 28, "name": "القصص", "total_ayat": 88},
    {"id": 29, "name": "العنكبوت", "total_ayat": 69},
    {"id": 30, "name": "الروم", "total_ayat": 60},
    {"id": 31, "name": "لقمان", "total_ayat": 34},
    {"id": 32, "name": "السجدة", "total_ayat": 30},
    {"id": 33, "name": "الأحزاب", "total_ayat": 73},
    {"id": 34, "name": "سبأ", "total_ayat": 54},
    {"id": 35, "name": "فاطر", "total_ayat": 45},
    {"id": 36, "name": "يس", "total_ayat": 83},
    {"id": 37, "name": "الصافات", "total_ayat": 182},
    {"id": 38, "name": "ص", "total_ayat": 88},
    {"id": 39, "name": "الزمر", "total_ayat": 75},
    {"id": 40, "name": "غافر", "total_ayat": 85},
    {"id": 41, "name": "فصلت", "total_ayat": 54},
    {"id": 42, "name": "الشورى", "total_ayat": 53},
    {"id": 43, "name": "الزخرف", "total_ayat": 89},
    {"id": 44, "name": "الدخان", "total_ayat": 59},
    {"id": 45, "name": "الجاثية", "total_ayat": 37},
    {"id": 46, "name": "الأحقاف", "total_ayat": 35},
    {"id": 47, "name": "محمد", "total_ayat": 38},
    {"id": 48, "name": "الفتح", "total_ayat": 29},
    {"id": 49, "name": "الحجرات", "total_ayat": 18},
    {"id": 50, "name": "ق", "total_ayat": 45},
    {"id": 51, "name": "الذاريات", "total_ayat": 60},
    {"id": 52, "name": "الطور", "total_ayat": 49},
    {"id": 53, "name": "النجم", "total_ayat": 62},
    {"id": 54, "name": "القمر", "total_ayat": 55},
    {"id": 55, "name": "الرحمن", "total_ayat": 78},
    {"id": 56, "name": "الواقعة", "total_ayat": 96},
    {"id": 57, "name": "الحديد", "total_ayat": 29},
    {"id": 58, "name": "المجادلة", "total_ayat": 22},
    {"id": 59, "name": "الحشر", "total_ayat": 24},
    {"id": 60, "name": "الممتحنة", "total_ayat": 13},
    {"id": 61, "name": "الصف", "total_ayat": 14},
    {"id": 62, "name": "الجمعة", "total_ayat": 11},
    {"id": 63, "name": "المنافقون", "total_ayat": 11},
    {"id": 64, "name": "التغابن", "total_ayat": 18},
    {"id": 65, "name": "الطلاق", "total_ayat": 12},
    {"id": 66, "name": "التحريم", "total_ayat": 12},
    {"id": 67, "name": "الملك", "total_ayat": 30},
    {"id": 68, "name": "القلم", "total_ayat": 52},
    {"id": 69, "name": "الحاقة", "total_ayat": 52},
    {"id": 70, "name": "المعارج", "total_ayat": 44},
    {"id": 71, "name": "نوح", "total_ayat": 28},
    {"id": 72, "name": "الجن", "total_ayat": 28},
    {"id": 73, "name": "المزمل", "total_ayat": 20},
    {"id": 74, "name": "المدثر", "total_ayat": 56},
    {"id": 75, "name": "القيامة", "total_ayat": 40},
    {"id": 76, "name": "الإنسان", "total_ayat": 31},
    {"id": 77, "name": "المرسلات", "total_ayat": 50},
    {"id": 78, "name": "النبأ", "total_ayat": 40},
    {"id": 79, "name": "النازعات", "total_ayat": 46},
    {"id": 80, "name": "عبس", "total_ayat": 42},
    {"id": 81, "name": "التكوير", "total_ayat": 29},
    {"id": 82, "name": "الإنفطار", "total_ayat": 19},
    {"id": 83, "name": "المطففين", "total_ayat": 36},
    {"id": 84, "name": "الإنشقاق", "total_ayat": 25},
    {"id": 85, "name": "البروج", "total_ayat": 22},
    {"id": 86, "name": "الطارق", "total_ayat": 17},
    {"id": 87, "name": "الأعلى", "total_ayat": 19},
    {"id": 88, "name": "الغاشية", "total_ayat": 26},
    {"id": 89, "name": "الفجر", "total_ayat": 30},
    {"id": 90, "name": "البلد", "total_ayat": 20},
    {"id": 91, "name": "الشمس", "total_ayat": 15},
    {"id": 92, "name": "الليل", "total_ayat": 21},
    {"id": 93, "name": "الضحى", "total_ayat": 11},
    {"id": 94, "name": "الشرح", "total_ayat": 8},
    {"id": 95, "name": "التين", "total_ayat": 8},
    {"id": 96, "name": "العلق", "total_ayat": 19},
    {"id": 97, "name": "القدر", "total_ayat": 5},
    {"id": 98, "name": "البينة", "total_ayat": 8},
    {"id": 99, "name": "الزلزلة", "total_ayat": 8},
    {"id": 100, "name": "العاديات", "total_ayat": 11},
    {"id": 101, "name": "القارعة", "total_ayat": 11},
    {"id": 102, "name": "التكاثر", "total_ayat": 8},
    {"id": 103, "name": "العصر", "total_ayat": 3},
    {"id": 104, "name": "الهمزة", "total_ayat": 9},
    {"id": 105, "name": "الفيل", "total_ayat": 5},
    {"id": 106, "name": "قريش", "total_ayat": 4},
    {"id": 107, "name": "الماعون", "total_ayat": 7},
    {"id": 108, "name": "الكوثر", "total_ayat": 3},
    {"id": 109, "name": "الكافرون", "total_ayat": 6},
    {"id": 110, "name": "النصر", "total_ayat": 3},
    {"id": 111, "name": "المسد", "total_ayat": 5},
    {"id": 112, "name": "الإخلاص", "total_ayat": 4},
    {"id": 113, "name": "الفلق", "total_ayat": 5},
    {"id": 114, "name": "الناس", "total_ayat": 6}
  ];
  static final List<Map<String, dynamic>> parts = [
    {
      "id": 1,
      "start_surah": "الفاتحة",
      "start_ayah": 1,
      "end_surah": "البقرة",
      "end_ayah": 141,
      "written": "الأول"
    },
    {
      "id": 2,
      "start_surah": "البقرة",
      "start_ayah": 142,
      "end_surah": "البقرة",
      "end_ayah": 252,
      "written": "الثاني"
    },
    {
      "id": 3,
      "start_surah": "البقرة",
      "start_ayah": 253,
      "end_surah": "آل عمران",
      "end_ayah": 92,
      "written": "الثالث"
    },
    {
      "id": 4,
      "start_surah": "آل عمران",
      "start_ayah": 93,
      "end_surah": "النساء",
      "end_ayah": 23,
      "written": "الرابع"
    },
    {
      "id": 5,
      "start_surah": "النساء",
      "start_ayah": 24,
      "end_surah": "النساء",
      "end_ayah": 147,
      "written": "الخامس"
    },
    {
      "id": 6,
      "start_surah": "النساء",
      "start_ayah": 148,
      "end_surah": "المائدة",
      "end_ayah": 81,
      "written": "السادس"
    },
    {
      "id": 7,
      "start_surah": "المائدة",
      "start_ayah": 82,
      "end_surah": "الأنعام",
      "end_ayah": 110,
      "written": "السابع"
    },
    {
      "id": 8,
      "start_surah": "الأنعام",
      "start_ayah": 111,
      "end_surah": "الأعراف",
      "end_ayah": 87,
      "written": "الثامن"
    },
    {
      "id": 9,
      "start_surah": "الأعراف",
      "start_ayah": 88,
      "end_surah": "التوبة",
      "end_ayah": 40,
      "written": "التاسع"
    },
    {
      "id": 10,
      "start_surah": "التوبة",
      "start_ayah": 41,
      "end_surah": "هود",
      "end_ayah": 5,
      "written": "العاشر"
    },
    {
      "id": 11,
      "start_surah": "هود",
      "start_ayah": 6,
      "end_surah": "يوسف",
      "end_ayah": 52,
      "written": "الحادي عشر"
    },
    {
      "id": 12,
      "start_surah": "يوسف",
      "start_ayah": 53,
      "end_surah": "إبراهيم",
      "end_ayah": 52,
      "written": "الثاني عشر"
    },
    {
      "id": 13,
      "start_surah": "الحجر",
      "start_ayah": 1,
      "end_surah": "النحل",
      "end_ayah": 76,
      "written": "الثالث عشر"
    },
    {
      "id": 14,
      "start_surah": "النحل",
      "start_ayah": 77,
      "end_surah": "الإسراء",
      "end_ayah": 99,
      "written": "الرابع عشر"
    },
    {
      "id": 15,
      "start_surah": "الإسراء",
      "start_ayah": 100,
      "end_surah": "الكهف",
      "end_ayah": 74,
      "written": "الخامس عشر"
    },
    {
      "id": 16,
      "start_surah": "الكهف",
      "start_ayah": 75,
      "end_surah": "طه",
      "end_ayah": 135,
      "written": "السادس عشر"
    },
    {
      "id": 17,
      "start_surah": "الأنبياء",
      "start_ayah": 1,
      "end_surah": "الحج",
      "end_ayah": 78,
      "written": "السابع عشر"
    },
    {
      "id": 18,
      "start_surah": "المؤمنون",
      "start_ayah": 1,
      "end_surah": "الفرقان",
      "end_ayah": 20,
      "written": "الثامن عشر"
    },
    {
      "id": 19,
      "start_surah": "الفرقان",
      "start_ayah": 21,
      "end_surah": "النمل",
      "end_ayah": 55,
      "written": "التاسع عشر"
    },
    {
      "id": 20,
      "start_surah": "النمل",
      "start_ayah": 56,
      "end_surah": "العنكبوت",
      "end_ayah": 45,
      "written": "العشرون"
    },
    {
      "id": 21,
      "start_surah": "العنكبوت",
      "start_ayah": 46,
      "end_surah": "الأحزاب",
      "end_ayah": 30,
      "written": "الحادي والعشرون"
    },
    {
      "id": 22,
      "start_surah": "الأحزاب",
      "start_ayah": 31,
      "end_surah": "يس",
      "end_ayah": 27,
      "written": "الثاني والعشرون"
    },
    {
      "id": 23,
      "start_surah": "الصافات",
      "start_ayah": 1,
      "end_surah": "الزمر",
      "end_ayah": 31,
      "written": "الثالث والعشرون"
    },
    {
      "id": 24,
      "start_surah": "الزمر",
      "start_ayah": 32,
      "end_surah": "غافر",
      "end_ayah": 85,
      "written": "الرابع والعشرون"
    },
    {
      "id": 25,
      "start_surah": "فصلت",
      "start_ayah": 1,
      "end_surah": "الجاثية",
      "end_ayah": 37,
      "written": "الخامس والعشرون"
    },
    {
      "id": 26,
      "start_surah": "الأحقاف",
      "start_ayah": 1,
      "end_surah": "الذاريات",
      "end_ayah": 30,
      "written": "السادس والعشرون"
    },
    {
      "id": 27,
      "start_surah": "الذاريات",
      "start_ayah": 31,
      "end_surah": "الحديد",
      "end_ayah": 29,
      "written": "السابع والعشرون"
    },
    {
      "id": 28,
      "start_surah": "المجادلة",
      "start_ayah": 1,
      "end_surah": "التحريم",
      "end_ayah": 12,
      "written": "الثامن والعشرون"
    },
    {
      "id": 29,
      "start_surah": "الملك",
      "start_ayah": 1,
      "end_surah": "المرسلات",
      "end_ayah": 50,
      "written": "التاسع والعشرون"
    },
    {
      "id": 30,
      "start_surah": "النبأ",
      "start_ayah": 1,
      "end_surah": "الناس",
      "end_ayah": 6,
      "written": "الثلاثون"
    }
  ];
}
