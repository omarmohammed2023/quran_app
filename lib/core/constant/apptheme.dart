import 'package:flutter/material.dart';

import 'color.dart';

// ignore: non_constant_identifier_names
ThemeData ThemeEnglish = ThemeData(
    appBarTheme:
        const AppBarTheme(titleTextStyle: TextStyle(fontFamily: "Schyler")),
    // fontFamily: "Schyler",
    textTheme: TextTheme(

        // ignore: deprecated_member_use
        displayLarge: TextStyle(
            fontWeight: FontWeight.bold, fontSize: 29, color: AppColor.black),
        // ignore: deprecated_member_use
        bodyLarge: TextStyle(
            height: 2,
            color: AppColor.grey,
            fontSize: 16,
            fontWeight: FontWeight.bold)));

ThemeData themeArabic = ThemeData(
    appBarTheme: const AppBarTheme(
        titleTextStyle: TextStyle(
            fontFamily: "Schyler", fontSize: 18, fontWeight: FontWeight.bold)),
    textTheme: TextTheme(
        displayLarge: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            fontFamily: "Schyler",
            color: AppColor.black),
        bodyLarge: TextStyle(
            height: 2,
            color: AppColor.grey,
            fontSize: 16,
            fontWeight: FontWeight.bold)));
