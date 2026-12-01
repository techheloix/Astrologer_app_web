// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/constants/appConstant.dart';
import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/addMoneyToWallet.dart';
import 'package:astrodev_guru_customer/views/chatwithAI/aiAstrologerChatFlow.dart';
import 'package:astrodev_guru_customer/views/chatwithAI/aiAstrologerListScreen.dart';
import 'package:astrodev_guru_customer/views/chatwithAI/aichatscreen.dart';
import 'package:astrodev_guru_customer/views/chatwithAI/controllers/aiChatController.dart';
import 'package:astrodev_guru_customer/views/chatwithAI/models/aiAstrologerModel.dart';
import 'package:astrodev_guru_customer/views/multiDesignLayout/home_widget/rippleAnimation.dart';
import 'package:astrodev_guru_customer/views/multiDesignLayout/home_widget/title_header_widgets.dart';
import 'package:astrodev_guru_customer/views/profile/editUserProfileScreen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

final aicontroller = Get.find<AiChatController>();
final splashController = Get.find<SplashController>();
final walletController = Get.find<WalletController>();

class CosmicAIIntelligence extends StatelessWidget {
  CosmicAIIntelligence({super.key});
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.only(top: 4.w),
      padding: EdgeInsets.fromLTRB(4.w, 4.w, 4.w, 2.w),
      color: isDark ? darkCardColor : const Color(0xFFE1F7FF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 30.w, child: RippleAnimation()),
          HeaderTitle(title: 'AstroDev AI'),
          Text("Your Personalized Vedic AI",
                  style: Get.theme.textTheme.bodyMedium!.copyWith(
                      color: isDark ? Colors.grey : Colors.black,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400))
              .tr(),
          SizedBox(height: 20),
          AnimatedHintTextField(
              onTap: () {
                startAiChat(
                    context: context,
                    systemMessage:
                        RandomStringPicker(myStrings).getRandomString());
              },
              controller: aicontroller.messageController),
          SizedBox(height: 10),
          CosmicQuestionCard(
            text: 'Browse AI Astrologers',
            onTap: () async {
              if (await global.isLogin()) {
                Get.to(() => const AiAstrologerListScreen());
              }
            },
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text("Suggested Questions",
                style: Get.theme.textTheme.bodyMedium!.copyWith(
                    color: isDark ? Colors.grey : Colors.black,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400)),
          ),
          CosmicQuestionCard(
              text: AppConstants.COSMICAI_MSG1,
              onTap: () {
                startAiChat(
                    context: context,
                    systemMessage: AppConstants.COSMICAI_MSG1);
              }),
          CosmicQuestionCard(
            text: AppConstants.COSMICAI_MSG2,
            onTap: () {
              startAiChat(
                  context: context, systemMessage: AppConstants.COSMICAI_MSG2);
            },
          ),
          CosmicQuestionCard(
            text: AppConstants.COSMICAI_MSG3,
            onTap: () {
              startAiChat(
                  context: context, systemMessage: AppConstants.COSMICAI_MSG3);
            },
          ),
        ],
      ),
    );
  }
}

class CosmicQuestionCard extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const CosmicQuestionCard({
    Key? key,
    required this.text,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0D3128),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(CupertinoIcons.bolt, color: Colors.yellowAccent, size: 25),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Get.theme.textTheme.bodyMedium!.copyWith(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(CupertinoIcons.forward, color: Colors.yellowAccent, size: 25),
          ],
        ),
      ),
    );
  }
}

/// Shows the website's "Select Time You want to chat" picker (10/20/30 min)
/// after tapping "Get Instant Guidance", then starts the chat directly on
/// "Start Chat" — same as astrodev.guru's intake form. There is no separate
/// "free slot" tracked on the device: every start is verified live against
/// the backend balance/eligibility check, so a chat already used on the
/// website is correctly reflected here too.
Future<void> showChatDurationDialog(BuildContext context) async {
  final bool isUserLoggedIn = await global.isLogin();
  if (!isUserLoggedIn) {
    // global.isLogin() already navigates to LoginScreen when false.
    return;
  }

  if (await _offerFreeChatIfEligible(context)) return;

  final bool isDark = Theme.of(context).brightness == Brightness.dark;
  const List<int> durations = [10, 20, 30];
  int selectedMinutes = durations.first;

  await Get.dialog(
    StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: isDark ? darkCardColor : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.only(top: 20, left: 20, right: 20),
        contentPadding:
            const EdgeInsets.only(top: 10, left: 16, right: 16, bottom: 16),
        title: Text(
          'Select Time You want to chat',
          textAlign: TextAlign.center,
          style: Get.textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 17.sp,
            color: isDark ? Colors.white : Colors.black,
          ),
        ).tr(),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: durations.map((minutes) {
                final bool selected = minutes == selectedMinutes;
                return GestureDetector(
                  onTap: () => setState(() => selectedMinutes = minutes),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? primarylightColor : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? primarylightColor
                            : (isDark
                                ? Colors.grey.shade700
                                : Colors.grey.shade300),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$minutes mins',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : (isDark ? Colors.white : Colors.black),
                      ),
                    ).tr(),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () async {
                  Get.back();
                  await startMasterAstrologerChat(
                      durationMinutes: selectedMinutes);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primarylightColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.w),
                  ),
                ),
                child: Text(
                  'Start Chat',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ).tr(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Routes "Get Instant Guidance" through the same `/ai-chat-button` +
/// `/ai-chat-session/start` flow as "Browse AI Astrologers", instead of the
/// legacy `ask-master` pipeline — the Master Astrologer (backend id 40,
/// type "master") lives in the same `aiastrologers` table and is fully
/// supported by that newer flow, so this is what makes the website's
/// "Continue Previous Chat / Start New Chat" prompt show up here too.
Future<void> startMasterAstrologerChat({
  required int durationMinutes,
}) async {
  final bool isUserLoggedIn = await global.isLogin();
  if (!isUserLoggedIn) return;

  global.showOnlyLoaderDialog(Get.context);
  await aicontroller.getAIChatAstrologerId();
  global.hideLoader();

  final record = aicontroller.aiAstrologerId?.recordList;
  if (record == null) {
    global.showToast(
      message: 'Failed to Get AI chat Response',
      textColor: global.textColor,
      bgColor: global.toastBackGoundColor,
    );
    return;
  }

  final astrologer = AiAstrologer(
    id: record.id ?? 0,
    name: record.name ?? 'Master Astrologer',
    displayName: record.name ?? 'Master Astrologer',
    image: record.image,
    about: '${record.about ?? ''}',
    chatCharge: double.tryParse('${record.chatCharge ?? 0}') ?? 0,
    chatChargeUsd: double.tryParse('${record.chatChargeUsd ?? 0}') ?? 0,
    experience: record.experience,
  );

  await startAiAstrologerChatFlow(
    astrologer: astrologer,
    durationSeconds: durationMinutes * 60,
  );
}

/// Verifies eligibility/balance live with the backend, then opens the chat
/// directly — matching the website, which has no separate confirmation step
/// once "Start Chat" is tapped. Only stops to show a dialog when the backend
/// says the user can't proceed (profile incomplete / insufficient balance).
/// Still used by the quick "suggested question" taps and the free-text
/// field, which don't go through a duration picker and so stay on the
/// legacy single-shot `ask-master` pipeline.
Future<void> startAiChat(
    {required BuildContext context,
    String systemMessage = '',
    int? paidDurationMinutes}) async {
  final bool isUserLoggedIn = await global.isLogin();
  if (!isUserLoggedIn) {
    // global.isLogin() already navigates to LoginScreen when false.
    return;
  }

  if (await _offerFreeChatIfEligible(context)) return;

  global.showOnlyLoaderDialog(context);
  await aicontroller.getAIChatAstrologerId();
  await aicontroller.getcharge();
  aicontroller.update();
  global.hideLoader();

  if (aicontroller.islowBalance) {
    _showLowBalanceOrProfileDialog(context);
    return;
  }

  if (aicontroller.aiAstrologerId?.recordList == null) {
    global.showToast(
      message: 'Failed to Get AI chat Response',
      textColor: global.textColor,
      bgColor: global.toastBackGoundColor,
    );
    return;
  }

  Get.to(() => AiChatScreen(
        name: '${aicontroller.aiAstrologerId?.recordList?.name ?? 'User'}',
        imagepath: '${aicontroller.aiAstrologerId!.recordList!.image}',
        id: aicontroller.aiAstrologerId!.recordList!.id,
        isfromCosmic: systemMessage.isNotEmpty,
        systemMessage: systemMessage,
        paidDurationSeconds:
            paidDurationMinutes == null ? null : paidDurationMinutes * 60,
      ));
}

/// On a user's very first visit to any AI-chat entry point, the login
/// response's `is_freechat` + `defaultCallTime` (saved as `is_freechat` /
/// `defaultTime` in prefs — see loginController._handleLoginSuccess) grant a
/// free session. Offers it here, ahead of the normal duration-picker /
/// balance-check path, and consumes the flag locally so it only ever offers
/// once. Returns true when it handled the tap (caller should stop — either
/// the free chat was started or the user dismissed the offer), false when
/// the normal paid flow should proceed.
Future<bool> _offerFreeChatIfEligible(BuildContext context) async {
  final bool isFreeChatAvailable = global.sp!.getBool('is_freechat') ?? false;
  if (!isFreeChatAvailable) return false;

  final int freeSeconds = global.sp!.getInt('defaultTime') ?? 300;
  final int freeMinutes = (freeSeconds / 60).ceil();
  final bool isDark = Theme.of(context).brightness == Brightness.dark;

  final bool? start = await Get.dialog<bool>(
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.6),
    AlertDialog(
      backgroundColor: isDark ? darkCardColor : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titlePadding: const EdgeInsets.only(top: 20, left: 20, right: 20),
      contentPadding:
          const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 20),
      title: Column(
        children: [
          Icon(CupertinoIcons.gift, color: primarylightColor, size: 45),
          const SizedBox(height: 12),
          Text(
            'You got a free chat!',
            textAlign: TextAlign.center,
            style: Get.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: isDark ? Colors.white : Colors.black,
            ),
          ).tr(),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Chat with our AI Astrologer free for $freeMinutes minutes.',
            textAlign: TextAlign.center,
            style: Get.textTheme.bodyMedium!.copyWith(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontSize: 14.sp,
            ),
          ).tr(),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor:
                          isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                      foregroundColor: isDark ? Colors.white : Colors.black87,
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      side: BorderSide(
                        width: 1.2,
                        color: isDark
                            ? Colors.grey.shade600
                            : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.w),
                      ),
                    ),
                    child: const Text('Later').tr(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: primarylightColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: primarylightColor.withOpacity(0.5),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.w),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Start Free Chat',
                        maxLines: 1,
                        softWrap: false,
                      ).tr(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  if (start != true) return true;

  global.showOnlyLoaderDialog(context);
  await aicontroller.getAIChatAstrologerId();
  global.hideLoader();

  final record = aicontroller.aiAstrologerId?.recordList;
  if (record == null) {
    global.showToast(
      message: 'Failed to Get AI chat Response',
      textColor: global.textColor,
      bgColor: global.toastBackGoundColor,
    );
    return true;
  }

  await global.sp!.setBool('is_freechat', false);

  Get.to(() => AiChatScreen(
        name: '${record.name ?? 'Astrologer'}',
        imagepath: '${record.image}',
        id: record.id,
        freeDurationSeconds: freeSeconds,
      ));
  return true;
}

void _showLowBalanceOrProfileDialog(BuildContext context) {
  final bool isDark = Theme.of(context).brightness == Brightness.dark;
  final bool isProfileIncomplete = aicontroller.aichatcharge!.message ==
          tr('Please update your profile.') ||
      aicontroller.aichatcharge!.message == "Please update your profile.";

  Get.dialog(
    AlertDialog(
      backgroundColor: isDark ? darkCardColor : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      titlePadding: const EdgeInsets.only(top: 20, left: 20, right: 20),
      contentPadding:
          const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 20),
      title: Column(
        children: [
          Icon(
            isProfileIncomplete ? Icons.person : Icons.wallet,
            color: isDark ? Colors.white : Colors.red,
            size: 45,
          ),
          const SizedBox(height: 12),
          Text(
            isProfileIncomplete ? "Update Profile" : "Low Balance",
            textAlign: TextAlign.center,
            style: Get.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: isDark ? Colors.white : Colors.black,
            ),
          ).tr(),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${aicontroller.aichatcharge!.message}',
            textAlign: TextAlign.center,
            style: Get.textTheme.bodyMedium!.copyWith(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontSize: 14.sp,
            ),
          ).tr(),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () {
                      Get.back();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white70 : Colors.black87,
                      side: BorderSide(
                        color: isDark
                            ? Colors.grey.shade700
                            : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.w),
                      ),
                    ),
                    child: const Text('NO').tr(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () async {
                      Get.back();
                      if (isProfileIncomplete) {
                        bool isLogin = await global.isLogin();
                        if (isLogin) {
                          global.showOnlyLoaderDialog(context);
                          await splashController.getCurrentUserData();
                          global.hideLoader();
                          Get.to(() => EditUserProfile());
                        }
                      } else {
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
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.w),
                      ),
                    ),
                    child: Text(isProfileIncomplete ? 'Update' : 'TopUp').tr(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
