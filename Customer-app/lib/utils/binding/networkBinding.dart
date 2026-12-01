import 'package:astrodev_guru_customer/controllers/astrologerCategoryController.dart';
import 'package:astrodev_guru_customer/controllers/astrologer_assistant_controller.dart';
import 'package:astrodev_guru_customer/controllers/astrologyBlogController.dart';
import 'package:astrodev_guru_customer/controllers/astromallController.dart';
import 'package:astrodev_guru_customer/controllers/callController.dart';
import 'package:astrodev_guru_customer/controllers/IntakeController.dart';
import 'package:astrodev_guru_customer/controllers/chatController.dart';
import 'package:astrodev_guru_customer/controllers/customer_support_controller.dart';
import 'package:astrodev_guru_customer/controllers/dailyHoroscopeController.dart';
import 'package:astrodev_guru_customer/controllers/dropDownController.dart';
import 'package:astrodev_guru_customer/controllers/filtterTabController.dart';
import 'package:astrodev_guru_customer/controllers/follow_astrologer_controller.dart';
import 'package:astrodev_guru_customer/controllers/freeServiceController.dart';
import 'package:astrodev_guru_customer/controllers/gift_controller.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/controllers/imageController.dart';
import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/controllers/kundliMatchingController.dart';
import 'package:astrodev_guru_customer/controllers/languageController.dart';
import 'package:astrodev_guru_customer/controllers/life_cycle_controller.dart';
import 'package:astrodev_guru_customer/controllers/liveAstrologerController.dart';
import 'package:astrodev_guru_customer/controllers/loginController.dart';
import 'package:astrodev_guru_customer/controllers/networkController.dart';
import 'package:astrodev_guru_customer/controllers/onboardController.dart';
import 'package:astrodev_guru_customer/controllers/reportController.dart';
import 'package:astrodev_guru_customer/controllers/reportTabFiltter.dart';
import 'package:astrodev_guru_customer/controllers/reviewController.dart';
import 'package:astrodev_guru_customer/controllers/search_controller.dart';
import 'package:astrodev_guru_customer/controllers/search_place_controller.dart';
import 'package:astrodev_guru_customer/controllers/settings_controller.dart';
import 'package:astrodev_guru_customer/controllers/skillController.dart';
import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/controllers/themeController.dart';
import 'package:astrodev_guru_customer/controllers/timer_controller.dart';
import 'package:astrodev_guru_customer/controllers/upcoming_controller.dart';
import 'package:astrodev_guru_customer/controllers/userProfileController.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/views/poojaBooking/controller/poojaController.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import '../../controllers/ChatTimerUpdate.dart';
import '../../controllers/advancedPanchangController.dart';
import '../../controllers/counsellorController.dart';
import '../../controllers/liveController.dart';
import '../../controllers/trackingchatController.dart';

class NetworkBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(BottomNavigationController());
    Get.put(PoojaController());

    Get.put(LiveController());
    Get.lazyPut<SplashController>(() => SplashController(), fenix: true);
    Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
    Get.lazyPut<ChatController>(() => ChatController(), fenix: true);
    Get.lazyPut<CallController>(() => CallController(), fenix: true);
    Get.lazyPut<UserProfileController>(() => UserProfileController(),
        fenix: true);
    Get.lazyPut<ReportController>(() => ReportController(), fenix: true);
    Get.lazyPut<DropDownController>(() => DropDownController(), fenix: true);
    Get.lazyPut<AstromallController>(() => AstromallController(), fenix: true);
    Get.lazyPut<WalletController>(() => WalletController(), fenix: true);
    Get.lazyPut<DailyHoroscopeController>(() => DailyHoroscopeController(),
        fenix: true);
    Get.lazyPut<KundliController>(() => KundliController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<AstrologerCategoryController>(
        () => AstrologerCategoryController(),
        fenix: true);
    Get.lazyPut<FreeServiceController>(() => FreeServiceController(),
        fenix: true);
    Get.lazyPut<KundliMatchingController>(() => KundliMatchingController(),
        fenix: true);
    Get.lazyPut<CounsellorController>(() => CounsellorController(),
        fenix: true);
    Get.lazyPut<NetworkController>(() => NetworkController(), fenix: true);
    Get.lazyPut<GiftController>(() => GiftController(), fenix: true);
    Get.lazyPut<SearchPlaceController>(() => SearchPlaceController(),
        fenix: true);
    Get.lazyPut<ImageControlller>(() => ImageControlller(), fenix: true);
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
    Get.lazyPut<FollowAstrologerController>(() => FollowAstrologerController(),
        fenix: true);
    Get.lazyPut<ReviewController>(() => ReviewController(), fenix: true);
    Get.lazyPut<SkillController>(() => SkillController(), fenix: true);
    Get.lazyPut<LanguageController>(() => LanguageController(), fenix: true);
    Get.lazyPut<HomeCheckController>(() => HomeCheckController(), fenix: true);
    Get.lazyPut<FiltterTabController>(() => FiltterTabController(),
        fenix: true);
    Get.lazyPut<TimerController>(() => TimerController(), fenix: true);
    Get.lazyPut<LiveAstrologerController>(() => LiveAstrologerController(),
        fenix: true);
    Get.lazyPut<PanchangController>(() => PanchangController(), fenix: true);
    Get.lazyPut<IntakeController>(() => IntakeController(), fenix: true);
    Get.lazyPut<ReportFilterTabController>(() => ReportFilterTabController(),
        fenix: true);
    Get.lazyPut<SearchControllerCustom>(() => SearchControllerCustom(),
        fenix: true);
    Get.lazyPut<HistoryController>(() => HistoryController(), fenix: true);
    Get.lazyPut<BlogController>(() => BlogController(), fenix: true);
    Get.lazyPut<CustomerSupportController>(() => CustomerSupportController(),
        fenix: true);
    Get.lazyPut<AstrologerAssistantController>(
        () => AstrologerAssistantController(),
        fenix: true);
    Get.lazyPut<UpcomingController>(() => UpcomingController(), fenix: true);
    Get.lazyPut<ThemeController>(() => ThemeController(), fenix: true);
    Get.lazyPut<ChatTimerController>(() => ChatTimerController(), fenix: true);
    Get.lazyPut<TrackingChatController>(() => TrackingChatController(),
        fenix: true);
    Get.lazyPut<OnBoardController>(() => OnBoardController(), fenix: true);
  }
}
