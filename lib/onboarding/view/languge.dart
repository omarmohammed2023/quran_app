import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/onboarding/view/onboarding.dart';

import '../../core/function/alertexitapp.dart';
import '../../core/localization/chengelocal.dart';
import 'widget/language/custombutton.dart';

class LanguageScreen extends GetView<LocalController> {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: WillPopScope(
      onWillPop: () async {
        return await alertExitApp(context);
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "1".tr,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(
              height: 20,
            ),
            CustomButtonLanguage(
              textButton: "39".tr,
              onpressed: () {
                controller.changeLang("ar");
                Get.to(const OnBoarding());
              },
            ),
            const SizedBox(
              height: 20,
            ),
            CustomButtonLanguage(
              textButton: "40".tr,
              onpressed: () {
                controller.changeLang("en");
                Get.to(const OnBoarding());
              },
            )
          ],
        ),
      ),
    ));
  }
}
