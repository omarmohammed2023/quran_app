import 'package:flutter/material.dart';

import '../../../../core/constant/color.dart';

class CustomButtonLanguage extends StatelessWidget {
  final String textButton;
  final void Function()? onpressed;
  const CustomButtonLanguage(
      {Key? key, required this.textButton, this.onpressed})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.primaryColor,
      width: double.infinity,
      child: MaterialButton(
        onPressed: onpressed,
        padding: const EdgeInsets.symmetric(horizontal: 100),
        child: Text(
          textButton,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
