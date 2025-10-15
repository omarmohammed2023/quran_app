import 'package:flutter/material.dart';
import 'package:system_quran/core/constant/color.dart';

class CustomTextForm extends StatefulWidget {
  final String hinttext;
  final TextEditingController mycontroller;
  final String? Function(String?)? valid;
  final Widget? icon;
  final bool isPass;

  const CustomTextForm({
    super.key,
    required this.hinttext,
    required this.mycontroller,
    this.valid,
    this.icon,
    this.isPass = false,
  });

  @override
  State<CustomTextForm> createState() => _CustomTextFormState();
}

class _CustomTextFormState extends State<CustomTextForm> {
  bool _isTextObscured = true;

  @override
  void initState() {
    super.initState();
    _isTextObscured = widget.isPass;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: _isTextObscured,
      validator: widget.valid,
      controller: widget.mycontroller,
      decoration: InputDecoration(
        suffixIcon: widget.isPass
            ? IconButton(
                icon: Icon(
                  _isTextObscured ? Icons.visibility : Icons.visibility_off,
                  color: AppColor.primaryColor,
                ),
                onPressed: () {
                  setState(() {
                    _isTextObscured = !_isTextObscured;
                  });
                },
              )
            : widget.icon,
        hintText: widget.hinttext,
        hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(vertical: 7, horizontal: 15),
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide:
              const BorderSide(color: Color.fromARGB(255, 184, 184, 184)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: const BorderSide(color: Colors.grey),
        ),
      ),
    );
  }
}
