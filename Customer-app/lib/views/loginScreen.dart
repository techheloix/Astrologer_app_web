// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/controllers/loginController.dart';
import 'package:astrodev_guru_customer/controllers/search_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/config.dart';
import 'package:astrodev_guru_customer/utils/couponcode.dart';
import 'package:astrodev_guru_customer/utils/global.dart';
import 'package:astrodev_guru_customer/views/bottomNavigationBarScreen.dart';
import 'package:astrodev_guru_customer/views/verifyPhoneScreen.dart';
import 'package:astrodev_guru_customer/widget/CanvasStyle/rotatingTagline.dart';
import 'package:astrodev_guru_customer/widget/textFieldWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:translator/translator.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({Key? key}) : super(key: key);
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final homeController = Get.find<HomeController>();
  final _initialPhone = PhoneNumber(isoCode: "IN");
  final googleTranslator = GoogleTranslator();
  final loginController = Get.find<LoginController>();
  late String? codeVerifier;

  @override
  void initState() {
    super.initState();
    loginController.phonefocus.addListener(() {
      if (loginController.phonefocus.hasFocus) {
        loginController.getNumberFromHintPlugin();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: isDark ? scaffoldDarkColor : Colors.white,
          resizeToAvoidBottomInset: false,
          body: Container(
            padding: EdgeInsets.all(2.w),
            height: 100.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () {
                        Get.find<SearchControllerCustom>()
                            .serachTextController
                            .clear();
                        Get.find<SearchControllerCustom>().searchText = '';
                        homeController.myOrders.clear();
                        BottomNavigationController bottomNavigationController =
                            Get.find<BottomNavigationController>();
                        bottomNavigationController.setIndex(0, 0);
                        Get.off(() => BottomNavigationBarScreen(index: 0));
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 5.w, top: 2.h),
                        child: Text(
                          "Skip",
                          textAlign: TextAlign.end,
                          style: Get.theme.textTheme.bodyMedium!.copyWith(
                              color:
                                  isDark ? primarylightColor : Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontSize: 17.sp),
                        ).tr(),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.w),
                  child: Image.asset("assets/images/splash.png",
                      fit: BoxFit.cover, height: Get.height * 0.14),
                ),
                SizedBox(height: 20),
                Text(
                  "Welcome to ${splashController.appName}",
                  style: TextStyle(
                      color: isDark ? primarylightColor : Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp),
                ),
                SizedBox(height: Get.height * 0.02),
                Container(
                    width: Get.width,
                    margin: EdgeInsets.symmetric(horizontal: Get.width * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GetBuilder<LoginController>(builder: (loginController) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                margin: EdgeInsets.symmetric(horizontal: 1.w),
                                decoration: BoxDecoration(
                                  color: isDark ? darkCardColor : Colors.white,
                                  borderRadius:
                                      const BorderRadius.all(Radius.circular(10)),
                                  border: Border.all(color: isDark ? darkBorderColor : Colors.grey.shade400),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 2),
                                  child: SizedBox(
                                    child: Theme(
                                      data: ThemeData(
                                        brightness: isDark ? Brightness.dark : Brightness.light,
                                        dialogTheme: DialogThemeData(
                                          contentTextStyle: TextStyle(
                                              color: isDark ? Colors.white : Colors.black),
                                          backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                                          surfaceTintColor: isDark ? Colors.grey[800] : Colors.white,
                                        ),
                                      ),
                                      //MOBILE
                                      child: SizedBox(
                                        child: InternationalPhoneNumberInput(
                                          maxLength: 10,
                                          textFieldController:
                                              loginController.phoneController,
                                          focusNode: loginController.phonefocus,
                                          textStyle: TextStyle(
                                            color: isDark ? Colors.white : Colors.black,
                                          ),
                                          inputDecoration: InputDecoration(
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                      vertical: 3.w),
                                              border: InputBorder.none,
                                              hintText: tr('Phone number'),
                                              hintStyle: Get
                                                  .theme.textTheme.bodySmall!
                                                  .copyWith(
                                                fontSize: 15.sp,
                                                color: Colors.grey,
                                              )),
                                          selectorConfig: const SelectorConfig(
                                            trailingSpace: false,
                                            leadingPadding: 2,
                                            selectorType: PhoneInputSelectorType
                                                .BOTTOM_SHEET,
                                          ),
                                          ignoreBlank: false,
                                          autoValidateMode:
                                              AutovalidateMode.disabled,
                                          selectorTextStyle: TextStyle(
                                              color: isDark ? Colors.white : Colors.black),
                                          searchBoxDecoration: InputDecoration(
                                              isDense: true,
                                              contentPadding: EdgeInsets.symmetric(
                                                  horizontal: 7.w, vertical: 3.w),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(2.w)),
                                                borderSide: BorderSide(
                                                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                                              ),
                                              hintText: "Search",
                                              hintStyle: Get.theme.textTheme.bodyMedium!.copyWith(
                                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                              )),
                                          initialValue: _initialPhone,
                                          formatInput: false,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                              signed: true, decimal: false),
                                          inputBorder: InputBorder.none,
                                          onSaved: (PhoneNumber number) {
                                            print(
                                                'On Saved: ${number.dialCode}');
                                            loginController.updateCountryCode(
                                                number.dialCode);
                                          },
                                          onFieldSubmitted: (value) {
                                            print(
                                                'On onFieldSubmitted: $value');
                                            loginController.phonefocus
                                                .unfocus();
                                          },
                                          onInputChanged: (PhoneNumber number) {
                                            print(
                                                'countryCode ${number.dialCode}');
                                            loginController.updateCountryCode(
                                                number.dialCode);
                                          },
                                          onSubmit: () {
                                            print('On onSubmit:');
                                            loginController.phonefocus
                                                .unfocus();
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              loginController.phoneController.text.length == 10
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5),
                                      child: Column(
                                        children: [
                                          SizedBox(height: 10),
                                          TextFieldWidget(
                                            borderRadius: 10,
                                            controller:
                                                loginController.nameController,
                                            labelText: 'Your Name(Optional)',
                                            focusNode:
                                                loginController.namefocus,
                                            inputFormatter: [
                                              FilteringTextInputFormatter.allow(
                                                  RegExp("[a-zA-Z ]"))
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                  : SizedBox(),
                              Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Obx(() => Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Transform.scale(
                                              scale: 1,
                                              child: Checkbox(
                                                visualDensity: VisualDensity
                                                    .compact, // Removes extra spacing

                                                value: loginController
                                                    .isChecked.value,
                                                onChanged: loginController
                                                    .toggleCheckbox,
                                              ),
                                            ),
                                            loginController.isChecked.value
                                                ? SizedBox.shrink()
                                                : Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 1, right: 0),
                                                    child: Text(
                                                      'Have a referral code?',
                                                      style: Get.theme.textTheme
                                                          .bodyMedium!
                                                          .copyWith(
                                                              color: isDark ? Colors.white70 : Colors.black87,
                                                              fontSize: 16.sp),
                                                    ).tr(),
                                                  ),
                                            loginController.isChecked.value
                                                ? Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            6.0),
                                                    child: CouponInputScreen())
                                                : SizedBox.shrink(),
                                          ],
                                        )),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: loginController.isSendingOtp
                                    ? null
                                    : () async {
                                        bool isValid =
                                            loginController.validedPhone();
                                        loginController.phonefocus.unfocus();
                                        loginController.namefocus.unfocus();
                                        if (isValid) {
                                          dynamic phoneno = loginController
                                              .phoneController.text;
                                          print('phone no is $phoneno');
                                          if (phoneno.toString() ==
                                              '9797979797') {
                                            loginController.timer();
                                            Get.to(
                                              () => VerifyPhoneScreen(
                                                phoneNumber: '9797979797',
                                              ),
                                            );
                                          } else {
                                            await loginController.sendOtp(
                                              phoneno.toString(),
                                              context,
                                            );
                                          }
                                        } else {
                                          Fluttertoast.showToast(
                                            msg: "Invalid Mobile Number",
                                          );
                                        }
                                      },
                                child: Container(
                                  height: 45,
                                  width: double.infinity,
                                  margin: EdgeInsets.symmetric(horizontal: 1.w),
                                  decoration: BoxDecoration(
                                    color: isDark ? primarylightColor : Get.theme.primaryColor,
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10)),
                                  ),
                                  child: loginController.isSendingOtp
                                      ? Center(
                                          child: SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: isDark
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Text(
                                              'SEND OTP',
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.black
                                                    : Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                            ).tr(),
                                            Image.asset(
                                              'assets/images/arrow_left.png',
                                              color: isDark
                                                  ? Colors.black
                                                  : Colors.white,
                                              width: 20,
                                            )
                                          ],
                                        ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Column(
                                children: [
                                  Text(
                                    "Want to Know? Only on AstroDev Guru",
                                    textAlign: TextAlign.center,
                                    style: Get.theme.textTheme.bodyMedium!.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: isDark ? Colors.white : Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  RotatingTagline(),
                                ],
                              ),
                            ],
                          );
                        }),
                      ],
                    )),
                Expanded(child: SizedBox()),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: Get.theme.textTheme.bodyMedium!.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                      children: [
                        const TextSpan(
                            text: 'By signing up, you agree to our '),
                        TextSpan(
                          text: 'Terms of use',
                          style: Get.theme.textTheme.bodyMedium!.copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: Get.theme.primaryColor,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Get.theme.primaryColor,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              launchUrl(Uri.parse(termsconditionUrl));
                            },
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: Get.theme.textTheme.bodyMedium!.copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: Get.theme.primaryColor,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Get.theme.primaryColor,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              launchUrl(Uri.parse(privacyUrl));
                            },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: Get.height * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
