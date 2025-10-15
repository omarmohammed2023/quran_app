import 'package:flutter/material.dart';
import 'package:system_quran/core/constant/color.dart';

class CustomTextFormAuth extends StatelessWidget {
  final String hintText;
  final String labelText;
  final IconData icondata;
  final TextEditingController? myController;
  final String? Function(String?) valid;
  final void Function()? onTapIcon;
  final Function(String)? onChange;
  final Color? iconColor;
  final bool? ispassword;
  final TextInputType keyboardType;
  final bool? enabled;
  final int? maxLine;

  const CustomTextFormAuth({
    super.key,
    required this.hintText,
    required this.labelText,
    required this.icondata,
    required this.myController,
    required this.valid,
    this.ispassword,
    this.onTapIcon,
    this.keyboardType = TextInputType.text,
    this.enabled,
    obscureText,
    this.iconColor,
    this.onChange,
    this.maxLine,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 18),
      child: TextFormField(
        maxLines: maxLine,
        onChanged: onChange,
        enabled: enabled,
        validator: valid,
        obscureText: ispassword == null || ispassword == false ? false : true,
        controller: myController,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 5, horizontal: 19),
          label: Text(
            labelText,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontFamily: "Schyler",
              color: AppColor.primaryColor,
            ),
          ),
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: "Schyler",
            color: AppColor.grey,
          ),
          suffixIcon: InkWell(
            onTap: onTapIcon,
            child: Icon(
              icondata,
              color: iconColor ?? AppColor.primaryColor,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: AppColor.grey, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: AppColor.primaryColor, width: 2),
          ),
        ),
      ),
    );
  }
}
