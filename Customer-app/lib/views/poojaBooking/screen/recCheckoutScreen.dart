// ignore_for_file: deprecated_member_use

import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/model/user_address_model.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/poojaBooking/model/poojalistmodel.dart'
    hide Package;
import 'package:cached_network_image/cached_network_image.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:skeletonizer/skeletonizer.dart';
import '../../../controllers/astromallController.dart';
import '../../../model/RecommendedPujaListModel.dart';
import '../../../model/astrologer_model.dart';
import '../../../utils/services/api_helper.dart';
import '../../bottomNavigationBarScreen.dart';
import '../../webpaymentScreen.dart';
import 'AstrologerSelectionWidget.dart';

class RecCheckoutscreen extends StatefulWidget {
  final UserAddressModel? address;
  final Package? package;
  final RecommendedPujaListModel? poojadetail;
  final int index;

  const RecCheckoutscreen({
    super.key,
    this.address,
    this.package,
    this.poojadetail,
    required this.index,
  });

  @override
  State<RecCheckoutscreen> createState() => _RecCheckoutscreenState();
}

class _RecCheckoutscreenState extends State<RecCheckoutscreen> {
  double? gst = 0;
  double? totalamount = 0.0;
  final apiHelper = APIHelper();
  final historyController = Get.find<HistoryController>();
  final bottomnavController = Get.find<BottomNavigationController>();
  final walletcontroller = Get.find<WalletController>();

  AstrologerModel? selectedAstrologer;
  @override
  void initState() {
    super.initState();
    log('data booking price is 2->  ${widget.package?.packagePrice}');
    log('image url ${widget.poojadetail?.pujaImages?[0]}  ');
    gst = (double.parse(widget.package!.packagePrice!.toString())) *
        double.parse(global.getSystemFlagValue(global.systemFlagNameList.gst)) /
        100;

    totalamount = double.tryParse(
        ((double.parse(widget.package!.packagePrice!.toString()) +
                double.parse(gst.toString()))
            .toStringAsFixed(2)));

    log('gst $gst');
    log('totalamount $totalamount');
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? scaffoldDarkColor : whiteColor,
          border: Border(
            top: BorderSide(
                width: 0.5,
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
          ),
        ),
        child: GetBuilder<AstromallController>(
          builder: (mallcontroller) => mallcontroller.userAddress.isNotEmpty
              ? InkWell(
                  onTap: () async {
                    //tap address selected
                    global.showOnlyLoaderDialog(Get.context);
                    await apiHelper
                        .placedPujaOrder(
                      packageid: widget.package!.id!,
                      pujaid: widget.poojadetail!.id!,
                      addressid: widget.address!.id!,
                      selectedAstrologer:
                          selectedAstrologer, //assign astrologer
                      recommendid: widget.poojadetail!.recommendId!.toString(),
                    )
                        .then((value) async {
                      global.hideLoader();
                      if (value != null && value['status'].toString() == "200") {
                        //proceed to payment online not enough wallet balance
                        if (value['message'] == "Pay Online.") {
                          Get.to(() => PaymentScreen(url: value['redirect']));
                        } else {
                          global.showToast(
                            message: value['message'],
                            textColor: Colors.black,
                            bgColor: Colors.white,
                          );
                          global.splashController.getCurrentUserData();
                          await walletcontroller.getAmount();
                          await historyController.getChatHistory(
                              global.currentUserId!, false);
                          Get.off(() => BottomNavigationBarScreen(index: 0));
                        }
                      } else {
                        global.showToast(
                          message:
                              'Failed to place order, please try again later!',
                          textColor: global.textColor,
                          bgColor: global.toastBackGoundColor,
                        );
                      }
                    });
                  },
                  child: Container(
                    width: 100.w,
                    height: 45,
                    margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(30.w)),
                      color:
                          isDark ? primarylightColor : Get.theme.primaryColor,
                    ),
                    child: Center(
                      child: Text(
                        'Buy Now',
                        style: Get.textTheme.titleMedium!.copyWith(
                          fontSize: 18.sp,
                          color: Colors.white,
                        ),
                      ).tr(),
                    ),
                  ),
                )
              : const SizedBox(),
        ),
      ),
      appBar: AppBar(
        title: Text('Checkout').tr(),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 70.h,
              width: 100.w,
              child: Card(
                  color: isDark ? darkCardColor : lightCardColor,
                  margin: EdgeInsets.symmetric(horizontal: 7.w),
                  elevation: 1.w,
                  child: Column(
                    children: [
                      SizedBox(height: 3.h),
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 3.w),
                        padding: EdgeInsets.all(1.w),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3.w),
                            color: isDark
                                ? Colors.blue.shade900.withOpacity(0.4)
                                : Color(0xffe7f1ff),
                            boxShadow: [
                              BoxShadow(
                                color: isDark
                                    ? Colors.black.withOpacity(0.4)
                                    : Colors.grey.withOpacity(0.2),
                                spreadRadius: 1,
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ]),
                        child: Center(
                          child: Text(
                            'Product Details',
                            style: Get.textTheme.titleMedium!.copyWith(
                              fontSize: 18.sp,
                              color: isDark
                                  ? Colors.blue.shade200
                                  : Color(0xff79b4fd),
                            ),
                          ).tr(),
                        ),
                      ),
                      SizedBox(height: 1.h),
                      _buildbannerwidget(),
                      SizedBox(height: 1.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Text('${widget.poojadetail!.pujaTitle}',
                            style: Get.textTheme.titleMedium!.copyWith(
                              color: isDark ? Colors.white : Colors.black,
                            )),
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Text('Package',
                            style: Get.textTheme.titleMedium!.copyWith(
                              color: isDark ? Colors.white : Colors.black,
                            )),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Text(
                          '${widget.poojadetail!.packages![widget.index].title} ( ${widget.poojadetail!.packages![widget.index].person} Person)',
                          style: Get.textTheme.titleMedium!.copyWith(
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Price',
                              style: Get.textTheme.titleMedium!.copyWith(
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            Text(
                              '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${widget.package!.packagePrice!}',
                              style: Get.textTheme.titleMedium!.copyWith(
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '(incl of all taxes)',
                              style: Get.textTheme.titleMedium!.copyWith(
                                color: isDark ? Colors.white60 : Colors.black54,
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Container(
                        width: double.infinity,
                        height: 0.2,
                        margin: EdgeInsets.symmetric(horizontal: 6.w),
                        color: isDark ? Colors.grey.shade700 : Colors.black,
                      ),
                      SizedBox(height: 3.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: Get.textTheme.titleMedium!.copyWith(
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            Text(
                              '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${(double.parse(widget.package!.packagePrice!)).toStringAsFixed(2)}',
                              style: Get.textTheme.titleMedium!.copyWith(
                                  fontSize: 17.sp,
                                  color: isDark
                                      ? Colors.blue.shade300
                                      : Color(0xff79b4fd),
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Assign To',
                              style: Get.textTheme.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.sp,
                                fontFamily: 'Poppins',
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Get.to(() => AstrologerSelectionWidget(
                                      onSelect: (astrologer) {
                                        setState(() {
                                          selectedAstrologer = astrologer;
                                        });
                                      },
                                    ));
                              },
                              child: Text(
                                selectedAstrologer?.name == null ||
                                        selectedAstrologer?.name == ""
                                    ? 'Select Astrologer'
                                    : (selectedAstrologer?.name ??
                                                    'Select Astrologer')
                                                .length >
                                            14
                                        ? '${selectedAstrologer?.name?.substring(0, 14)}..'
                                        : selectedAstrologer?.name ??
                                            'Select Astrologer',
                                style: Get.textTheme.bodyMedium!.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                  color: isDark
                                      ? primarylightColor
                                      : Get.theme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Container _buildbannerwidget() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: EdgeInsets.symmetric(horizontal: 3.w),
      width: 100.w,
      height: 20.h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CachedNetworkImage(
          imageUrl:
              global.buildImageUrl("${widget.poojadetail!.pujaImages![0]}"),
          fit: BoxFit.cover,
          placeholder: (context, url) => Center(
              child: Skeletonizer(
            enabled: true,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )),
          errorWidget: (context, url, error) =>
              Icon(Icons.broken_image, size: 40),
        ),
        // child: Image.network(
        //   "${imgBaseurl}${widget.poojadetail!.pujaImages![0]}",
        //   fit: BoxFit.fill,
        // ),
      ),
    );
  }
}
