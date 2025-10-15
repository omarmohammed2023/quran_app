import '../../core/constant/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../service/services.dart';

class MyMiddleware extends GetMiddleware {
  MyServices myServices = Get.find();

  @override
  // ignore: overridden_fields
  int? priority = 1;
  @override
  RouteSettings? redirect(String? route) {
    if (myServices.sharedPreferences.getString("step") == "2") {
      return const RouteSettings(name: AppRoutes.home);
    }
    print(myServices.sharedPreferences.getString("step"));
    if (myServices.sharedPreferences.getString("step") == "1") {
      // myServices.sharedPreferences.setString("role", "Admin");
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}
