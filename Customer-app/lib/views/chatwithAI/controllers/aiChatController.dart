import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

import '../../../utils/services/api_helper.dart';
import '../models/ai_chatid_Model.dart';
import '../models/aichatingchargemodel.dart';
import '../models/messageModel.dart';
import '../models/messageResponseModel.dart';

class AiChatController extends GetxController {
  bool isLoading = false;
  bool islowBalance = false;

  AiChatingChargeModel? aichatcharge;
  MessageResponseModel? messageresponse;
  AiChatidModel? aiAstrologerId;

  List<Message> messageList = [];
  bool isTyping = false;
  final messageController = TextEditingController();

  Timer? secTimer;
  int totalSeconds = 0;
  APIHelper apiHelper = APIHelper();
  int chatId = 0;
  bool endChat = false;
  String totalmin = '';

  @override
  void onInit() async {
    _init();
    super.onInit();
  }

  _init() async {
    //startTimer();
  }

  /// This controller is a single app-wide singleton (registered once in
  /// main.dart) rather than recreated per chat screen, so per-session state
  /// from a previous chat (lock from running out of balance, leftover
  /// messages, typing indicator) must be cleared explicitly before a new
  /// chat starts — otherwise e.g. a chat locked by low balance would stay
  /// locked forever even after the user tops up and opens a fresh chat.
  void resetForNewSession() {
    messageList.clear();
    chatLocked = false;
    isTyping = false;
    totalSeconds = 0;
    chatId = 0;
    endChat = false;
    totalmin = '';
    messageController.clear();
    update();
  }

  startTimer() {
    print('Time Started');
    totalSeconds = 0;
    secTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) async {
      print("total Second Count:- $totalSeconds");
      totalSeconds += 1;
      update();
    });
  }

  /// Resumes counting from the current [totalSeconds] (unlike [startTimer],
  /// which resets to 0) — used after the user chooses to keep chatting past
  /// their free/selected duration instead of ending the chat.
  void resumeTimer() {
    secTimer?.cancel();
    secTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) async {
      totalSeconds += 1;
      update();
    });
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  endAIChatTime(int totalSeconds, int? id) async {
    try {
      await apiHelper.saveAIChatTime(totalSeconds, id).then((result) {
        if (result.status == "200") {
        } else {}
      });
    } catch (e) {
      print('Exception in endAIChatTime : - ${e.toString()}');
    }
  }

  getAIChatAstrologerId() async {
    try {
      await apiHelper.aiChatID().then((aichatidModel) {
        log('status body ${aichatidModel}');
        log('status code ${aichatidModel.status}');
        if (aichatidModel.status.toString() == "200") {
          aiAstrologerId = aichatidModel;
          isLoading = false;
          update();
          log("My Ai Astrologer is ${aiAstrologerId!.recordList!.id}");
        } else {
          global.showToast(
            message: 'Failed to Get AI chat Response',
            textColor: global.textColor,
            bgColor: global.toastBackGoundColor,
          );
          isTyping = false;
          update();
        }
      });
    } catch (e) {
      print('Exception in getAIChatAstrologerId : - ${e.toString()}');
    }
  }

  /// Set once the backend rejects a message for a reason the user can't
  /// retry past (insufficient balance / session ended) so the input is
  /// locked instead of silently failing or re-showing a stale reply.
  bool chatLocked = false;

  Future<void> addMessages(String message) async {
    if (message.isEmpty) {
      Fluttertoast.showToast(msg: tr("Please Enter a Message"));
      return;
    }
    if (chatLocked) {
      Fluttertoast.showToast(msg: tr('Please add balance to continue chatting.'));
      return;
    }
    log('This is Typed Message $message');
    messageList.add(Message(text: message, isFromUser: true));
    update();
    final bool success = await sendMessages(message);
    if (success && messageresponse != null) {
      messageList.add(
          Message(text: '${messageresponse!.message}', isFromUser: false));
    }
    isTyping = false;
    update();
  }

  getcharge() async {
    try {
      await global.checkBody().then((result) async {
        if (result) {
          isLoading = true;
          update();
          await apiHelper.getAiChatingCharge().then((result) {
            print('result response ${result.status}');
            if (result.status == "200") {
              islowBalance = false;
              aichatcharge = result.recordList;
              islowBalance = false;
              log('AI Charge Recieved ${aichatcharge}');
              isLoading = false;
              update();
            } else if (result.status == "400") {
              islowBalance = true;
              aichatcharge = result.recordList;
              log('Low Balance ${aichatcharge}');
              isLoading = false;
              update();
            } else {
              global.showToast(
                message: 'Failed to Load AI Chat Charge',
                textColor: global.textColor,
                bgColor: global.toastBackGoundColor,
              );
              isLoading = false;
              update();
            }
          });
        }
      });
    } catch (e) {
      print('Exception in getcharge():' + e.toString());
    }
  }

  // Display Querrry Message.....

  Future<bool> sendMessages(String message) async {
    bool success = false;
    try {
      await global.checkBody().then((result) async {
        if (result) {
          isTyping = true;
          update();
          log('sendMessages $message');
          await apiHelper.sendMessageToAi(message).then((result) {
            if (result != null && result.status == "200") {
              messageresponse = result.recordList;
              log('Chat Response ${messageresponse!.message}');
              success = true;
            } else {
              final String serverMessage =
                  result?.recordList?.message?.toString() ?? '';
              final bool isBalanceOrSessionIssue = result != null &&
                  (result.status == "400" || result.status == "402" || result.status == "403");
              if (isBalanceOrSessionIssue) {
                chatLocked = true;
                messageList.add(Message(
                  text: serverMessage.isNotEmpty
                      ? serverMessage
                      : tr('Your wallet balance is too low to continue. Please add balance to keep chatting.'),
                  isFromUser: false,
                ));
              } else {
                global.showToast(
                  message: serverMessage.isNotEmpty ? serverMessage : 'Failed',
                  textColor: global.textColor,
                  bgColor: global.toastBackGoundColor,
                );
              }
            }
            isTyping = false;
            update();
          });
        }
      });
    } catch (e) {
      print('Exception in sendMessages():' + e.toString());
    }
    return success;
  }

  leavechat(int secondsElapsed) {
    print(secondsElapsed);
  }
}
