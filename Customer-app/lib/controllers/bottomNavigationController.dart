//flutter

// ignore_for_file: body_might_complete_normally_nullable

import 'dart:async';
import 'dart:developer';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/controllers/liveController.dart';
import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/model/astrologer_model.dart';
import 'package:astrodev_guru_customer/model/kundli_model.dart';
import 'package:astrodev_guru_customer/model/live_asrtrologer_model.dart';
import 'package:astrodev_guru_customer/utils/services/api_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../model/astrologer_availability_model.dart';
import '../utils/global.dart' as global;
import '../utils/images.dart';

class BottomNavigationController extends GetxController {
  int bottomNavIndex = 0.obs();
  int historyIndex = 0;
  final apiHelper = APIHelper();
  var astrologerList = <AstrologerModel>[];
  var topRatedAstrologerList = <AstrologerModel>[];
  var astrologercheckoutList = <AstrologerModel>[];
  var astrologerbyId = <AstrologerModel>[];
  List<AstrologerAvailibilityModel> astrologerAvailavility = [];
  final liveController = Get.put(LiveController());
  final splashController = Get.find<SplashController>();
  final scrollController = ScrollController();
  final callScrollController = ScrollController();
  final getReportscrollController = ScrollController();
  final GlobalKey<ScaffoldState> callScaffoldKey = GlobalKey<ScaffoldState>();
  int fetchRecord = 10;
  int startIndex = 0;
  String bottomText = "";
  String bottomTextChat = "";
  String bottomTextLive = "";
  String bottomTextCall = "";
  String bottomTextHist = "";
  bool isValueShow = false;
  bool isValueShowChat = false;
  bool isValueShowLive = false;
  bool isValueShowCall = false;
  bool isValueShowHist = false;
  bool isDataLoaded = false;
  bool isAllDataLoaded = false;
  bool isMoreDataAvailable = false;
  String? liveToken = "";
  String? liveChannel = "";
  String? astrologerName = "";
  bool? isFollow = false;
  List<RecordList> anotherLiveAstrologers = [];
  int selectedLiveAstroIndex = 0;
  bool isUserAlreadyInChatReq = false;
  bool isUserAlreadyInCallReq = false;
  String chatToken = "";
  dynamic charge;
  dynamic videoCallCharge;
  String astrologerProfile = "";
  bool applyFilter = false;
  int? astrologerId;
  final blockAstrologerController = TextEditingController();
  List<int>? skillFilterList;
  List<int>? languageFilter;
  List<String>? genderFilterList;
  int? categoryId;
  KundliModel? userModel;
  String? sortBy;
  String? sortingFilter = ''.obs();
  int? selectedCatId;
  bool isCallAstroDataLoadedOnce = false;
  bool isChatAstroDataLoadedOnce = false;

  @override
  void onInit() {
    _init();
    super.onInit();
  }

  PersistentTabController? persistentTabController;
  @override
  void onClose() {
    super.onClose();
  }

  void paginateTask() {
    scrollController.addListener(() async {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          !isAllDataLoaded) {
        isMoreDataAvailable = true;
        update();
        if (selectedCatId == null || selectedCatId! == 0) {
          await getAstrologerList(
              skills: skillFilterList,
              gender: genderFilterList,
              language: languageFilter,
              sortBy: sortingFilter,
              isLazyLoading: true);
        } else {
          await astroCat(
              skills: skillFilterList,
              gender: genderFilterList,
              language: languageFilter,
              sortBy: sortingFilter,
              id: selectedCatId!,
              isLazyLoading: true);
        }
      }
    });

    getReportscrollController.addListener(() async {
      if (getReportscrollController.position.pixels ==
              getReportscrollController.position.maxScrollExtent &&
          !isAllDataLoaded) {
        isMoreDataAvailable = true;
        update();
        await getAstrologerList(
            skills: skillFilterList,
            gender: genderFilterList,
            language: languageFilter,
            sortBy: sortingFilter,
            isLazyLoading: true);
      }
    });
  }

  setIndex(int index, int histIndexx) {
    int currentIndex = index;
    currentIndex = index;
    if (currentIndex == 1 || currentIndex == 3) {
      startIndex = 0;
      astrologerList.clear();
      isAllDataLoaded = false;
      print("on bottom ${astrologerList.length}");
      getAstrologerList(isLazyLoading: false, isShuffle: true);
    }
    if (currentIndex == 0) {
      getLiveAstrologerList();
    }

    setBottomIndex(currentIndex, histIndexx);
    currentIndex = 0;
  }

  Future<void> dialogForJoinInWaitList(
    context,
    String astrologerName,
    bool forChat,
    String status,
    String astroProfile,
  ) async {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: isDark ? darkCardColor : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            titlePadding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            contentPadding:
                const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 20),
            title: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Get.theme.primaryColor,
                  child: CachedNetworkImage(
                    height: 50,
                    width: 50,
                    fit: BoxFit.cover,
                    imageUrl: "${astroProfile}",
                    imageBuilder: (context, imageProvider) {
                      return CircleAvatar(
                        radius: 35,
                        backgroundColor: Get.theme.primaryColor,
                        backgroundImage: imageProvider,
                      );
                    },
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) {
                      return CircleAvatar(
                          radius: 35,
                          backgroundColor: Get.theme.primaryColor,
                          child: Image.asset(
                            Images.deafultUser,
                            fit: BoxFit.fill,
                            height: 50,
                          ));
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "$astrologerName",
                      style: Get.theme.textTheme.bodyMedium!.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black),
                    ).tr(),
                  ],
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  status.toString() == "Offline"
                      ? 'You can not talk to astrologer because astrologer is Currently Offline'
                      : (status.toString() == "Busy"
                          ? 'You can not talk to astrologer because astrologer is Currently Busy'
                          : "You can not talk to astrologer because astrologer is Currently in Break"),
                  style: Get.theme.textTheme.bodyMedium!.copyWith(
                    color: Colors.redAccent,
                    fontSize: 15.sp,
                  ),
                  textAlign: TextAlign.center,
                ).tr(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Get.theme.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.w),
                            ),
                          ),
                          child: const Text('OK').tr(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
  }

  Future<void> dialogForNotCreatingSession(BuildContext context) async {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            backgroundColor: isDark ? darkCardColor : lightCardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDark ? Colors.grey.shade800 : Colors.transparent,
                width: 1,
              ),
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Active Request Found",
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ).tr(),
                  const SizedBox(height: 10),
                  Text(
                    "Request is already found.You can't make 2 session at the same time",
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey.shade600,
                      fontSize: 14.sp,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ).tr(),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primarylightColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "OK",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ).tr(),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }

  Future<void> bindLiveAstroInfo(
      {String? token,
      String? astroName,
      String? astroProfile,
      int? astrologerId,
      String? chatToken,
      double? charge2,
      String? channelName2}) async {
    liveToken = token!;
    liveChannel = channelName2!;
    astrologerName = astroName!;
    astrologerProfile = astroProfile!;
    astrologerId = astrologerId;
    chatToken = chatToken;
    charge = charge2;
    anotherLiveAstrologers = listliveAstrologer!
        .where((element) => element.astrologerId != astrologerId)
        .toList();
    await liveController.getWaitList(channelName2);
    int index2 = liveController.waitList
        .indexWhere((element) => element.userId == global.currentUserId);
    if (index2 != -1) {
      liveController.isImInWaitList = true;
      liveController.update();
    } else {
      liveController.isImInWaitList = false;
      liveController.update();
    }
    liveController.isImInLive = true;
    liveController.isJoinAsChat = false;
    liveController.isLeaveCalled = false;
    liveController.update();
  }

  _init() async {
    paginateTask();
    log('pagination in Controller');
    FutureBuilder(
      future: getLiveAstrologerList(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox();
        } else if (snapshot.hasError) {
          debugPrint('Error: ${snapshot.error}');
          return Text('');
        } else {
          return SizedBox();
        }
      },
    );
    await setBottomIndex(bottomNavIndex, historyIndex);
    int index = listliveAstrologer!.length;
    if (global.currentUserId != null) {
      await splashController.getCurrentUserData();
    }
    if (index > 0) {
      liveToken = listliveAstrologer![0].token;
      liveChannel = listliveAstrologer![0].channelName;
      astrologerName = listliveAstrologer![0].name;
      astrologerProfile = listliveAstrologer![0].profileImage ?? "";
      astrologerId = listliveAstrologer![0].astrologerId;
      chatToken = listliveAstrologer![0].liveChatToken;
      charge = listliveAstrologer![0].charge;
      isFollow = listliveAstrologer![0].isFollow!;
      videoCallCharge = listliveAstrologer![0].videoCallRate;
      anotherLiveAstrologers = listliveAstrologer!
          .where((element) =>
              element.astrologerId != listliveAstrologer![0].astrologerId)
          .toList();
      update();
    }

    update();
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    log('FcmToken : - $fcmToken');
  }

  getFristLiveAstrologer(int index) {
    if (listliveAstrologer!.isNotEmpty) {
      if (index > 0) {
        liveToken = listliveAstrologer![0].token;
        liveChannel = listliveAstrologer![0].channelName;
        astrologerName = listliveAstrologer![0].name;
        astrologerProfile = listliveAstrologer![0].profileImage ?? "";
        astrologerId = listliveAstrologer![0].astrologerId;
        chatToken = listliveAstrologer![0].liveChatToken;
        charge = listliveAstrologer![0].charge;
        videoCallCharge = listliveAstrologer![0].videoCallRate;
        anotherLiveAstrologers = listliveAstrologer!
            .where((element) =>
                element.astrologerId != listliveAstrologer![0].astrologerId)
            .toList();
        update();
      }
    }
  }

  setBottomIndex(int index, int histIndex) async {
    log('tab bottom index 0 ${index}');
    try {
      bottomNavIndex = index;
      log('tab bottom index is ${bottomNavIndex}');
      update();

      if (histIndex != 0) {
        historyIndex = histIndex;
      }
      if (index == 2) {
        if (listliveAstrologer!.isNotEmpty) {
          anotherLiveAstrologers = listliveAstrologer!
              .where((element) =>
                  element.astrologerId !=
                  listliveAstrologer![index].astrologerId)
              .toList();
          update();
        }
      }

      update();
    } catch (e) {
      print("Exception- setBottomIndex():" + e.toString());
    }
  }

  bool isTopRatedAstrologerListLoading = false;
  getTopRatedAstrologerList() async {
    isTopRatedAstrologerListLoading = true;
    update();
    try {
      final result = await apiHelper.getAstrologer(
        startIndex: 0,
        fetchRecords: 10,
        showOnHome: true,
      );
      if (result.status == "200" && result.recordList.isNotEmpty) {
        final List<AstrologerModel> activeOnly = result.recordList
            .where((a) => (a as AstrologerModel).isActiveAstrologer)
            .toList();
        topRatedAstrologerList
          ..clear()
          ..addAll(activeOnly);
      } else {
        topRatedAstrologerList.clear();
      }
    } catch (e) {
      log('Exception- getTopRatedAstrologerList(): $e');
    } finally {
      isTopRatedAstrologerListLoading = false;
      update();
    }
  }

  bool isAstrologerlistloading = false;
  getAstrologerList({
    List<int>? skills,
    List<int>? language,
    List<String>? gender,
    String? sortBy,
    bool isLazyLoading = false,
    bool isShuffle = false,
    bool showOnHome = false,
  }) async {
    isAstrologerlistloading = true;
    update(); // Update UI first so shimmer starts
    log('shimmer start $isAstrologerlistloading and shuffling is $isShuffle');

    if (!isLazyLoading) {
      startIndex = 0;
      fetchRecord = 10;
      isMoreDataAvailable = true;
      astrologerList.clear();
      update();
    } else {
      fetchRecord += 10;
    }

    if (!isMoreDataAvailable) {
      isAstrologerlistloading = false;
      update();
      log('No more data available, stopping...');
      return;
    }
    log('Fetching astrologers from index: $startIndex, fetchRecord: $fetchRecord');
    // Run API call in background without blocking UI
    await apiHelper
        .getAstrologer(
      sortingKey: sortBy,
      skills: skills,
      language: language,
      gender: gender,
      startIndex: 0, // Always start from 0
      fetchRecords: fetchRecord, // Fetch more data each time
      isshuffling: isShuffle,
      showOnHome: showOnHome,
    )
        .then((result) {
      isAstrologerlistloading = false;
      update();
      log('shimmer stop $isAstrologerlistloading');

      if (result.status == "200") {
        if (result.recordList.isNotEmpty) {
          // The backend soft-disables astrologers (admin toggle) rather than
          // removing them from this response, so they must be filtered out
          // here for the admin's on/off switch to actually be reflected.
          final List<AstrologerModel> activeOnly = result.recordList
              .where((a) => (a as AstrologerModel).isActiveAstrologer)
              .toList();
          astrologerList.clear(); // Clear previous list
          astrologerList.addAll(activeOnly); // Add updated data
          log('Updated list: ${astrologerList.length}');

          if (global.totallistCount == astrologerList.length) {
            isMoreDataAvailable = false;
            isAllDataLoaded = true;
          } else {
            log('More data available...');
            isMoreDataAvailable = false;
            isAllDataLoaded = false;
          }
        } else {
          isMoreDataAvailable = false;
          isAllDataLoaded = true;
        }
        update();
      } else {
        log('Error fetching data.');
        isAstrologerlistloading = false;
        update();
      }
    }).catchError((error) {
      isAstrologerlistloading = false;
      update();
      log("Exception in getAstrologerList: $error");
    });
  }

  getAstrologerListforcheckout({
    List<int>? skills,
    List<int>? language,
    List<String>? gender,
    String? sortBy,
    bool isLazyLoading = false,
  }) async {
    try {
      isAstrologerlistloading = true;
      update();
      log('Fetching astrologers from index: $startIndex, fetchRecord: $fetchRecord');
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .getAstrologerlistforCheckout(
            sortingKey: sortBy,
            skills: skills,
            language: language,
            gender: gender,
          )
              .then((result) {
            isAstrologerlistloading = false;
            update();

            if (result.status == "200") {
              if (result.recordList.isNotEmpty) {
                astrologercheckoutList.clear(); // Clear previous list
                astrologercheckoutList.addAll(
                    (result.recordList as List<AstrologerModel>)
                        .where((a) => a.isActiveAstrologer)); // Add updated data
                log('astrologer checkout List ${astrologercheckoutList.length}');
              }
              update();
            } else {
              isAstrologerlistloading = false;
              update();
            }
          });
        }
      });
    } catch (e) {
      isAstrologerlistloading = false;
      update();

      log("Exception in astrologercheckoutList: $e");
    }
  }

  Future<dynamic> checkAlreadyInReq(int astrologerId) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .checkUserAlreadyInChatReq(astorlogerId: astrologerId)
              .then((result) {
            if (result.status == "200") {
              isUserAlreadyInChatReq = result.recordList;
              update();
            } else {
              global.showToast(
                message: '',
                textColor: global.textColor,
                bgColor: global.toastBackGoundColor,
              );
            }
          });
        }
      });
    } catch (e) {
      print("Exception in getAstrologerList :-" + e.toString());
    }
  }

  Future<dynamic> checkAlreadyInReqForCall(int astrologerId) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .checkUserAlreadyInCallReq(astorlogerId: astrologerId)
              .then((result) {
            if (result.status == "200") {
              isUserAlreadyInCallReq = result.recordList;
              update();
            } else {
              global.showToast(
                message: '',
                textColor: global.textColor,
                bgColor: global.toastBackGoundColor,
              );
            }
          });
        }
      });
    } catch (e) {
      print("Exception in getAstrologerList :-" + e.toString());
    }
  }

  Future<String?> getTokenFromChannelName(String channelName) async {
    try {
      String token = "";
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .getTokenFromChannel(channelName: channelName)
              .then((result) {
            if (result.status == "200") {
              token = result.recordList;
              update();
            } else {
              token = "";
            }
          });
        }
      });
      return token;
    } catch (e) {
      print("Exception in getAstrologerList :-" + e.toString());
    }
  }

  astroCat(
      {int? id,
      List<int>? skills,
      List<int>? language,
      List<String>? gender,
      String? sortBy,
      bool isLazyLoading = false}) async {
    try {
      startIndex = 0;
      if (astrologerList.isNotEmpty) {
        startIndex = astrologerList.length;
      }
      if (!isLazyLoading) {
        isDataLoaded = false;
      }
      await apiHelper
          .getAstrologer(
              sortingKey: sortBy,
              skills: skills,
              language: language,
              gender: gender,
              catId: id,
              startIndex: startIndex,
              fetchRecords: fetchRecord)
          .then((result) {
        if (result.status == "200") {
          astrologerList.addAll((result.recordList as List<AstrologerModel>)
              .where((a) => a.isActiveAstrologer));
          print('cat astrologer length :- ${astrologerList.length}');
          if (result.recordList.length == 0) {
            isMoreDataAvailable = false;
            isAllDataLoaded = true;
          }
          if (result.recordList.length < 30) {
            isMoreDataAvailable = false;
            isAllDataLoaded = true;
          }

          update();
        } else {
          global.showToast(
            message: 'Failed to get Category',
            textColor: global.textColor,
            bgColor: global.toastBackGoundColor,
          );
        }
      });
    } catch (e) {
      print('Exception in getAstrocat():' + e.toString());
    }
  }

  bool isastrologerLive = false;
  List<RecordList>? listliveAstrologer = [];
  LiveAstrologerModel? liveAstrologerModel;

  getLiveAstrologerList() async {
    isastrologerLive = true;
    update();
    try {
      await apiHelper.getLiveAstrologer().then((result) {
        isastrologerLive = false;
        update();
        if (result?.status.toString() == "200") {
          listliveAstrologer = result!.recordList;
          liveAstrologerModel = result;

          update();
        } else {
          log('Failed to get Live Astrologer');
        }
        update();
      });
    } catch (e) {
      print("Exception in  getLiveAstrologerList1:-" + e.toString());
    }
  }

  getAstrologerAvailibility(int astrologerId) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper.getAvailability(astrologerId).then((result) {
            if (result.status == "200") {
              astrologerAvailavility = result.recordList;
              update();
            } else {
              global.showToast(
                message: 'Failed to get Astrologer available time',
                textColor: global.textColor,
                bgColor: global.toastBackGoundColor,
              );
            }
            update();
          });
        }
      });
      return listliveAstrologer;
    } catch (e) {
      print("Exception in  getLiveAstrologerList:-" + e.toString());
    }
  }

  Future<dynamic> getAstrologerbyId(int astrologerId) async {
    try {
      await apiHelper
          .getAstrologerById(astrologerId, global.currentUserId)
          .then((result) {
        if (result.status == "200") {
          astrologerbyId = result.recordList;
          print("astrologer id");
          print("${astrologerbyId[0].id}");
          print("${astrologerbyId[0].fcmToken}");
          // homeController.getAstroStory();
          update();
        } else {
          global.showToast(
            message: 'Fail to get profile',
            textColor: global.textColor,
            bgColor: global.toastBackGoundColor,
          );
        }
      });
    } catch (e) {
      print("Exception in getAstrologerbyId :-" + e.toString());
    }
  }

  Future<dynamic> astrologerReportAndBlock(int astrologerId) async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          await apiHelper
              .reportAndBlockAstrologer(
                  astrologerId, blockAstrologerController.text)
              .then((result) async {
            if (result.status == "200") {
              global.showToast(
                message: 'Astrologer Block Successfully',
                textColor: global.textColor,
                bgColor: global.toastBackGoundColor,
              );
              await getAstrologerbyId(astrologerId);
            } else {
              global.showToast(
                message: 'Fail block astrologer',
                textColor: global.textColor,
                bgColor: global.toastBackGoundColor,
              );
            }
          });
        }
      });
    } catch (e) {
      print("Exception in getAstrologerbyId :-" + e.toString());
    }
  }
}
