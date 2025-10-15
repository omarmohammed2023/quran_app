import 'dart:convert';
import 'package:dartz/dartz.dart';
import '../../core/class/statusrequest.dart';
import 'package:http/http.dart' as http;
import '../function/checkinternet.dart';

class Crud {
  Future<Either<StatusRequest, Map>> postData2(
      String link, List<Map> data) async {
    try {
      // تحويل البيانات إلى JSON
      final body = jsonEncode(data);
      // print(body);
      var response = await http.post(
        Uri.parse(link),
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print(response.body);
        return Right(json.decode(response.body));
      } else {
        return Left(StatusRequest.serverFailure);
      }
    } catch (e) {
      return Left(StatusRequest.serverException);
    }
  }

  Future<Either<StatusRequest, Map>> postData(String linkurl, Map data) async {
    try {
      if (await checkInternet()) {
        var response = await http.post(
          Uri.parse(linkurl),
          body: data,
        );

        print("Response Status: ${response.statusCode}");
        print("Response Body: ${response.body}");

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map responseBody = json.decode(utf8.decode(response.bodyBytes));
          return Right(responseBody);
        } else {
          return const Left(StatusRequest.serverFailure);
        }
      } else {
        return const Left(StatusRequest.offlineFailure);
      }
    } catch (e) {
      print("Exception occurred: $e");
      return const Left(StatusRequest.serverException);
    }
  }
}
