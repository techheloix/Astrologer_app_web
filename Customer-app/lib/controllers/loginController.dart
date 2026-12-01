import 'dart:async';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/model/login_model.dart';
import 'package:astrodev_guru_customer/utils/services/api_helper.dart';
import 'package:astrodev_guru_customer/views/loginScreen.dart';
import 'package:astrodev_guru_customer/views/verifyPhoneScreen.dart'
    show VerifyPhoneScreen;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:phone_number_hint/phone_number_hint.dart';
import '../model/device_info_login_model.dart';
import '../views/bottomNavigationBarScreen.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class LoginController extends GetxController {
  late TextEditingController phoneController;
  late TextEditingController nameController;
  final phoneNumberHintPlugin = PhoneNumberHint();
  final phonefocus = FocusNode();
  final namefocus = FocusNode();
  SplashController splashController = Get.find<SplashController>();
  String validationId = "";
  double second = 0;
  var maxSecond;
  String countryCode = "+91";
  Timer? time;
  Timer? time2;
  String smsCode = "";
  String capturedOTP = "";
  String? errorText;
  APIHelper apiHelper = APIHelper();
  var flag = '🇮🇳';
  final couponController = TextEditingController();
  bool? isCouponValid;
  bool isButtonVisible = false;
  dynamic couponcode = '';
  var isChecked = false.obs;

  // ---- Phone OTP (Laravel /api/send-otp + /api/verify-otp) state ----
  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  String? otpErrorText;

  // Method to toggle the state
  void toggleCheckbox(bool? value) {
    isChecked.value = value ?? false;
  }

  Future<void> getNumberFromHintPlugin() async {
    try {
      print('triger the getNumberFromHintPlugin');
      final result = await phoneNumberHintPlugin.requestHint() ?? '';
      if (result.isNotEmpty) {
        phoneController.text =
            result.replaceFirst(RegExp(r'^\+?\d{1,3}(?=\d{10}$)'), '');
        print('Phone Number form hint: $result');
      }
    } catch (e) {
      debugPrint('Error in getNumberFromHintPlugin(): $e');
    } finally {
      update();
    }
  }

  void applyCoupon() async {
    global.showOnlyLoaderDialog(Get.context);
    await global.checkBody().then((result) async {
      if (result) {
        await apiHelper
            .checkReferalcodestatus(couponController.text.trim())
            .then((result) async {
          global.hideLoader();
          print('return referal status ${result}');
          if (result.status == "200") {
            isCouponValid = true; // Valid coupon
            couponcode = result.recordList.referralToken;
            print('added referal code is ${couponcode}');
            update();
          } else {
            isCouponValid = false; // Invalid coupon
            update();
          }
        });
      }
    });
  }

  @override
  void onInit() {
    phoneController = TextEditingController();
    nameController = TextEditingController();
    super.onInit();
  }

  var loaderVisibility = true;
  final TextEditingController urlTextContoller = TextEditingController();
  Map dataResponse = {};
  String phoneOrEmail = '';
  String otp = '';
  bool isInitIos = false;

  timer() {
    maxSecond = 60;
    update();
    print("maxSecond:- ${maxSecond}");
    time = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (maxSecond > 0) {
        maxSecond--;
        update();
      } else {
        time!.cancel();
      }
    });
  }

  updateCountryCode(value) {
    countryCode = value.toString();
    print('countryCode -> $countryCode');
    update();
  }

  bool countryvalidator = false;

  bool validedPhone() {
    String pattern =
        r'^\s*(?:\+?(\d{1,3}))?[-. (]*(\d{3})[-. )]*(\d{3})[-. ]*(\d{4})(?: *x(\d+))?\s*$';
    RegExp regExp = new RegExp(pattern);
    if (phoneController.text.length == 0) {
      errorText = 'Please enter mobile number';
      update();
      return false;
    } else if (!regExp.hasMatch(phoneController.text)) {
      errorText = 'Please enter valid mobile number';
      update();
      return false;
    } else {
      return true;
    }
  }

  /// Step 1: ask the Laravel backend to send an OTP to [contactno].
  /// Laravel owns the 2Factor integration; this app never talks to
  /// 2Factor or sees its API key.
  Future<void> sendOtp(
    String contactno,
    BuildContext context, {
    bool isResend = false,
  }) async {
    if (isSendingOtp) return;
    isSendingOtp = true;
    otpErrorText = null;
    update();
    try {
      final result = await apiHelper.sendOtp(contactno, countryCode);
      isSendingOtp = false;
      update();
      if (result != null && result.status == "200") {
        timer();
        if (!isResend) {
          Get.to(() => VerifyPhoneScreen(phoneNumber: contactno));
        } else {
          Fluttertoast.showToast(msg: "OTP sent to $contactno");
        }
      } else {
        global.showToast(
          message: _extractMessage(result, fallback: 'Failed to send OTP'),
          textColor: Colors.white,
          bgColor: Colors.red,
        );
      }
    } catch (e) {
      isSendingOtp = false;
      update();
      global.showToast(
        message: 'Failed to send OTP',
        textColor: Colors.white,
        bgColor: Colors.red,
      );
      print('Exception in sendOtp(): ' + e.toString());
    }
  }

  /// Step 2: verify the OTP with Laravel. On success Laravel returns the
  /// same auth-token shape as /loginAppUser, so we reuse the existing
  /// session-save flow.
  Future<void> verifyOtp(String contactno, String otp) async {
    if (isVerifyingOtp) return;
    isVerifyingOtp = true;
    otpErrorText = null;
    update();
    try {
      final result = await apiHelper.verifyOtp(contactno, countryCode, otp);
      isVerifyingOtp = false;
      update();
      if (result != null && result.status == "200") {
        await _handleLoginSuccess(result.recordList);
      } else {
        final message = _extractMessage(result, fallback: 'Invalid OTP');
        otpErrorText = message;
        update();
        global.showToast(
          message: message,
          textColor: Colors.white,
          bgColor: Colors.red,
        );
      }
    } catch (e) {
      isVerifyingOtp = false;
      otpErrorText = 'Invalid OTP';
      update();
      global.showToast(
        message: 'Invalid OTP',
        textColor: Colors.white,
        bgColor: Colors.red,
      );
      print('Exception in verifyOtp(): ' + e.toString());
    }
  }

  String _extractMessage(dynamic result, {required String fallback}) {
    try {
      final body = result?.recordList;
      if (body is Map && body['message'] != null) {
        return body['message'].toString();
      }
    } catch (_) {}
    return fallback;
  }

  loginAndSignupUser(
    int? phoneNumber,
    String email,
    String country,
    String? name,
  ) async {
    try {
      debugPrint("User name Send to Api $name");
      await global.getDeviceData();
      LoginModel loginModel = LoginModel();
      email.toString() != ""
          ? loginModel.contactNo = null
          : loginModel.contactNo = phoneNumber.toString();
      email.toString() == "" ? null : loginModel.email = email.toString();
      name.toString() != ""
          ? loginModel.username = name
          : loginModel.username = "";
      loginModel.countryCode = countryCode.toString();
      loginModel.country = country.toString();
      loginModel.deviceInfo = DeviceInfoLoginModel();
      loginModel.deviceInfo?.appId = global.appId;
      loginModel.deviceInfo?.appVersion = global.appVersion;
      loginModel.deviceInfo?.deviceId = global.deviceId;
      loginModel.deviceInfo?.deviceLocation = global.deviceLocation ?? "";
      loginModel.deviceInfo?.deviceManufacturer = global.deviceManufacturer;
      loginModel.deviceInfo?.deviceModel = global.deviceManufacturer;
      loginModel.deviceInfo?.fcmToken = global.fcmToken;
      loginModel.deviceInfo?.appVersion = global.appVersion;
      loginModel.deviceInfo?.onesignalSubscriptionID =
          OneSignal.User.pushSubscription.id;
      loginModel.referalCode = couponcode.toString();

      await apiHelper.loginSignUp(loginModel).then((result) async {
        if (result.status == "200") {
          await _handleLoginSuccess(result.recordList);
        } else {
          global.hideLoader();
          Get.off(() => LoginScreen());
        }
      });
    } catch (e) {
      global.hideLoader();
      print("Exception in loginAndSignupUser():-" + e.toString());
    }
  }

  /// Shared by phone-OTP login and the legacy /loginAppUser path: saves the
  /// Laravel auth token via the app's existing session mechanism and takes
  /// the user to the home screen.
  Future<void> _handleLoginSuccess(dynamic body) async {
    var recordId = body["recordList"];
    var token = body["token"];
    global.myToken = token;
    var tokenType = body["token_type"];
    final isFreeChat = body['is_freechat'];
    final defaultCallTime = body['defaultCallTime'];
    await global.saveCurrentUser(recordId["id"], token, tokenType);
    await global.getCurrentUser();
    print('token $token');
    print('tokenType $tokenType');
    Get.find<BottomNavigationController>().astrologerList.clear();
    Get.find<BottomNavigationController>().update();

    print("isfreetime is  $isFreeChat");
    print("isfreeChat is  $defaultCallTime");

    await global.sp!.setBool("is_freechat", isFreeChat);
    await global.sp!.setInt('defaultTime', defaultCallTime);

    await splashController.getCurrentUserData();
    await Get.find<BottomNavigationController>().getAstrologerList(
      isLazyLoading: true,
    );
    await Get.find<HomeController>().gethistorydetails();

    time?.cancel();
    update();
    debugPrint("free chat value $isFreeChat");
    Get.find<BottomNavigationController>().setIndex(0, 0);
    Get.off(() => BottomNavigationBarScreen(index: 0));
  }

  Future<UserCredential> signInWithGoogle() async {
    global.showOnlyLoaderDialog(Get.context);
    // Create GoogleSignIn instance
    final GoogleSignIn googleSignIn = GoogleSignIn();

    // Force sign out to show the account picker every time
    await googleSignIn.signOut();

    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

    if (googleUser == null) throw Exception('Sign-in cancelled by user.');

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    global.hideLoader();

    return await FirebaseAuth.instance.signInWithCredential(credential);
  }
}
