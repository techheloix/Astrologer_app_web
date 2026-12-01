import 'dart:math';
import 'package:astrodev_guru_customer/controllers/themeController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

const Color primaryLight = Color(0xfffce4ec);
const Color whiteColor = Color(0xffffffff);
const Color darkGreen = Color(0xff0FF022420);
const Color buttonIconColor = Color(0xffffffff);
const Color textColor = Color(0xff000000);
const Color lightGrey = Color(0xfff2f2f3);
const Color colorGrey = Color(0xff676A6C);
const Color greenColor = Color(0xff43a047);
const Color lightredColor = Color(0xffe57373);

const Color scaffoldLightColor = Color(0xFFFFFDF5);
const Color scaffoldDarkColor = Colors.black;

const Color appBarLightColor = Color(0xFFFFFDF5);
const Color appBarDarkColor = Colors.black;

const Color textLightColor = Colors.black;
const Color textDarkColor = Colors.white;

const Color appBarTextLightColor = Colors.black;
const Color appBarTextDarkColor = Colors.white;

const Color primaryDarkColor = Colors.black;
const Color primarylightColor = Color(0xffff9800);

Color darkCardColor = Colors.grey.shade900;
Color lightCardColor = Colors.white;

Color darkBorderColor = Colors.grey.shade800;

final List<Color> staticColors = [
  Colors.orange,
  Colors.red,
  Colors.deepOrangeAccent,
  Colors.amber,
  Colors.orangeAccent,
];

Color getRandomColor(int index) {
  return staticColors[index % staticColors.length];
}

Color getCategoryColor() {
  final random = Random();
  return categoriesColors[random.nextInt(categoriesColors.length)];
}

// -------- Categroies Color Code------------
final List<Color> categoriesColors = [
  Color(0xffFFF9C4),
  Color(0xffFFE0B2),
  Color(0xffFFCCBC),
  Color(0xffF0F4C3),
  Color(0xffF8BBD0),
  Color(0xffFFE0B2),
];
final List<Color> catBorderColors = [
  Color(0xFFFBC02D),
  Color(0xFFFB8C00),
  Color(0xFFF4511E),
  Color(0xFFC0CA33),
  Color(0xFFE91E63),
  Color(0xFFFB8C00),
];

InputDecoration phoneNumberInputDecoration({String? hitText}) {
  return InputDecoration(
    contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10),
    isDense: true,
    focusColor: Colors.black,
    filled: true,
    border: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(100.w),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(100.w),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(100.w),
    ),
    fillColor: Colors.white,
    hintText: '$hitText',
    hintStyle: Get.theme.textTheme.bodyMedium!.copyWith(
      color: Colors.grey,
      fontSize: 15.sp,
      fontWeight: FontWeight.w400,
    ),
  );
}
