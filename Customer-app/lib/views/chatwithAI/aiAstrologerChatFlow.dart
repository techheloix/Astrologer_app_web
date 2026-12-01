import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/addMoneyToWallet.dart';

import 'aiAstrologerChatScreen.dart';
import 'controllers/aiAstrologerController.dart';
import 'models/aiAstrologerModel.dart';
import 'services/aiAstrologerService.dart';

/// Shared "check previous conversation → continue/new prompt → start
/// session" flow, mirroring the website's `/ai-chat-button` +
/// `/ai-chat-session/start` sequence. Used by every entry point that opens
/// an AI-astrologer chat (the "Browse AI Astrologers" list and the home
/// screen's "Get Instant Guidance" shortcut to the Master Astrologer) so
/// the continue/new prompt isn't limited to just one screen.
///
/// Uses `Get.context` (GetX's own root-navigator context) rather than a
/// caller-supplied `BuildContext`, matching the pattern used everywhere
/// else in this codebase (see `showOnlyLoaderDialog(Get.context)`) — a
/// context captured from a home-screen widget can be invalidated by an
/// unrelated rebuild while this flow is mid-await, which previously threw
/// "This BuildContext is no longer valid."
Future<void> startAiAstrologerChatFlow({
  required AiAstrologer astrologer,
  required int durationSeconds,
}) async {
  final c = Get.put(AiAstrologerController());

  global.showOnlyLoaderDialog(Get.context);
  AiApiResult? res;
  try {
    res = await c.startChat(astrologer, durationSeconds);
  } catch (e) {
    debugPrint('AI-API startChat exception: $e');
  }
  global.hideLoader();

  if (res == null) {
    global.showToast(
        message: 'Something went wrong',
        textColor: global.textColor,
        bgColor: global.toastBackGoundColor);
    return;
  }

  if (res.lowBalance) {
    // Navigator.pop (not Get.back) — Get.back() also tries to close any
    // current GetX snackbar, which throws a LateInitializationError on
    // SnackbarController._controller when none was ever shown, silently
    // swallowing the tap and leaving the dialog stuck open.
    Get.dialog(Builder(
      builder: (dialogContext) => AlertDialog(
        title: Text('Low Balance').tr(),
        content: Text(res!.message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('NO').tr()),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Get.to(() => AddmoneyToWallet());
            },
            child: Text('TopUp').tr(),
          ),
        ],
      ),
    ));
    return;
  }

  if (!res.ok) {
    global.showToast(
        message: res.message.isEmpty
            ? 'Something went wrong (status ${res.status})'
            : res.message,
        textColor: global.textColor,
        bgColor: global.toastBackGoundColor);
    return;
  }

  String? mode;
  if (res.hasPrevious) {
    final choice = await Get.dialog<String>(
      Builder(
        builder: (dialogContext) => AlertDialog(
          title: Text('Continue your previous conversation?').tr(),
          content: Text(
                  'You already have a conversation with this astrologer. Would you like to continue from where you left off or start a new chat?')
              .tr(),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('Cancel').tr()),
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'new'),
                child: Text('Start New Chat').tr()),
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'continue'),
                child: Text('Continue Previous Chat').tr()),
          ],
        ),
      ),
    );
    if (choice == null) return;
    mode = choice;
  }

  global.showOnlyLoaderDialog(Get.context);
  AiApiResult? sres;
  try {
    sres = await c.startSession(astrologer, durationSeconds, mode);
  } catch (e) {
    debugPrint('AI-API startSession exception: $e');
  }
  global.hideLoader();

  if (sres == null) {
    global.showToast(
        message: 'Something went wrong starting the chat',
        textColor: global.textColor,
        bgColor: global.toastBackGoundColor);
    return;
  }

  if (sres.lowBalance) {
    Get.dialog(Builder(
      builder: (dialogContext) => AlertDialog(
        title: Text('Low Balance').tr(),
        content: Text(sres!.message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('NO').tr()),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Get.to(() => AddmoneyToWallet());
            },
            child: Text('TopUp').tr(),
          ),
        ],
      ),
    ));
    return;
  }

  if (sres.ok) {
    Get.to(() => AiAstrologerChatScreen(
        astrologer: astrologer, startedNew: mode == 'new' || mode == null));
  } else {
    global.showToast(
        message: sres.message.isEmpty
            ? 'Could not start the chat (status ${sres.status})'
            : sres.message,
        textColor: global.textColor,
        bgColor: global.toastBackGoundColor);
  }
}
