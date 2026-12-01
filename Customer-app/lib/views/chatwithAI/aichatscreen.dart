// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:developer';
import 'package:astrodev_guru_customer/views/bottomNavigationBarScreen.dart';
import 'package:astrodev_guru_customer/views/chat/endDialog.dart';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../controllers/history_controller.dart';
import '../../controllers/splashController.dart';
import '../../controllers/walletController.dart';
import '../../utils/AppColors.dart';
import '../../utils/images.dart';
import '../../widget/wordByWordText.dart';
import '../addMoneyToWallet.dart';
import '../profile/editUserProfileScreen.dart';
import 'controllers/aiChatController.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class AiChatScreen extends StatefulWidget {
  final String? name;
  final String? imagepath;
  final int? id;
  final bool isfromCosmic;
  final String systemMessage;
  final int? freeDurationSeconds;

  /// Cap (in seconds) for a paid session picked in the duration dialog.
  /// Unlike [freeDurationSeconds] this does not skip the balance check —
  /// it just ends the chat automatically once the selected time is up.
  final int? paidDurationSeconds;
  AiChatScreen(
      {super.key,
      required this.name,
      this.isfromCosmic = false,
      this.systemMessage = "",
      this.freeDurationSeconds,
      this.paidDurationSeconds,
      required this.imagepath,
      required this.id});

  @override
  _AiChatScreenState createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  // Reuses the single AiChatController registered at app start (main.dart).
  // Re-"put"-ing a fresh instance here used to silently replace that
  // singleton — and any other screen (Home, the astrologer chat tab) doing
  // the same while this chat was open would wipe the in-progress
  // conversation out from under it, since GetBuilder always resolves to
  // whichever instance is currently registered.
  final aicontroller = Get.find<AiChatController>();
  final historyController = Get.put(HistoryController());
  final walletController = Get.find<WalletController>();
  final splashController = Get.find<SplashController>();
  Timer? _freeTimeWatcher;
  bool _freeTimeExpiredShown = false;
  bool _chatLockedShown = false;

  @override
  void dispose() {
    _freeTimeWatcher?.cancel();
    aicontroller.secTimer!.cancel();
    aicontroller.messageList.clear();
    aicontroller.update();
    FocusScope.of(context).unfocus();
    super.dispose();
  }

  @override
  void initState() {
    aicontroller.resetForNewSession();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      aicontroller.startTimer();
      aicontroller.update();
    });
    _initSystemMessage();
    _watchFreeDuration();
    super.initState();
  }

  void _watchFreeDuration() {
    final int? cap = widget.freeDurationSeconds ?? widget.paidDurationSeconds;
    if (cap == null) return;
    _freeTimeWatcher = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (!_freeTimeExpiredShown && aicontroller.totalSeconds >= cap) {
        _freeTimeExpiredShown = true;
        timer.cancel();
        // Freeze the running/billing timer while the user decides instead
        // of letting it keep counting behind the dialog.
        aicontroller.secTimer?.cancel();
        _checkBalanceAndShowTimeUpDialog();
      }
    });
  }

  /// The free/selected duration ran out — ask the backend for the real
  /// wallet status instead of assuming the user needs to add balance, so
  /// someone who still has balance is offered to keep chatting (billed
  /// per minute from here) rather than being told to top up. The same
  /// `/check-user-balance-api` 400 is also returned when the profile is
  /// incomplete (nothing to do with balance), so that case gets its own
  /// "complete your profile" prompt instead of "Add Balance".
  Future<void> _checkBalanceAndShowTimeUpDialog() async {
    global.showOnlyLoaderDialog(context);
    await aicontroller.getcharge();
    global.hideLoader();
    if (!aicontroller.islowBalance) {
      _showContinueChatDialog();
      return;
    }
    final bool isProfileIncomplete = aicontroller.aichatcharge?.message ==
            tr('Please update your profile.') ||
        aicontroller.aichatcharge?.message == 'Please update your profile.';
    if (isProfileIncomplete) {
      _showProfileIncompleteDialog();
    } else {
      _showFreeTimeExpiredDialog();
    }
  }

  /// Shown when the backend's low-balance check actually failed because the
  /// profile is incomplete, not because the wallet is short — sends the
  /// user to complete their profile instead of telling them to add balance.
  void _showProfileIncompleteDialog() {
    final bool isFree = widget.freeDurationSeconds != null;
    Get.dialog(
      barrierDismissible: false,
      CupertinoAlertDialog(
        title: Text(isFree
                ? 'Your free chat time is over'
                : 'Your selected chat duration is over')
            .tr(),
        content: Text(
                'Please complete your profile to continue chatting, or end the chat.')
            .tr(),
        actions: [
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              bool isLogin = await global.isLogin();
              global.showOnlyLoaderDialog(context);
              await global.splashController.getCurrentUserData();
              global.hideLoader();
              if (isLogin) {
                Get.to(() => EditUserProfile());
              }
            },
            child: Text('Update Profile', style: TextStyle(color: Colors.blue))
                .tr(),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              aicontroller.secTimer?.cancel();
              await aicontroller.endAIChatTime(
                  aicontroller.totalSeconds, widget.id);
              await historyController.getAiChatHistory(
                  global.currentUserId!, false);
              historyController.update();
              Get.back();
            },
            child: Text('End Chat', style: TextStyle(color: Colors.red)).tr(),
          ),
        ],
      ),
    );
  }

  void _showFreeTimeExpiredDialog() {
    final bool isFree = widget.freeDurationSeconds != null;
    Get.dialog(
      barrierDismissible: false,
      CupertinoAlertDialog(
        title: Text(isFree
                ? 'Your free chat time is over'
                : 'Your selected chat duration is over')
            .tr(),
        content: Text('Add balance to continue chatting, or end the chat.')
            .tr(),
        actions: [
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              bool isLogin = await global.isLogin();
              global.showOnlyLoaderDialog(context);
              await global.splashController.getCurrentUserData();
              await walletController.getAmount();
              walletController.update();
              splashController.update();
              global.hideLoader();
              if (isLogin) {
                Get.to(() => AddmoneyToWallet());
              }
            },
            child: Text('Add Balance', style: TextStyle(color: Colors.blue))
                .tr(),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              aicontroller.secTimer?.cancel();
              await aicontroller.endAIChatTime(
                  aicontroller.totalSeconds, widget.id);
              await historyController.getAiChatHistory(
                  global.currentUserId!, false);
              historyController.update();
              Get.back();
            },
            child: Text('End Chat', style: TextStyle(color: Colors.red)).tr(),
          ),
        ],
      ),
    );
  }

  /// Shown instead of [_showFreeTimeExpiredDialog] when the backend confirms
  /// the wallet still has balance — tells the user the chat will keep going
  /// and be billed per minute, rather than wrongly asking them to add money.
  void _showContinueChatDialog() {
    final bool isFree = widget.freeDurationSeconds != null;
    Get.dialog(
      barrierDismissible: false,
      CupertinoAlertDialog(
        title: Text(isFree
                ? 'Your free chat time is over'
                : 'Your selected chat duration is over')
            .tr(),
        content: Text(
                'Your chat will continue now and your balance will be deducted for the time used.')
            .tr(),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Get.back();
              aicontroller.resumeTimer();
            },
            child: Text('Continue Chat', style: TextStyle(color: Colors.blue))
                .tr(),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              aicontroller.secTimer?.cancel();
              await aicontroller.endAIChatTime(
                  aicontroller.totalSeconds, widget.id);
              await historyController.getAiChatHistory(
                  global.currentUserId!, false);
              historyController.update();
              Get.back();
            },
            child: Text('End Chat', style: TextStyle(color: Colors.red)).tr(),
          ),
        ],
      ),
    );
  }

  void _showChatLockedDialog() {
    _chatLockedShown = true;
    // Balance ran out mid-chat (backend-confirmed) — stop billing time
    // while the user decides instead of letting it run behind the dialog.
    aicontroller.secTimer?.cancel();
    Get.dialog(
      barrierDismissible: false,
      CupertinoAlertDialog(
        title: Text('Chat ended').tr(),
        content:
            Text('Add balance to continue chatting, or end the chat.').tr(),
        actions: [
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              bool isLogin = await global.isLogin();
              global.showOnlyLoaderDialog(context);
              await global.splashController.getCurrentUserData();
              await walletController.getAmount();
              walletController.update();
              splashController.update();
              global.hideLoader();
              if (isLogin) {
                Get.to(() => AddmoneyToWallet());
              }
            },
            child: Text('Add Balance', style: TextStyle(color: Colors.blue))
                .tr(),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              Get.back();
              aicontroller.secTimer!.cancel();
              await aicontroller.endAIChatTime(
                  aicontroller.totalSeconds, widget.id);
              await historyController.getAiChatHistory(
                  global.currentUserId!, false);
              historyController.update();
              Get.back();
            },
            child: Text('End Chat', style: TextStyle(color: Colors.red)).tr(),
          ),
        ],
      ),
    );
  }

  _initSystemMessage() {
    if (widget.isfromCosmic) {
      aicontroller.addMessages(widget.systemMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: WillPopScope(
        onWillPop: () async {
          if (aicontroller.totalSeconds <= 60) {
            Get.dialog(
              EndDialog(),
            );
          } else {
            Get.dialog(
              barrierDismissible: false,
              chat_exitdialog(context),
            );
          }
          return false;
        },
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            leading: Row(
              children: [
                SizedBox(
                  width: 2.w,
                ),
                CachedNetworkImage(
                  fit: BoxFit.cover,
                  imageUrl: global.buildImageUrl('${widget.imagepath}'),
                  imageBuilder: (context, imageProvider) => CircleAvatar(
                    radius: 2.3.h,
                    backgroundImage: imageProvider,
                  ),
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Image.asset(
                    Images.deafultUser,
                    height: 2.5.h,
                    width: 2.5.h,
                  ),
                ),
              ],
            ),
            title: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    widget.name == null || widget.name == ''
                        ? tr('Chat With AI Astrologer')
                        : '${widget.name}',
                    style: Get.theme.primaryTextTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    )),
                GetBuilder<AiChatController>(builder: (aicontroller) {
                  return Text(
                    aicontroller.formatTime(aicontroller.totalSeconds),
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }),
              ],
            ),
            actions: [
              InkWell(
                onTap: () async {
                  bool isLogin = await global.isLogin();
                  global.showOnlyLoaderDialog(context);
                  await global.splashController.getCurrentUserData();
                  await walletController.getAmount();
                  walletController.update();
                  splashController.update();
                  global.hideLoader();
                  if (isLogin) {
                    Get.to(() => AddmoneyToWallet());
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white),
                  ),
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(2.w, 1.w, 2.w, 1.w),
                    child: Row(
                      children: [
                        Text(
                            '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ',
                            style: TextStyle(
                                fontSize: 15.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                        Text(
                          splashController.currentUser == null
                              ? "00"
                              : "${splashController.currentUser!.walletAmount ?? "00"}",
                          style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 12, right: 10),
                child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.all(0),
                    ),
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      if (aicontroller.totalSeconds <= 60) {
                        Get.dialog(
                          EndDialog(),
                        );
                      } else {
                        Get.dialog(
                          barrierDismissible: false,
                          CupertinoAlertDialog(
                            title: Text(
                              "Are you sure you want to end chat?",
                              style: Get.textTheme.titleMedium,
                            ).tr(),
                            actions: [
                              CupertinoDialogAction(
                                onPressed: () async {
                                  Get.back();
                                  aicontroller.secTimer!.cancel();
                                  await aicontroller.endAIChatTime(
                                      aicontroller.totalSeconds, widget.id);
                                  await historyController.getAiChatHistory(
                                      global.currentUserId!, false);
                                  historyController.update();

                                  Get.back();
                                },
                                child: Text('Exit',
                                        style: TextStyle(color: Colors.blue))
                                    .tr(),
                              ),
                              CupertinoDialogAction(
                                onPressed: () {
                                  Get.back();
                                },
                                child: Text('No',
                                        style: TextStyle(color: Colors.blue))
                                    .tr(),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    child: Text(
                      'Exit',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    )),
              ),
              CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: Icon(Icons.flag, color: Colors.red),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled:
                          true, // allows full height & keyboard push
                      builder: (context) {
                        TextEditingController messageController =
                            TextEditingController();

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context)
                                .viewInsets
                                .bottom, // adjust for keyboard
                          ),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    title: Text("Offensive content"),
                                    onTap: () =>
                                        submitReport("Offensive content"),
                                  ),
                                  ListTile(
                                    title: Text("Spam or misleading"),
                                    onTap: () =>
                                        submitReport("Spam or misleading"),
                                  ),
                                  ListTile(
                                    title: Text("Harassment or bullying"),
                                    onTap: () =>
                                        submitReport("Harassment or bullying"),
                                  ),
                                  Divider(),
                                  TextField(
                                    controller: messageController,
                                    decoration: InputDecoration(
                                      labelText: "Other (please describe)",
                                      border: OutlineInputBorder(),
                                    ),
                                    maxLines: 3,
                                  ),
                                  SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (messageController.text
                                          .trim()
                                          .isNotEmpty) {
                                        submitReport(
                                            "Other: ${messageController.text.trim()}");
                                        Navigator.pop(context);
                                      }
                                    },
                                    child: Text("Submit"),
                                  ),
                                  SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              )
            ],
          ),
          body: GetBuilder<AiChatController>(builder: (aicontroller) {
            if (aicontroller.chatLocked && !_chatLockedShown) {
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _showChatLockedDialog());
            }
            return Column(
              children: [
                aicontroller.messageList.isEmpty
                    ? Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/Ai_chat_icons.gif',
                                height: 15.h,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'AstroDev Guru \nYour Personalized AI Astrology Expert...',
                                style: Get.theme.primaryTextTheme.titleSmall!
                                    .copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black.withOpacity(0.5),
                                ),
                                textAlign: TextAlign.center,
                              ).tr()
                            ],
                          ),
                        ),
                      )
                    : Expanded(
                        child: ListView(
                          reverse: true,
                          children:
                              aicontroller.messageList.reversed.map((message) {
                            // Check if the message is the last one in the list (latest message)
                            bool isLastMessage =
                                message == aicontroller.messageList.last;

                            return Align(
                              alignment: message.isFromUser
                                  ? Alignment.topRight
                                  : Alignment.topLeft,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 5.0, horizontal: 8.0),
                                child: Container(
                                  margin: message.isFromUser
                                      ? EdgeInsets.only(left: 10.w)
                                      : EdgeInsets.only(right: 10.w),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    // Get.theme.primaryColor is pure black in
                                    // dark mode (see nativeTheme.dart), which
                                    // made the user's own messages render as
                                    // black text on a black bubble on a black
                                    // background — invisible, not "missing".
                                    // Use the fixed brand accent instead so
                                    // it reliably contrasts in both themes.
                                    color: message.isFromUser
                                        ? primarylightColor
                                        : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: message.isFromUser
                                      ? Text(
                                          message.text,
                                          style: const TextStyle(
                                              color: Colors.white),
                                        )
                                      : isLastMessage
                                          ? WordByWordText(
                                              text: message.text,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 16.sp,
                                              ),
                                            )
                                          : Text(
                                              message.text,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 16.sp,
                                              ),
                                            ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: aicontroller.isTyping
                        ? SpinKitThreeBounce(
                            color: Get.theme.primaryColor,
                            size: 18,
                          )
                        : SizedBox()),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: aicontroller.messageController,
                          enabled: !aicontroller.chatLocked,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: aicontroller.chatLocked
                                ? tr('Add balance to continue chatting')
                                : tr('Chat With AI Astrologers...'),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide:
                                  BorderSide(color: Get.theme.primaryColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide:
                                  BorderSide(color: Get.theme.primaryColor),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: Get.theme.primaryColor,
                        child: IconButton(
                            icon: const Icon(Icons.send),
                            color: Colors.white,
                            onPressed: aicontroller.chatLocked
                                ? null
                                : () {
                              log('Not in Message list');
                              if (aicontroller
                                  .messageController.text.isNotEmpty) {
                                log('Got Down To Message...');
                                aicontroller.addMessages(
                                    aicontroller.messageController.text);
                                log('Gone Below Down');
                                aicontroller.messageController.text = '';
                                FocusScope.of(context).unfocus();
                              } else {
                                Fluttertoast.showToast(
                                    msg: 'Please Enter a Message');
                              }
                            }),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  CupertinoAlertDialog chat_exitdialog(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(
        "Are you sure you want to end chat?",
        style: Get.textTheme.titleMedium,
      ).tr(),
      actions: [
        CupertinoDialogAction(
          onPressed: () async {
            Get.back();
            global.showOnlyLoaderDialog(context);
            aicontroller.secTimer!.cancel();
            await aicontroller.endAIChatTime(
                aicontroller.totalSeconds, widget.id);
            await historyController.getAiChatHistory(
                global.currentUserId!, false);
            global.hideLoader();
            aicontroller.messageList.clear();
            Get.find<BottomNavigationController>().setIndex(0, 0);
            Get.to(() => BottomNavigationBarScreen(
                  index: 0,
                ));
          },
          child: Text('Exit', style: TextStyle(color: Colors.blue)).tr(),
        ),
        CupertinoDialogAction(
          onPressed: () {
            Get.back();
          },
          child: Text('No', style: TextStyle(color: Colors.blue)).tr(),
        ),
      ],
    );
  }

  void submitReport(String reason) {
    Get.back();
    // send to backend or Firebase
    Fluttertoast.showToast(
        msg: "We’ve received your report. Our team will review it shortly.");
  }
}
