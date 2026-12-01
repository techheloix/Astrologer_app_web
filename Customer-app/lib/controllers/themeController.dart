// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astrodev_guru_customer/theme/nativeTheme.dart';

class ThemeController extends GetxController implements GetxService {
  ThemeController() {
    _loadCurrentTheme();
  }

  bool _darkTheme = false;
  bool get darkTheme => _darkTheme;
  int pickColorInt = 0xffff9800;

  Color _pickColor = Color(0xffff9800);
  Color get pickColor => _pickColor;

  Color _pickSecondaryColor = Color(0xffff9800);
  Color get pickSecondaryColor => _pickSecondaryColor;

  void _loadCurrentTheme() async {
    global.sp = await SharedPreferences.getInstance();

    if (global.sp!.getBool('isDarkTheme') != null) {
      _darkTheme = global.sp!.getBool('isDarkTheme')!;
    } else {
      _darkTheme = false;
    }

    if (global.sp!.getInt('primaryColor') != null) {
      int? colorVal = global.sp!.getInt('primaryColor');
      _pickColor = Color(colorVal!);
      pickColorInt = colorVal;
    } else {
      _pickColor = Color(0xffff9800);
      _pickSecondaryColor = Color(0xffff9800);
      pickColorInt = 0xffff9800;
    }
    _applyStatusStyle();
    update();
  }

  void toggleTheme(bool isDark) async {
    _darkTheme = isDark;
    global.sp = await SharedPreferences.getInstance();
    await global.sp!.setBool('isDarkTheme', _darkTheme);
    _applyStatusStyle();
    Get.changeTheme(nativeTheme(darkModeEnabled: _darkTheme));
    update();
  }

  void _applyStatusStyle() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            _darkTheme ? Brightness.light : Brightness.dark,
        statusBarBrightness: _darkTheme ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _darkTheme ? Colors.black : Colors.white,
        systemNavigationBarIconBrightness:
            _darkTheme ? Brightness.light : Brightness.dark,
      ),
    );
  }

  void setPickColor(Color color) async {
    _pickColor = color;
    global.sp!.setInt('primaryColor', _pickColor.value);
    String hexString = "0x${color.value.toRadixString(16).padLeft(8, '0')}";
    pickColorInt = int.parse(hexString);
    global.sp!.setInt('primaryColorInt', pickColorInt);
    update();
  }

  void setSecondaryPickColor(Color color) async {
    _pickSecondaryColor = color;
    global.sp!.setInt('secondaryColor', _pickSecondaryColor.value);
    update();
  }
}
