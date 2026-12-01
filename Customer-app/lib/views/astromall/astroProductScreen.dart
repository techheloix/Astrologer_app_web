// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/astromall/productDetailScreen.dart';
import 'package:astrodev_guru_customer/views/searchByNameScreen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../controllers/astromallController.dart';
import '../../widget/commonAppbar.dart';

class AstroProductScreen extends StatelessWidget {
  final String appbarTitle;
  final String sliderImage;
  final int productCategoryId;
  AstroProductScreen(
      {Key? key,
      required this.appbarTitle,
      required this.sliderImage,
      required this.productCategoryId})
      : super(key: key);
  final AstromallController astromallController =
      Get.find<AstromallController>();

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
        title: Text(
          appbarTitle,
        ),
        actions: [
          IconButton(
              onPressed: () {
                Get.to(() => SearchByNameScreen(
                      productCategoryId: productCategoryId,
                    ));
              },
              icon: Icon(Icons.search))
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          astromallController.astroProduct.clear();
          astromallController.isAllDataLoadedForProduct = false;
          astromallController.productCatId = productCategoryId;
          astromallController.update();
          await astromallController.getAstromallProduct(
              productCategoryId, false);
        },
        child: astromallController.astroProduct.isEmpty
            ? Center(
                child: Text('Product not available').tr(),
              )
            : SingleChildScrollView(
                controller:
                    astromallController.astromallProductScrollController,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GetBuilder<AstromallController>(builder: (c) {
                      return astromallController.astroProduct.length == 0
                          ? Center(
                              child: Text('Product not available').tr(),
                            )
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 250,
                                childAspectRatio: 3 / 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              physics: NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.all(8),
                              shrinkWrap: true,
                              itemCount:
                                  astromallController.astroProduct.length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () async {
                                    global.showOnlyLoaderDialog(context);
                                    await astromallController.getproductById(
                                        astromallController
                                            .astroProduct[index].id);
                                    global.hideLoader();
                                    Get.to(() => ProductDetailScreen(
                                          index: index,
                                        ));
                                  },
                                  child: Container(
                                    alignment: Alignment.bottomCenter,
                                    height: 300,
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: isDark
                                              ? primarylightColor.withValues(
                                                  alpha: 0.3)
                                              : Colors.grey.shade800),
                                      image: DecorationImage(
                                        fit: BoxFit.cover,
                                        colorFilter: ColorFilter.mode(
                                            Colors.black.withOpacity(0.4),
                                            BlendMode.darken),
                                        image: CachedNetworkImageProvider(
                                            "${astromallController.astroProduct[index].productImage}"),
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          astromallController
                                              .astroProduct[index].name,
                                          maxLines: 2,
                                          textAlign: TextAlign.start,
                                          style: Get.textTheme.titleMedium!
                                              .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 12),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            global.getSystemFlagValueForLogin(
                                                        global
                                                            .systemFlagNameList
                                                            .walletType) ==
                                                    "Wallet"
                                                ? Text(
                                                    '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${astromallController.astroProduct[index].amount}/-',
                                                    style: Get
                                                        .textTheme.titleMedium!
                                                        .copyWith(
                                                            color: Colors.white,
                                                            fontSize: 11))
                                                : Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                          '${astromallController.astroProduct[index].amount.toString().split(".").first}',
                                                          style: Get.textTheme
                                                              .titleMedium!
                                                              .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize:
                                                                      11)),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Image.network(
                                                        global.getSystemFlagValueForLogin(
                                                            global
                                                                .systemFlagNameList
                                                                .coinIcon),
                                                        height: 2.2.h,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            Image.asset(
                                                          'assets/images/coin.png',
                                                          height: 2.2.h,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            SizedBox(
                                              height: 30,
                                              child: TextButton(
                                                  onPressed: () async {
                                                    global.showOnlyLoaderDialog(
                                                        context);
                                                    await astromallController
                                                        .getproductById(
                                                            astromallController
                                                                .astroProduct[
                                                                    index]
                                                                .id);
                                                    global.hideLoader();
                                                    Get.to(() =>
                                                        ProductDetailScreen(
                                                          index: index,
                                                        ));
                                                  },
                                                  child: Text(
                                                    'Buy',
                                                    style: Get
                                                        .textTheme.titleMedium!
                                                        .copyWith(
                                                            color: Colors.white,
                                                            fontSize: 11),
                                                  ).tr(),
                                                  style: ButtonStyle(
                                                    padding:
                                                        WidgetStateProperty.all(
                                                            EdgeInsets.all(0)),
                                                    shape: WidgetStateProperty.all(
                                                        RoundedRectangleBorder(
                                                      side: BorderSide(
                                                          color: Colors.white),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              30.0),
                                                    )),
                                                  )),
                                            )
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              });
                    }),
                    Center(
                      child: SizedBox(
                        width: 40,
                        child: ListView.builder(
                            physics: NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: astromallController.astroProduct.length,
                            itemBuilder: (context, index) {
                              return astromallController
                                              .isMoreDataAvailableForProduct ==
                                          true &&
                                      !astromallController
                                          .isAllDataLoadedForProduct &&
                                      astromallController.astroProduct.length -
                                              1 ==
                                          index
                                  ? const CircularProgressIndicator()
                                  : const SizedBox();
                            }),
                      ),
                    ),
                    const SizedBox(
                      height: 40,
                    )
                  ],
                ),
              ),
      ),
    );
  }
}
