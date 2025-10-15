import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class CenterData {
  final Crud crud;
  CenterData(this.crud);

  Future postData(String centerName, String centerPhone, String centerAddress,
      String centerEmail, String centerDate) async {
    var response = await crud.postData(AppLink.addCenter, {
      'centerName': centerName,
      'centerPhone': centerPhone,
      'centerAddress': centerAddress,
      'centerEmail': centerEmail,
      'centerDate': centerDate,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getCenters() async {
    var response = await crud.postData(AppLink.getCenter, {});
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(String centerId, String centerName, String centerPhone,
      String centerAddress, String centerEmail, String centerDate) async {
    var response = await crud.postData(AppLink.editCenter, {
      'centerId': centerId,
      'centerName': centerName,
      'centerPhone': centerPhone,
      'centerAddress': centerAddress,
      'centerEmail': centerEmail,
      'centerDate': centerDate,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future deleteCenter(String centerId) async {
    var response = await crud.postData(AppLink.deleteCenter, {
      'CenterId': centerId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
