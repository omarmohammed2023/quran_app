import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';
import '../../../core/class/crud.dart';
import '../../../linkapi.dart';
import '../../../sqldata/data/sqlift.dart';

class SubjectBookData {
  final Crud crud;
  MyServices services = Get.find();
  final SqlDB sqlDB = SqlDB();

  SubjectBookData(this.crud);

  Future<List<Map<String, dynamic>>> getBooksFromLocal() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      return await mydb.query("books");
    }
    return [];
  }

  Future<void> saveBooksToLocal(List<Map<String, dynamic>> books) async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      Batch batch = mydb.batch();
      for (var book in books) {
        batch.insert(
          "books",
          book,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    }
  }

  Future getBooks() async {
    var response = await crud.postData(AppLink.getBook, {
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => l, (r) => r);
  }

  Future addBook(String subjectId, String title, String author, String level,
      String notes) async {
    var response = await crud.postData(AppLink.addBook, {
      'subjectId': subjectId,
      'title': title,
      'author': author,
      'level': level,
      'notes': notes,
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => l, (r) => r);
  }

  Future editBook(String id, String subjectId, String title, String author,
      String level, String notes) async {
    var response = await crud.postData(AppLink.editBook, {
      'id': id,
      'subjectId': subjectId,
      'title': title,
      'author': author,
      'level': level,
      'notes': notes,
      'schoolId': services.sharedPreferences.getString('schoolId'),
    });
    return response.fold((l) => l, (r) => r);
  }

  Future deleteBook(String id) async {
    var response = await crud.postData(AppLink.deleteBook, {'id': id});
    return response.fold((l) => l, (r) => r);
  }
}
