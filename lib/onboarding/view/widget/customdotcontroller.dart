import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constant/color.dart';
import '../../controller/onboarding_controller.dart';
import '../../data/static.dart';

class CustomDotController extends StatelessWidget {
  const CustomDotController({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OnBoardingControllerImpp>(
        init: OnBoardingControllerImpp(),
        builder: ((controller) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 30),
                ),
                ...List.generate(
                    onBoardingList.length,
                    (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: controller.current == index ? 20 : 10,
                          height: 10,
                          margin: const EdgeInsets.only(right: 7),
                          decoration: BoxDecoration(
                              color: AppColor.primaryColor2,
                              borderRadius: BorderRadius.circular(10)),
                        ))
              ],
            )));
  }
}
