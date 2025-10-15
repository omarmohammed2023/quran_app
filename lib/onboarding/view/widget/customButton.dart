import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constant/color.dart';
import '../../controller/onboarding_controller.dart';

class CustomButtonOnBoarding extends GetView<OnBoardingControllerImpp> {
  const CustomButtonOnBoarding({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(bottom: 40),
        height: 40,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(90)),
        child: MaterialButton(
            padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 0),
            textColor: Colors.white,
            color: AppColor.primaryColor,
            child: Text(
              '8'.tr,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              controller.next();
            }));
  }
}
