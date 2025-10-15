import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/color.dart';

class CustomButtonAuth extends StatelessWidget {
  final String title;
  final void Function()? onpressed;
  const CustomButtonAuth({super.key, required this.title, this.onpressed});

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.symmetric(vertical: 20.h),
        height: 40.h,
        child: MaterialButton(
            padding: EdgeInsets.symmetric(horizontal: 100.h, vertical: 0),
            textColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            color: AppColor.primaryColor,
            onPressed: onpressed,
            child: Text(
              title,
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            )));
  }
}
