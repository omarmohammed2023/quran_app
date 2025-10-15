import 'package:sqflite/sqflite.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

class FunStorage {
  SqlDB sqlDB = SqlDB();

  /// مزامنة البيانات مع قاعدة البيانات المحلية
  Future<void> saveDataWithCheck(
    String tableName,
    List<Map<String, dynamic>> data,
    List<String> uniqueKeys,
  ) async {
    Database? mydb = await sqlDB.db;

    if (mydb == null) {
      print("خطأ: قاعدة البيانات غير متوفرة");
      return;
    }
    Set<String> newKeysSet =
        data.map((row) => uniqueKeys.map((key) => row[key]).join('-')).toSet();

    var batch = mydb.batch();

    try {
      batch = mydb.batch();

      for (var row in data) {
        String whereClause = uniqueKeys.map((key) => "$key = ?").join(" AND ");
        List<dynamic> whereArgs = uniqueKeys.map((key) => row[key]).toList();

        var existingRecords = await mydb.query(
          tableName,
          where: whereClause,
          whereArgs: whereArgs,
        );

        if (existingRecords.isEmpty) {
          batch.insert(
            tableName,
            {...row, 'is_synced': 0}, // تعيين الحقل كمزامن
            conflictAlgorithm:
                ConflictAlgorithm.replace, // تحديث السجل في حال وجود تعارض
          );
          print("تم إدخال سجل جديد: $row");
        } else {
          // التحقق من الاختلاف قبل التحديث
          var existingRecord = existingRecords.first;
          bool isDifferent = row.entries.any((entry) {
            var key = entry.key;
            var value = entry.value?.toString().trim();
            var existingValue = existingRecord[key]?.toString().trim();
            return key != 'id' && value != existingValue;
          });

          if (isDifferent) {
            batch.update(
              tableName,
              {...row, 'is_synced': 0}, // تعيين الحقل كمزامن
              where: whereClause,
              whereArgs: whereArgs,
            );
            print("تم تحديث السجل: $row");
          }
        }
      }

      // تنفيذ الإدخالات والتحديثات
      await batch.commit(noResult: true);

      print("تم مزامنة بيانات الشاشة بنجاح");
      ////
      var localData = await mydb.query(tableName);
      for (var localRow in localData) {
        String localKey = uniqueKeys.map((key) => localRow[key]).join('-');
        if (!newKeysSet.contains(localKey)) {
          print("سيتم حذف السجل غير الموجود على السيرفر: $localRow");
          batch.delete(
            tableName,
            where: uniqueKeys.map((key) => "$key = ?").join(" AND "),
            whereArgs: uniqueKeys.map((key) => localRow[key]).toList(),
          );
        }
      }
      // AND is_synced = 0
      await batch.commit(noResult: true);

      ///
    } catch (e) {
      print("خطأ أثناء المزامنة: ${e.toString()}");
    }
  }
}






  // Future<void> saveStudentsLocally(
  //     List<Map<String, dynamic>> studentData) async {
  //   Database? mydb = await sqlDB.db;
  //   await mydb!.transaction((txn) async {
  //     try {
  //       await txn.delete("student");
  //       for (var student in studentData) {
  //         await txn.insert("student", student);
  //       }
  //     } catch (e) {
  //       print("حدث خطأ أثناء حفظ الطلاب: $e");
  //     }
  //   });
  // }

  // Future<void> saveSessionsLocally(
  //     List<Map<String, dynamic>> sessionData) async {
  //   Database? mydb = await sqlDB.db;
  //   await mydb!.transaction((txn) async {
  //     await txn.delete("session_create");
  //     for (var session in sessionData) {
  //       await txn.insert("session_create", session);
  //       print("تم إدخال الحلقات: ");
  //     }
  //   });
  // }

  // Future<void> saveSessionsStudentLocally(
  //     List<Map<String, dynamic>> sessionData) async {
  //   Database? mydb = await sqlDB.db;
  //   await mydb!.transaction((txn) async {
  //     await txn.delete("view_student_sessions");
  //     for (var session in sessionData) {
  //       await txn.insert("view_student_sessions", session);
  //       print("تم إدخال الحلقات والطلاب : ");
  //     }
  //   });
  // }

  // Future<void> saveAttendanceLocally(
  //     List<Map<String, dynamic>> sessionData) async {
  //   Database? mydb = await sqlDB.db;
  //   await mydb!.transaction((txn) async {
  //     await txn.delete("attendance");
  //     for (var session in sessionData) {
  //       await txn.insert("attendance", session);
  //       print("تم إدخال الحضور  : ");
  //     }
  //   });
  // }
