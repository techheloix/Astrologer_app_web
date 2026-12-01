// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/addMoneyToWallet.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../widget/wordByWordText.dart';
import 'controllers/aiAstrologerController.dart';
import 'models/aiAstrologerModel.dart';

class AiAstrologerChatScreen extends StatefulWidget {
  final AiAstrologer astrologer;

  /// True when this chat was just started as a brand-new conversation
  /// (either there was no previous one, or the user picked "Start New
  /// Chat" on the list screen's continue/new prompt) — history is not
  /// fetched in that case.
  final bool startedNew;
  const AiAstrologerChatScreen(
      {super.key, required this.astrologer, this.startedNew = false});

  @override
  State<AiAstrologerChatScreen> createState() => _AiAstrologerChatScreenState();
}

class _AiAstrologerChatScreenState extends State<AiAstrologerChatScreen> {
  final c = Get.find<AiAstrologerController>();
  final input = TextEditingController();
  final scroll = ScrollController();
  bool _ended = false;
  bool _chatLockedShown = false;

  void _showChatLockedDialog() {
    _chatLockedShown = true;
    Get.dialog(
      barrierDismissible: false,
      AlertDialog(
        title: Text('Chat ended').tr(),
        content:
            Text('Add balance to continue chatting, or end the chat.').tr(),
        actions: [
          TextButton(
            onPressed: () async {
              Get.back();
              bool isLogin = await global.isLogin();
              global.showOnlyLoaderDialog(context);
              await global.splashController.getCurrentUserData();
              await Get.find<WalletController>().getAmount();
              Get.find<WalletController>().update();
              Get.find<SplashController>().update();
              global.hideLoader();
              if (isLogin) {
                Get.to(() => AddmoneyToWallet());
              }
            },
            child: Text('Add Balance').tr(),
          ),
          TextButton(
            onPressed: () => _end(),
            child: Text('End Chat').tr(),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    c.resetChat(widget.astrologer.id, skipHistory: widget.startedNew);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      c.startTimer();
      await c.loadHistory(); // before greeting
    });
    scroll.addListener(() {
      // reverse list: maxScrollExtent is the oldest end
      if (scroll.position.pixels >= scroll.position.maxScrollExtent - 50) {
        c.loadHistory(older: true);
      }
    });
  }

  @override
  void dispose() {
    c.stopTimer();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _end() async {
    if (_ended) return;
    _ended = true;
    global.showOnlyLoaderDialog(context);
    await c.endChat();
    global.hideLoader();
    Get.back();
  }

  Future<bool> _confirmExit() async {
    final yes = await Get.dialog<bool>(AlertDialog(
      title: Text('Are you sure you want to end chat?').tr(),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false), child: Text('No').tr()),
        TextButton(
            onPressed: () => Get.back(result: true), child: Text('Exit').tr()),
      ],
    ));
    if (yes == true) await _end();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.astrologer;
    return WillPopScope(
      onWillPop: _confirmExit,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            CachedNetworkImage(
              imageUrl: global.buildImageUrl(a.image),
              imageBuilder: (_, p) => CircleAvatar(radius: 18, backgroundImage: p),
              errorWidget: (_, __, ___) =>
                  const CircleAvatar(radius: 18, child: Icon(Icons.person)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.displayName.isEmpty ? a.name : a.displayName,
                      style: const TextStyle(fontSize: 16),
                      overflow: TextOverflow.ellipsis),
                  GetBuilder<AiAstrologerController>(
                      builder: (c) => Text(c.formatTime(c.totalSeconds),
                          style: const TextStyle(fontSize: 12))),
                ],
              ),
            ),
          ]),
          actions: [
            GetBuilder<SplashController>(
              builder: (s) => Center(
                child: Text(
                  '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${s.currentUser?.walletAmount ?? "00"}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            TextButton(onPressed: _confirmExit, child: Text('Exit').tr()),
          ],
        ),
        body: GetBuilder<AiAstrologerController>(builder: (c) {
          final msgs = c.messages;
          if (c.chatLocked && !_chatLockedShown) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _showChatLockedDialog());
          }
          return Column(children: [
            Expanded(
              child: !c.historyLoaded
                  ? const Center(child: CircularProgressIndicator())
                  : msgs.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Namaste! I am ${a.displayName.isEmpty ? a.name : a.displayName}, your AI astrologer. Ask me anything.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: scroll,
                          reverse: true,
                          itemCount: msgs.length,
                          itemBuilder: (_, i) {
                            final m = msgs[msgs.length - 1 - i];
                            final bool isLatestAiReply =
                                !m.isFromUser && m == msgs.last;
                            return _bubble(m, animate: isLatestAiReply);
                          },
                        ),
            ),
            if (c.isTyping)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SpinKitThreeBounce(color: Get.theme.primaryColor, size: 18),
              ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    enabled: !c.chatLocked,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: c.chatLocked
                          ? tr('Add balance to continue chatting')
                          : tr('Chat With AI Astrologers...'),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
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
                    onPressed: c.isTyping || c.chatLocked
                        ? null
                        : () {
                            final t = input.text;
                            if (t.trim().isEmpty) return;
                            input.clear();
                            c.send(t);
                          },
                  ),
                ),
              ]),
            ),
          ]);
        }),
      ),
    );
  }

  Widget _bubble(AiChatMessage m, {bool animate = false}) {
    const textStyle = TextStyle(color: Colors.black);
    return Align(
      alignment: m.isFromUser ? Alignment.topRight : Alignment.topLeft,
      child: Container(
        margin: EdgeInsets.fromLTRB(
            m.isFromUser ? 10.w : 8, 5, m.isFromUser ? 8 : 10.w, 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: m.isFromUser ? Get.theme.primaryColor : Colors.grey[300],
          borderRadius: BorderRadius.circular(15),
        ),
        child: animate
            ? WordByWordText(text: m.text, style: textStyle)
            : Text(m.text, style: textStyle),
      ),
    );
  }
}
