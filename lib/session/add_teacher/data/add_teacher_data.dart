import '../../../../../core/class/crud.dart';
import '../../../linkapi.dart';

class SessionTeacherData {
  final Crud crud;
  SessionTeacherData(this.crud);

  Future postData(String sessionId, String teacherId, String dateAdded,
      String schoolID) async {
    var response = await crud.postData(AppLink.addSessionTeacher, {
      'sessionId': sessionId,
      'teacherId': teacherId,
      'date_Added': dateAdded,
      'schoolId': schoolID,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getSessionTeachers(String schoolID) async {
    var response = await crud.postData(AppLink.getSessionTeacher, {
      'schoolId': schoolID,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(String sessionTeacherId, String sessionId,
      String teacherId, String schoolID) async {
    var response = await crud.postData(AppLink.editSessionTeacher, {
      'sessionTeacherId': sessionTeacherId,
      'sessionId': sessionId,
      'teacherId': teacherId,
      'schoolId': schoolID,
    });

    return response.fold((l) => l, (r) => r);
  }

  // حذف ارتباط مدرس مع حلقة
  Future deleteSessionTeacher(String sessionTeacherId) async {
    var response = await crud.postData(AppLink.deleteSessionTeacher, {
      'Id': sessionTeacherId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
