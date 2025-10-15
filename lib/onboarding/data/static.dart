import 'package:get/get.dart';
import 'model/onboardingmodel.dart';
import '../../core/constant/imageasset.dart';

List<OnBoardingModel> onBoardingList = [
  OnBoardingModel(
      title: "مرحبًا بكم في تطبيق حلقتي".tr,
      body: "الحل الشامل لإدارة حلقاتك القرآنية بكل كفاءة واحترافية".tr,
      image: AppImageAsset.login,
      isImage: true),
  OnBoardingModel(
      title: "تقارير ذكية".tr,
      body:
          "سجل تقارير الحفظ اليومية، وأصدر تقارير دورية بصيغة PDF، وأرسلها لأولياء الأمور عبر الواتساب"
              .tr,
      image: AppImageAsset.three,
      isImage: false),
  OnBoardingModel(
      title: "عمل دون اتصال".tr,
      body:
          "أضف التحضير والتقارير بدون إنترنت مع مزامنة البيانات عند الاتصال".tr,
      image: AppImageAsset.twe,
      isImage: false),
  OnBoardingModel(
      title: "صلاحيات متعددة".tr,
      body:
          "مدير، مدرس، ولي أمر - لكلٍ صلاحياته الخاصة لمتابعة العملية التعليمية"
              .tr,
      image: AppImageAsset.one,
      isImage: false),
];
