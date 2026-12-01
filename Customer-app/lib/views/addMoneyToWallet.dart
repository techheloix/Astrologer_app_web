// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/model/businessLayer/baseRoute.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart';
import 'package:astrodev_guru_customer/views/multiDesignLayout/home_widget/bottomInfoCard.dart';
import 'package:astrodev_guru_customer/views/paymentInformationScreen.dart';
import 'package:astrodev_guru_customer/widget/CanvasStyle/topWaveCliper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';

class AddmoneyToWallet extends BaseRoute {
  AddmoneyToWallet({a, o}) : super(a: a, o: o, r: 'AddMoneyToWallet');
  final WalletController walletController = Get.find<WalletController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Add money to wallet').tr(),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
        ),
        body: Container(
          child: GetBuilder<SplashController>(builder: (splash) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.all(20),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? primarylightColor.withOpacity(0.1) : null,
                      gradient: isDark
                          ? null
                          : LinearGradient(
                              colors: [
                                primarylightColor,
                                primarylightColor.withOpacity(0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Available Balance',
                              style: TextStyle(
                                color:
                                    isDark ? primarylightColor : Colors.white,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ).tr(),
                          ],
                        ),
                        SizedBox(height: 8),
                        global.getSystemFlagValueForLogin(
                                    global.systemFlagNameList.walletType) ==
                                "Wallet"
                            ? Text(
                                '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${(splashController.currentUser?.walletAmount ?? 0).toString()}',
                                style: TextStyle(
                                  color:
                                      isDark ? primarylightColor : Colors.white,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              )
                            : Row(
                                children: [
                                  Text(
                                    '${(splashController.currentUser?.walletAmount ?? 0).toString().split('.').first}',
                                    style: TextStyle(
                                      color: isDark
                                          ? primarylightColor
                                          : Colors.white,
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.w,
                                  ),
                                  Image.network(
                                    global.getSystemFlagValueForLogin(
                                        global.systemFlagNameList.coinIcon),
                                    height: 3.h,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Image.asset(
                                      'assets/images/coin.png',
                                      height: 3.h,
                                    ),
                                  )
                                ],
                              ),
                        SizedBox(height: 8),
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Recharge Your Wallet Now',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ).tr(),
                        ),
                      ],
                    ),
                  ),

                  // Recharge Options Section
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Recharge',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ).tr(),
                        SizedBox(height: 16),
                        GetBuilder<WalletController>(builder: (c) {
                          return GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            physics: NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: walletController.paymentAmount.length,
                            itemBuilder: (context, index) {
                              final hasCashback = walletController
                                      .paymentAmount[index].cashback !=
                                  0;
                              return GestureDetector(
                                onTap: () {
                                  if (global
                                          .getSystemFlagValueForLogin(global
                                              .systemFlagNameList.walletType)
                                          .toString() ==
                                      "Wallet") {
                                    Get.to(() => PaymentInformationScreen(
                                          amount: double.parse(walletController
                                              .paymentAmount[index].amount
                                              .toString()),
                                          cashback: walletController
                                              .paymentAmount[index].cashback,
                                        ));
                                  } else {
                                    print(
                                        "country:- ${global.user.countryCode}");
                                    Get.to(() => PaymentInformationScreen(
                                          amount: global.user.countryCode.toString() == "+91"
                                              ? double.parse(walletController.paymentAmount[index].amount.toString()) /
                                                  double.parse(global
                                                      .getSystemFlagValueForLogin(global
                                                          .systemFlagNameList
                                                          .InrToCoin)
                                                      .toString())
                                              : double.parse(walletController
                                                      .paymentAmount[index]
                                                      .amount
                                                      .toString()) /
                                                  double.parse(global
                                                      .getSystemFlagValueForLogin(
                                                          global.systemFlagNameList.UsdToCoin)
                                                      .toString()),
                                          cashback: walletController
                                              .paymentAmount[index].cashback,
                                        ));
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    color:
                                        isDark ? darkCardColor : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isDark
                                          ? (hasCashback
                                              ? primarylightColor.withValues(
                                                  alpha: 0.4)
                                              : darkBorderColor)
                                          : (hasCashback
                                              ? Get.theme.primaryColor
                                                  .withOpacity(0.3)
                                              : Colors.grey.withOpacity(0.2)),
                                      width: hasCashback ? 1 : 0.5,
                                    ),
                                    boxShadow: isDark
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: hasCashback
                                                  ? Get.theme.primaryColor
                                                      .withOpacity(0.1)
                                                  : Colors.black
                                                      .withOpacity(0.03),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                  ),
                                  child: Stack(
                                    children: [
                                      // Cashback Badge
                                      if (hasCashback)
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.orange.shade400,
                                                  Colors.deepOrange.shade500,
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.orange
                                                      .withOpacity(0.3),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: Colors.white,
                                                  size: 12,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  'EXTRA',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const SizedBox(height: 10),
                                            global.getSystemFlagValueForLogin(
                                                        global
                                                            .systemFlagNameList
                                                            .walletType) ==
                                                    "Wallet"
                                                ? Text(
                                                    '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${walletController.paymentAmount[index].amount}',
                                                    style: TextStyle(
                                                      fontSize: 24,
                                                      color: isDark
                                                          ? Colors.white
                                                          : Colors.black87,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  )
                                                : Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        '${walletController.paymentAmount[index].amount}',
                                                        style: TextStyle(
                                                          fontSize: 24,
                                                          color: isDark
                                                              ? Colors.white
                                                              : Colors.black87,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Image.network(
                                                        global.getSystemFlagValueForLogin(
                                                            global
                                                                .systemFlagNameList
                                                                .coinIcon),
                                                        height: 3.h,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            Image.asset(
                                                          'assets/images/coin.png',
                                                          height: 3.h,
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                            if (hasCashback) ...[
                                              const SizedBox(height: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? primarylightColor
                                                          .withValues(
                                                              alpha: 0.15)
                                                      : Get.theme.primaryColor
                                                          .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '+${walletController.paymentAmount[index].cashback}% Extra',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark
                                                        ? primarylightColor
                                                        : Get
                                                            .theme.primaryColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }),
                        SizedBox(height: 24),
                      ],
                    ),
                  ),
                  BottomInfoCard()
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
