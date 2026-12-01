import 'package:astrodev_guru_customer/views/kudali/kundliDetailsScreen.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../controllers/kundliController.dart';
import 'GetKundliscreens/DashaScreen.dart';
import 'GetKundliscreens/DoshaScreen.dart';
import 'GetKundliscreens/KpScreen.dart';
import 'GetKundliscreens/astavargaTablescreen.dart';
import 'GetKundliscreens/kundlichartscreen.dart';
import 'GetKundliscreens/planetReportscreen.dart';
import 'GetKundliscreens/reportScreen.dart';
import 'basicdetailwidget.dart';

class GetKundliDetailScreen extends StatefulWidget {
  final int? userid;
  final String? pdflink;
  const GetKundliDetailScreen(
      {super.key, required this.userid, required this.pdflink});

  @override
  State<GetKundliDetailScreen> createState() => _GetKundliDetailScreenState();
}

class _GetKundliDetailScreenState extends State<GetKundliDetailScreen>
    with AutomaticKeepAliveClientMixin<GetKundliDetailScreen> {
  @override
  bool get wantKeepAlive => true;
  int currentIndex = 0;
  final kundlicontroller = Get.find<KundliController>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool hasPdfLink =
        widget.pdflink != null && widget.pdflink!.isNotEmpty;

    print("hasPdfLink $hasPdfLink");

    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Kundli Details',
                  style: TextStyle(color: isDark ? Colors.white : Colors.black))
              .tr(),
          actions: [
            InkWell(
              borderRadius: BorderRadius.circular(30.w),
              onTap: () {
                if (!hasPdfLink) {
                  Fluttertoast.showToast(
                      msg: tr(
                          'Kundli PDF is not available right now. Please try again later.'));
                  return;
                }
                Get.to(() => KundliDetailsScreen(
                      pdfLink: widget.pdflink!,
                    ));
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.w),
                decoration: BoxDecoration(
                    color: isDark ? darkCardColor : Colors.white,
                    borderRadius: BorderRadius.circular(30.w),
                    border: Border.all(
                        color: hasPdfLink
                            ? (isDark ? darkBorderColor : Colors.black)
                            : Colors.grey)),
                margin: EdgeInsets.all(1.w),
                child: Text('PDF',
                    style: Theme.of(context).primaryTextTheme.titleSmall!.copyWith(
                          color: hasPdfLink
                              ? (isDark ? Colors.white : Colors.black)
                              : Colors.grey,
                        )),
              ),
            ),
            SizedBox(width: 3.w),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(6.h),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 5.h,
                    decoration: BoxDecoration(
                        border: Border(
                            top: BorderSide(
                      color:
                          isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                    ))),
                    child: TabBar(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                      tabAlignment: TabAlignment.start,
                      dividerColor: Colors.transparent,
                      isScrollable: true,
                      indicator: BoxDecoration(
                          color: isDark
                              ? primarylightColor.withValues(alpha: 0.2)
                              : Get.theme.primaryColor,
                          borderRadius: BorderRadius.circular(30.w)),
                      labelColor: isDark ? primarylightColor : Colors.white,
                      unselectedLabelColor:
                          isDark ? Colors.white54 : Colors.grey.shade600,
                      labelStyle:
                          Get.theme.primaryTextTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle:
                          Get.theme.primaryTextTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 1),
                      indicatorPadding:
                          EdgeInsets.symmetric(horizontal: 0.w, vertical: 4),
                      tabs: [
                        Tab(text: tr('Basic Details')),
                        Tab(text: tr('Charts')),
                        Tab(text: tr('KP')),
                        Tab(text: tr('Ashtakvarga')),
                        Tab(text: tr('Report')),
                        Tab(text: tr('Planet Report')),
                        Tab(text: tr('Dasha')),
                        Tab(text: tr('Dosha')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            BasicDetailsWidget(basicDetails: kundlicontroller.basicDeatilmodel),
            KundliChartScreen(
                userid: widget.userid,
                planetDetails:
                    kundlicontroller.basicDeatilmodel?.planetDetails),
            KpScreen(
                userid: widget.userid,
                planetDetails:
                    kundlicontroller.basicDeatilmodel?.planetDetails),
            AshtakvargaTable(userid: widget.userid),
            ReportScreen(userid: widget.userid),
            PlanetReportScreen(userid: widget.userid),
            DashaScreen(userid: widget.userid),
            DoshaScreen(userid: widget.userid),
          ],
        ),
      ),
    );
  }
}
