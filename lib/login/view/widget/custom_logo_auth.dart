import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:system_quran/core/constant/imageasset.dart';

import '../../controller/login_controller.dart';

class CustomLogoAuth extends StatelessWidget {
  CustomLogoAuth({super.key});
  LoginControllerImp controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: controller.internetChecker.isConnected.value == true
          ? Lottie.network(
              "https://lottie.host/752400ab-a8ce-4e03-a981-bdc373fb4dfa/2dRrtKN4bb.json",
              width: 220,
              height: 220,
              fit: BoxFit.fill,
            )
          : Container(
              width: 120,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(70)),
              child: Image.asset(
                AppImageAsset.login,
                height: 100,
                width: 100,
                fit: BoxFit.fill,
              )),
    );
  }
}
