// service_option_card.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class ServiceOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String priceText;
  final String discountedPrice;
  final double? iconsSize;
  final Color iconColor;
  final bool isFree;
  final bool isDiscounted;

  const ServiceOptionCard(
      {super.key,
      required this.icon,
      required this.title,
      required this.discountedPrice,
      required this.priceText,
      required this.isFree,
      required this.isDiscounted,
      this.iconsSize,
      required this.iconColor});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    Widget coinIcon(double height) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0),
          child: Image.network(
            global
                .getSystemFlagValueForLogin(global.systemFlagNameList.coinIcon),
            height: height,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.monetization_on,
              size: height,
              color: Colors.amber,
            ),
          ),
        );

    bool isWallet = global
            .getSystemFlagValueForLogin(global.systemFlagNameList.walletType) ==
        "Wallet";

    return Expanded(
      child: Container(
        height: 15.h,
        margin: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: isDark ? darkCardColor : lightCardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 76 : 13),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: iconColor.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: (iconsSize ?? 20) + 2,
                color: iconColor,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ).tr(),
            if (isFree)
              Text(
                "Free",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ).tr()
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDiscounted)
                    isWallet
                        ? Text(
                            "${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} $priceText/min",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600,
                              decoration: TextDecoration.lineThrough,
                              fontWeight: FontWeight.w400,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                priceText,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.grey.shade600,
                                  decoration: TextDecoration.lineThrough,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              coinIcon(1.1.h),
                              Text(
                                "/min",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.grey.shade600,
                                  decoration: TextDecoration.lineThrough,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          )
                  else
                    const SizedBox(height: 14),
                  const SizedBox(height: 2),
                  isWallet
                      ? Text(
                          "${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${isDiscounted ? discountedPrice : priceText}/min",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: isDark ? Colors.white : darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isDiscounted ? discountedPrice : priceText,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: isDark ? Colors.white : darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            coinIcon(1.3.h),
                            Text(
                              "/min",
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: isDark ? Colors.white : darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
