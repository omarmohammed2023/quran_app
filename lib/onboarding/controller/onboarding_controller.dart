import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constant/routes.dart';
import '../../core/service/services.dart';
import '../data/static.dart';

abstract class OnBoarginController extends GetxController {
  onPageChenge(int index);
  next();
}

class OnBoardingControllerImpp extends OnBoarginController {
  int current = 0;
  late PageController pageController;
  MyServices myServices = Get.find();
  @override
  onPageChenge(int index) {
    current = index;
    update();
  }

  @override
  next() {
    current++;
    if (current > onBoardingList.length - 1) {
      myServices.sharedPreferences.setString("step", "1");
      Get.offAllNamed(AppRoutes.login);
    } else {
      pageController.animateToPage(current,
          duration: const Duration(milliseconds: 900), curve: Curves.easeInOut);
    }
  }

  @override
  void onInit() {
    pageController = PageController();
    super.onInit();
  }
}
