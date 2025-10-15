import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SqlDB {
  static Database? _db;

  Future<Database?> get db async {
    if (_db == null || !_db!.isOpen) {
      print("فتح قاعدة البيانات...");
      _db = await initialDb();
    }
    return _db;
  }

  Future<Database> initialDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'omar.db'); // database path
    return await openDatabase(
      path,
      onCreate: _onCreate,
      version: 11,
      onUpgrade: _onUpgrade,
    );
  }

  _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 11) {
      // إضافة العمود is_synced إذا لم يكن موجودًا
      try {
        await db.execute("ALTER TABLE daily_report ADD COLUMN evaluation INTEGER DEFAULT 0");
      } catch (e) {
        print("العمود is_synced موجود بالفعل أو حدث خطأ أثناء التحديث: $e");
      }
    }
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT, 
        name TEXT NOT NULL,
        password INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE session_create (
        session_id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_name TEXT NOT NULL,
        session_data_create TEXT,
        session_location TEXT,
        session_data_study TEXT,
        session_type_cat TEXT,
        session_type TEXT,
        session_note TEXT,
        school_id INTEGER,
       is_synced INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE student (
        student_id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_name TEXT NOT NULL,
        Date_Of_Birth TEXT,
        student_algans TEXT,
        class_id INTEGER,
        student_image TEXT,
        is_active INTEGER,
        is_genitive INTEGER,
        school_name TEXT,
        PARENT_ID INTEGER,
        Type_of_relation TEXT,
        school_id INTEGER,
        is_synced INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
CREATE TABLE parents (
  PARENT_ID INTEGER PRIMARY KEY AUTOINCREMENT,
  PARENT_NAME TEXT NOT NULL,
  WORK TEXT,
  ADDRESS_WORK TEXT,
  ADDRESS_HOME TEXT,
  TEL TEXT,
  TEL2 TEXT,
  school_id INTEGER NOT NULL,
  is_synced INTEGER DEFAULT 0,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (school_id) REFERENCES schools (school_id)
);
''');
    await db.execute('''
      CREATE TABLE view_student_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT NOT NULL,
        student_name TEXT NOT NULL,
        date_added TEXT NOT NULL,
        session_name TEXT NOT NULL,
        session_id TEXT NOT NULL,
        teacher_name TEXT NOT NULL,
        is_synced INTEGER DEFAULT 0,
        UNIQUE(student_id, session_id)
      )
    ''');
    //تم مسح الترقيم التلقائي
    await db.execute('''
      CREATE TABLE  daily_report (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        date TEXT NOT NULL, 
        type TEXT NOT NULL,
        start_surah_id INTEGER NOT NULL,
        start_ayah INTEGER NOT NULL,
        end_surah_id INTEGER NOT NULL,
        end_ayah INTEGER NOT NULL,
         evaluation INTEGER DEFAULT 0,
        notes TEXT,
        is_synced INTEGER DEFAULT 0,
        school_id INTEGER,
        session_id INTEGER,
        FOREIGN KEY (student_id) REFERENCES student(student_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE attendance (
        id  INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        session_id INTEGER NOT NULL,
        date_day TEXT,
        state TEXT,
        notes TEXT,
        school_id Text,
        is_synced INTEGER DEFAULT 0,
        FOREIGN KEY (student_id) REFERENCES student(student_id),
        FOREIGN KEY (session_id) REFERENCES session_create(session_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE teacher (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tech_name TEXT NOT NULL,
        algans INTEGER NOT NULL,
        can_add_students INTEGER NOT NULL,
        date_of_birth TEXT NOT NULL,
        identity_type TEXT,
        identity_num TEXT,
        almuhal TEXT,
        almuhal_date TEXT,
        scoil_state TEXT NOT NULL,
        child_num INTEGER,
        work_other TEXT,
        address_work TEXT,
        address_home TEXT,
        tel TEXT,
        is_synced INTEGER DEFAULT 0,
        image_Name TEXT NOT NULL,
        school_id INTEGER NOT NULL
      )
    ''');

    await db.execute('''
   CREATE TABLE teacher_attendance (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  teacher_id INTEGER NOT NULL,
  date_day TEXT NOT NULL,
  state TEXT NOT NULL,
  notes TEXT DEFAULT '',
  school_id INTEGER NOT NULL,
  is_synced INTEGER DEFAULT 0,
  FOREIGN KEY (teacher_id) REFERENCES teacher(id) ON DELETE CASCADE
)

    ''');

    await db.execute('''
          CREATE TABLE plans(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id INTEGER,
            school_id INTEGER,
            plan_type TEXT,
            from_sura INTEGER,
            from_ayah INTEGER,
            to_sura INTEGER,
            to_ayah INTEGER,
            start_date TEXT,
            end_date TEXT,
            state_plan INTEGER DEFAULT 0,
            notes TEXT,
            is_synced INTEGER DEFAULT 0,
            created_at TEXT,
             updated_at TEXT,
    is_deleted INTEGER DEFAULT 0

          )
        ''');
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY,
        subject_id INTEGER,
        title TEXT NOT NULL,
        author TEXT,
        level TEXT,
        notes TEXT,
        school_id INTEGER,
        is_synced INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
CREATE TABLE Subjects (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  is_synced INTEGER DEFAULT 0
)
''');
    await db.execute('''
    CREATE TABLE IF NOT EXISTS books (
      book_id INTEGER PRIMARY KEY,
      subject_id INTEGER NOT NULL,
      title TEXT NOT NULL,
      author TEXT,
      level TEXT,
      notes TEXT,
      school_id INTEGER,
      is_synced INTEGER DEFAULT 0,
      FOREIGN KEY (subject_id) REFERENCES Subjects(id),
      FOREIGN KEY (school_id) REFERENCES session_create(school_id)
    )
  ''');
    await db.execute('''
      CREATE TABLE lessons (
        id INTEGER PRIMARY KEY,
        session_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        lesson_title TEXT NOT NULL,
        content TEXT,
        notes TEXT,
        lesson_date TEXT,
        school_id INTEGER,
         is_synced INTEGER DEFAULT 0,
        FOREIGN KEY (session_id) REFERENCES session_create(session_id),
        FOREIGN KEY (book_id) REFERENCES books(book_id)
      )
    ''');
    await db.execute('''
  CREATE TABLE exam_types (
    exam_type_id INTEGER PRIMARY KEY AUTOINCREMENT,
    type_name TEXT NOT NULL,
    school_id INTEGER NOT NULL,
    is_synced INTEGER DEFAULT 0
  )
''');
    await db.execute('''
  CREATE TABLE evaluation_criteria (
    criterion_id INTEGER PRIMARY KEY AUTOINCREMENT,
    description TEXT NOT NULL,
    full_mark REAL NOT NULL,
    deduction_value REAL NOT NULL,
    school_id INTEGER NOT NULL,
    is_synced INTEGER DEFAULT 0
  )
''');
    await db.execute('''
    CREATE TABLE exams (
    exam_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    school_id INTEGER NOT NULL,
    exam_type_id INTEGER NOT NULL,
    exam_date TEXT NOT NULL,
    exam_month TEXT NOT NULL,
    start_surah_id INTEGER NOT NULL,
    start_ayah INTEGER NOT NULL,
    end_surah_id INTEGER NOT NULL,
    end_ayah INTEGER NOT NULL,
    is_synced INTEGER DEFAULT 0
    )
  ''');
    await db.execute('''
  CREATE TABLE exam_evaluations (
    exam_id INTEGER NOT NULL,
    question_number INTEGER NOT NULL,
    criterion_id INTEGER NOT NULL,
    error_count INTEGER NOT NULL,
    is_synced INTEGER DEFAULT 0,
    school_id INTEGER NOT NULL,
    PRIMARY KEY (exam_id, question_number, criterion_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id),
    FOREIGN KEY (criterion_id) REFERENCES evaluation_criteria(criterion_id),
    FOREIGN KEY (question_number) REFERENCES exam_questions(id) ON DELETE CASCADE
  )
''');

    await db.execute('''
  CREATE TABLE exam_questions (
  question_id INTEGER PRIMARY KEY AUTOINCREMENT,
  exam_id     INTEGER NOT NULL,
  question_number INTEGER NOT NULL,
  surah_id    INTEGER NOT NULL,
  ayah_number INTEGER NOT NULL,
  school_id   INTEGER NOT NULL,
  is_synced   INTEGER NOT NULL DEFAULT 0   -- 0 = لم يُرسل بعد
)
''');
    await db.execute('''
  CREATE TABLE IF NOT EXISTS sync_info (
    table_name TEXT PRIMARY KEY,
    last_sync TEXT
  )
''');
    print("تم إنشاء قاعدة البيانات والجداول المطلوبة.");
  }

  Future<List<Map>> readData(String sql) async {
    Database? mydb = await db;
    return mydb != null ? await mydb.rawQuery(sql) : [];
  }

  // إدخال البيانات
  Future<int?> insertData(String sql) async {
    Database? mydb = await db;
    return mydb != null ? await mydb.rawInsert(sql) : null;
  }

  // حذف البيانات
  Future<int> deleteData(String sql) async {
    Database? mydb = await db;
    return mydb != null ? await mydb.rawDelete(sql) : 0;
  }

  // تحديث البيانات
  Future<int> updateData(String sql) async {
    Database? mydb = await db;
    return mydb != null ? await mydb.rawUpdate(sql) : 0;
  }

  ///////////////////////////
  Future<List<Map<String, dynamic>>> getSessions() async {
    Database? mydb = await db;
    return mydb != null ? await mydb.query("session_create") : [];
  }

  Future<List<Map<String, dynamic>>> getStudents() async {
    Database? mydb = await db;
    return mydb != null ? await mydb.query("student") : [];
  }
}
//  await db.execute('DROP TABLE daily_report ');
//     await db.execute('''
//       CREATE TABLE  daily_report (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         student_id INTEGER NOT NULL,
//         date TEXT NOT NULL, 
//         type TEXT NOT NULL,
//         start_surah_id INTEGER NOT NULL,
//         start_ayah INTEGER NOT NULL,
//         end_surah_id INTEGER NOT NULL,
//         end_ayah INTEGER NOT NULL,
//         notes TEXT,
//         is_synced INTEGER DEFAULT 0,
//         school_id INTEGER,
//         session_id INTEGER,
//         FOREIGN KEY (student_id) REFERENCES student(student_id)
//       )
//     ''');