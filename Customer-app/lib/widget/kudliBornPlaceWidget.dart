// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/model/getPdfPrice_model.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/placeOfBrithSearchScreen.dart';
import 'package:astrodev_guru_customer/widget/drodownWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';

class KundliBornPlaceWidget extends StatefulWidget {
  final KundliController kundliController;
  const KundliBornPlaceWidget({
    Key? key,
    required this.kundliController,
  }) : super(key: key);

  @override
  State<KundliBornPlaceWidget> createState() => _KundliBornPlaceWidgetState();
}

class _KundliBornPlaceWidgetState extends State<KundliBornPlaceWidget> {
  // "basic" = free, no paid PDF. The three paid tiers below must be looked
  // up from pdfPriceData by their `type` string — the backend's
  // `pdf/price` response is an unordered list of all price rows (it also
  // includes the legacy `medium` tier and the unrelated `matching` tier),
  // not a fixed 3-element array, so indexing it positionally silently
  // charges the wrong amount for the wrong tier.
  String type = "basic";

  WalletController walletController = Get.find<WalletController>();

  /// Matches the website's three-tier picker exactly (it deliberately
  /// hides the legacy `medium` row) — see kundali-report.blade.php.
  RecordList? _tier(String pdfType) {
    final list = widget.kundliController.pdfPriceData?.recordList;
    if (list == null) return null;
    for (final r in list) {
      if (r.type == pdfType) return r;
    }
    return null;
  }

  Widget _tierTile({
    required bool isDark,
    required String pdfType,
    required String label,
  }) {
    final price = _tier(pdfType)?.price;
    final isCoinWallet = global.getSystemFlagValueForLogin(
            global.systemFlagNameList.walletType) !=
        "Wallet";
    return Flexible(
      flex: 1,
      child: RadioListTile(
        title: isCoinWallet
            ? Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("$label (${price ?? '-'}").tr(),
                  SizedBox(width: 0.4.w),
                  Image.network(
                    global.getSystemFlagValueForLogin(
                        global.systemFlagNameList.coinIcon),
                    height: 1.4.h,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/coin.png',
                      height: 1.4.h,
                    ),
                  ),
                  Text(")")
                ],
              )
            : Text("$label (₹${price ?? '-'})").tr(),
        value: pdfType,
        groupValue: type,
        dense: true,
        activeColor: isDark ? primarylightColor : Get.theme.primaryColor,
        contentPadding: EdgeInsets.all(0.0),
        onChanged: (value) {
          setState(() {
            type = value!;
          });
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 10,
        ),
        InkWell(
          onTap: () {
            Get.to(() => PlaceOfBirthSearchScreen());
          },
          child: IgnorePointer(
            child: TextField(
              controller: widget.kundliController.birthKundliPlaceController,
              onChanged: (_) {},
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                suffixIcon: Icon(Icons.search,
                    color: isDark ? Colors.white60 : Colors.grey),
                isDense: true,
                filled: true,
                fillColor: isDark ? darkCardColor : Colors.white,
                border: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: isDark ? darkBorderColor : Colors.grey.shade300),
                  borderRadius: const BorderRadius.all(Radius.circular(10.0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: isDark ? darkBorderColor : Colors.grey.shade300),
                  borderRadius: const BorderRadius.all(Radius.circular(10.0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color:
                          isDark ? primarylightColor : Get.theme.primaryColor),
                  borderRadius: const BorderRadius.all(Radius.circular(10.0)),
                ),
                hintText: tr('Birth Place'),
                hintStyle: TextStyle(
                  color: isDark ? Colors.white54 : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const SizedBox(
          height: 25,
        ),
        Flexible(
          flex: 1,
          child: RadioListTile(
            title: Text("Basic").tr(),
            value: "basic",
            groupValue: type,
            dense: true,
            activeColor: isDark ? primarylightColor : Get.theme.primaryColor,
            contentPadding: EdgeInsets.all(0.0),
            onChanged: (value) {
              setState(() {
                type = value!;
              });
            },
          ),
        ),
        if (widget.kundliController.pdfPriceData!.isFreeSession == true)
          Flexible(
            flex: 1,
            child: RadioListTile(
              title: Text("Free Kundali").tr(),
              value: "small",
              groupValue: type,
              dense: true,
              activeColor:
                  isDark ? primarylightColor : Get.theme.primaryColor,
              contentPadding: EdgeInsets.all(0.0),
              onChanged: (value) {
                setState(() {
                  type = value!;
                });
              },
            ),
          )
        else ...[
          _tierTile(isDark: isDark, pdfType: "small", label: "Basic Horo"),
          _tierTile(
              isDark: isDark,
              pdfType: "12_month_prediction",
              label: "12 Months Prediction"),
          _tierTile(isDark: isDark, pdfType: "large", label: "Detailed Horo"),
        ],
        SizedBox(
          height: 10,
        ),
        Text(
          "Select Your Kundali Language",
          style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: 18.sp),
        ),
        SizedBox(
          height: 10,
        ),
        DropDownWidget(
          item: [
            'English',
            'Tamil',
            'Kannada',
            'Telugu',
            'Hindi',
            'Malayalam',
            'Spanish',
            'French',
          ],
          hint: tr(
            'Select Your Language',
          ),
          callId: 4,
        ),
        SizedBox(
          height: 15,
        ),
        SizedBox(
          width: double.infinity,
          height: 45,
          child: TextButton(
            style: ButtonStyle(
              padding: WidgetStateProperty.all(const EdgeInsets.all(0)),
              backgroundColor: WidgetStateProperty.all(
                  isDark ? primarylightColor : Get.theme.primaryColor),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.w),
                ),
              ),
            ),
            onPressed: () async {
              // "basic" = free, no paid PDF — no balance check needed.
              // "small" while isFreeSession is true is the free first
              // Kundali — also no charge.
              final bool isFreeChoice = type == "basic" ||
                  (type == "small" &&
                      widget.kundliController.pdfPriceData!.isFreeSession ==
                          true);
              final int? price = isFreeChoice ? 0 : _tier(type)?.price;

              if (!isFreeChoice &&
                  price != null &&
                  global.splashController.currentUser!.walletAmount! <
                      price) {
                global.showMinimumBalancePopup(
                    context,
                    price.toString(),
                    "",
                    walletController.payment,
                    "Chat",
                    isForGift: true);
              } else {
                if (widget.kundliController.birthKundliPlaceController.text ==
                    "") {
                  global.showToast(
                    message: 'Please select birth place',
                    textColor: global.textColor,
                    bgColor: global.toastBackGoundColor,
                  );
                } else {
                  widget.kundliController
                      .updateIcon(widget.kundliController.initialIndex);
                  global.showOnlyLoaderDialog(context);
                  await widget.kundliController.addKundliData(
                      type, isFreeChoice ? 0 : (price ?? 0));
                  await widget.kundliController.getKundliList();
                  widget.kundliController.initialIndex = 0;
                  global.hideLoader();
                  Get.back();
                }
              }
            },
            child: Text(
              'Submit',
              textAlign: TextAlign.center,
              style: TextStyle(color: isDark ? Colors.black : Colors.white),
            ).tr(),
          ),
        ),
      ],
    );
  }
}
