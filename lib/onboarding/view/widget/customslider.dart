import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../controller/onboarding_controller.dart';
import '../../data/static.dart';

class CustomSliderOnBoarding extends GetView<OnBoardingControllerImpp> {
  const CustomSliderOnBoarding({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller.pageController,
      onPageChanged: (val) {
        controller.onPageChenge(val);
      },
      itemCount: onBoardingList.length,
      itemBuilder: (context, i) => SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 30.h),
            onBoardingList[i].isImage == false
                ? Lottie.asset(
                    onBoardingList[i].image!,
                    width: 300,
                    height: Get.width / 1.3,
                    fit: BoxFit.fill,
                  )
                : (onBoardingList[i].image != null && onBoardingList[i].image!.isNotEmpty)
                    ? Image.asset(
                        onBoardingList[i].image!,
                        width: 250,
                        height: Get.width / 1.3,
                      )
                    : SizedBox(
                        height: 20.h,
                      ),
            Text(
              onBoardingList[i].title ?? '',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Container(
              width: double.infinity,
              alignment: Alignment.center,
              child: Text(
                onBoardingList[i].body ?? '',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
