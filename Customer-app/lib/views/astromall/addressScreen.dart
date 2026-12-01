// ignore_for_file: must_be_immutable, deprecated_member_use

import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/views/astromall/addNewAddressScreen.dart';
import 'package:astrodev_guru_customer/views/astromall/productPurchaseScreen.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../controllers/astromallController.dart';

class AddressScreen extends StatelessWidget {
  AddressScreen({super.key});
  final walletController = Get.find<WalletController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
        title: Text('Address').tr(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GetBuilder<AstromallController>(builder: (astromallController) {
                return InkWell(
                  onTap: () async {
                    await astromallController.removeData();
                    Get.to(() => AddNewAddressScreen());
                  },
                  child: Container(
                    width: 100.w,
                    height: 6.h,
                    margin: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                primarylightColor.withValues(alpha: 0.7),
                                primarylightColor,
                              ]
                            : [
                                Get.theme.primaryColor.withValues(alpha: 0.6),
                                Get.theme.primaryColor,
                              ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(width: 3.w),
                        Icon(
                          Icons.add,
                          color: isDark ? Colors.black : Colors.white,
                          size: 24.sp,
                        ),
                        const SizedBox(width: 3),
                        Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            'Add New Address',
                            style: Get.textTheme.titleMedium!.copyWith(
                              fontSize: 18.sp,
                              color: isDark ? Colors.black : Colors.white,
                            ),
                          ).tr(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              GetBuilder<AstromallController>(builder: (astromallController) {
                return astromallController.userAddress.isEmpty
                    ? Container(
                        alignment: Alignment.center,
                        height: 80.h,
                        child: Text(
                          'Please add your address',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 17.sp,
                          ),
                        ).tr(),
                      )
                    : ListView.builder(
                        itemCount: astromallController.userAddress.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 1.h),
                        itemBuilder: (context, index) {
                          final address =
                              astromallController.userAddress[index];

                          return Stack(
                            children: [
                              Container(
                                margin: EdgeInsets.only(bottom: 2.h),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDark ? darkCardColor : Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: isDark
                                        ? darkBorderColor
                                        : primarylightColor.withValues(
                                            alpha: 0.5),
                                    width: 0.5,
                                  ),
                                  boxShadow: isDark
                                      ? null
                                      : [
                                          BoxShadow(
                                            color: Colors.grey.shade200,
                                            blurRadius: 10,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Name with gradient accent line
                                    Row(
                                      children: [
                                        Container(
                                          width: 5,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? primarylightColor
                                                : Get.theme.primaryColor,
                                            borderRadius:
                                                BorderRadius.circular(3),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            address.name,
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black,
                                                fontSize: 15.sp),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 1.h),

                                    // Address details
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          color: isDark
                                              ? primarylightColor
                                              : Colors.redAccent,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            '${address.flatNo}, ${address.locality}, ${address.city}, ${address.state}, ${address.country}',
                                            style: TextStyle(
                                                fontSize: 14.sp,
                                                color: isDark
                                                    ? Colors.white70
                                                    : Colors.black87),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 0.8.h),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.pin_drop,
                                          color: isDark
                                              ? primarylightColor
                                              : Colors.orange,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          address.pincode.toString(),
                                          style: TextStyle(
                                              fontSize: 14.sp,
                                              color: isDark
                                                  ? Colors.white70
                                                  : Colors.black87),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 0.8.h),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.phone,
                                          color: isDark
                                              ? primarylightColor
                                              : Colors.green,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          address.phoneNumber,
                                          style: TextStyle(
                                              fontSize: 14.sp,
                                              color: isDark
                                                  ? Colors.white70
                                                  : Colors.black87),
                                        ),
                                      ],
                                    ),
                                    if (address.phoneNumber2 != "") ...[
                                      SizedBox(height: 0.8.h),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.phone_android,
                                            color: isDark
                                                ? primarylightColor
                                                : Colors.blueAccent,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            address.phoneNumber2.toString(),
                                            style: TextStyle(
                                                fontSize: 14.sp,
                                                color: isDark
                                                    ? Colors.white70
                                                    : Colors.black87),
                                          ),
                                        ],
                                      ),
                                    ],
                                    SizedBox(height: 1.h),

                                    // Select button
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          double charge = double.parse(
                                              astromallController
                                                  .astroProductbyId[0].amount
                                                  .toString());
                                          if (charge <=
                                              global.splashController
                                                  .currentUser!.walletAmount!) {
                                            Get.to(() => OrderPurchaseScreen(
                                                amount: charge));
                                          } else {
                                            global
                                                .showOnlyLoaderDialog(context);
                                            await walletController.getAmount();
                                            global.hideLoader();
                                            global.showMinimumBalancePopup(
                                                context,
                                                charge.toString(),
                                                '',
                                                walletController.payment,
                                                "",
                                                isForGift: true);
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          elevation: isDark ? 0 : 5,
                                          shadowColor: isDark
                                              ? Colors.transparent
                                              : Colors.greenAccent,
                                          backgroundColor: isDark
                                              ? primarylightColor
                                              : Colors.green.shade600,
                                          foregroundColor: isDark
                                              ? Colors.black
                                              : Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          minimumSize: const Size(90, 36),
                                        ),
                                        child: Text(
                                          'Select',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13.sp,
                                              color: isDark
                                                  ? Colors.black
                                                  : Colors.white),
                                        ).tr(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Floating Edit Icon
                              Positioned(
                                top: 10,
                                right: 10,
                                child: InkWell(
                                  onTap: () async {
                                    global.showOnlyLoaderDialog(context);
                                    await astromallController
                                        .getEditAddress(index);
                                    astromallController.update();
                                    global.hideLoader();
                                    Get.to(() =>
                                        AddNewAddressScreen(id: address.id));
                                  },
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isDark
                                        ? Colors.grey.shade800
                                        : Colors.blue.shade100,
                                    child: Icon(
                                      Icons.edit,
                                      color: isDark
                                          ? primarylightColor
                                          : Colors.blue.shade800,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
              })
            ],
          ),
        ),
      ),
    );
  }
}
