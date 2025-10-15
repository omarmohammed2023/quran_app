import '../../core/constant/color.dart';
import '../../core/function/alertexitapp.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/onboarding_controller.dart';
import 'widget/customButton.dart';
import 'widget/customdotcontroller.dart';
import 'widget/customslider.dart';

class OnBoarding extends StatelessWidget {
  const OnBoarding({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(OnBoardingControllerImpp());

    return Scaffold(
      backgroundColor: AppColor.background,
      body: WillPopScope(
        onWillPop: () async {
          return await alertExitApp(context);
        },
        child: SafeArea(
          child: OrientationBuilder(
            builder: (context, orientation) {
              if (orientation == Orientation.portrait) {
                // 📱 الوضع العمودي
                return Column(
                  children: const [
                    Padding(padding: EdgeInsets.only(top: 10)),
                    Expanded(flex: 4, child: CustomSliderOnBoarding()),
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          CustomDotController(),
                          Spacer(),
                          CustomButtonOnBoarding(),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                // 🖥️ الوضع الأفقي
                return Row(
                  children: const [
                    Expanded(flex: 3, child: CustomSliderOnBoarding()),
                    Expanded(
                      flex: 2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomDotController(),
                          SizedBox(height: 20),
                          CustomButtonOnBoarding(),
                        ],
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
// 