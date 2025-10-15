import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class SubscriptionData {
  final Crud crud;
  SubscriptionData(this.crud);

  // إضافة اشتراك
  Future postSubscription(
    String schoolId,
    String startDate,
    String endDate,
    String amount,
    String paymentDate,
    String statusPayment,
    String status,
    String notes,
  ) async {
    var response = await crud.postData(AppLink.addSubscription, {
      'schoolId': schoolId,
      'startDate': startDate,
      'endDate': endDate,
      'amount': amount,
      'paymentDate': paymentDate,
      'statusPayment': statusPayment,
      'status': status,
      'notes': notes,
    });
    return response.fold((l) => l, (r) => r);
  }

  // استرجاع جميع الاشتراكات
  Future getSubscriptions() async {
    var response = await crud.postData(AppLink.getSubscriptions, {});
    return response.fold((l) => l, (r) => r);
  }

  // تعديل اشتراك
  Future editSubscription(
    String subscriptionId,
    String schoolId,
    String startDate,
    String endDate,
    String amount,
    String paymentDate,
    String statusPayment,
    String status,
    String notes,
  ) async {
    var response = await crud.postData(AppLink.editSubscription, {
      'subscriptionId': subscriptionId,
      'schoolId': schoolId,
      'startDate': startDate,
      'endDate': endDate,
      'amount': amount,
      'paymentDate': paymentDate,
      'statusPayment': statusPayment,
      'status': status,
      'notes': notes,
    });

    return response.fold((l) => l, (r) => r);
  }

  // حذف اشتراك
  Future deleteSubscription(String subscriptionId) async {
    var response = await crud.postData(AppLink.deleteSubscription, {
      'subscriptionId': subscriptionId,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future getDataSub(String schoolId) async {
    var response = await crud.postData(AppLink.getDataSub, {
      'school_id': schoolId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
