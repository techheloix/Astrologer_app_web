// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/addMoneyToWallet.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'aiAstrologerChatScreen.dart';
import 'controllers/aiAstrologerController.dart';
import 'models/aiAstrologerModel.dart';
import 'services/aiAstrologerService.dart';

class AiAstrologerListScreen extends StatefulWidget {
  const AiAstrologerListScreen({super.key});

  @override
  State<AiAstrologerListScreen> createState() => _AiAstrologerListScreenState();
}

class _AiAstrologerListScreenState extends State<AiAstrologerListScreen> {
  final c = Get.put(AiAstrologerController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => c.loadAstrologers());
  }

  Future<void> _onChat(AiAstrologer a) async {
    if (!await global.isLogin()) return;
    final minutes = await showDialog<int>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text('Chat duration').tr(),
        children: [
          for (final m in [5, 10, 15, 30])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, m),
              child: Text('$m ${tr('minutes')}'),
            ),
        ],
      ),
    );
    if (minutes == null || !mounted) return;

    global.showOnlyLoaderDialog(context);
    AiApiResult? res;
    String err = '';
    try {
      res = await c.startChat(a, minutes * 60);
    } catch (e) {
      err = e.toString();
      debugPrint('AI-API startChat exception: $e');
    }
    global.hideLoader();

    if (res == null) {
      global.showToast(
          message: 'Something went wrong: $err',
          textColor: global.textColor,
          bgColor: global.toastBackGoundColor);
      return;
    }
    final r = res;
    if (r.lowBalance) {
      // Navigator.pop (not Get.back) — Get.back() also tries to close any
      // current GetX snackbar, which throws a LateInitializationError on
      // SnackbarController._controller when none was ever shown, silently
      // swallowing the tap and leaving the dialog stuck open.
      Get.dialog(Builder(
        builder: (dialogContext) => AlertDialog(
          title: Text('Low Balance').tr(),
          content: Text(r.message),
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
    } else if (r.ok) {
      await _confirmModeAndStart(a, minutes * 60, r.hasPrevious);
    } else {
      global.showToast(
          message: r.message.isEmpty
              ? 'Something went wrong (status ${r.status})'
              : r.message,
          textColor: global.textColor,
          bgColor: global.toastBackGoundColor);
    }
  }

  /// Mirrors the website's "Continue your previous conversation?" prompt:
  /// if `hasPrevious`, ask before telling the backend which mode to start
  /// the session in — the backend returns 409 MODE_REQUIRED without it.
  Future<void> _confirmModeAndStart(
      AiAstrologer a, int durationSeconds, bool hasPrevious) async {
    String? mode;
    if (hasPrevious) {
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

    if (!mounted) return;
    global.showOnlyLoaderDialog(context);
    AiApiResult? res;
    try {
      res = await c.startSession(a, durationSeconds, mode);
    } catch (e) {
      debugPrint('AI-API startSession exception: $e');
    }
    global.hideLoader();

    if (res == null) {
      global.showToast(
          message: 'Something went wrong starting the chat',
          textColor: global.textColor,
          bgColor: global.toastBackGoundColor);
      return;
    }
    if (res.ok) {
      Get.to(() => AiAstrologerChatScreen(
          astrologer: a, startedNew: mode == 'new' || mode == null));
    } else {
      global.showToast(
          message: res.message.isEmpty
              ? 'Could not start the chat (status ${res.status})'
              : res.message,
          textColor: global.textColor,
          bgColor: global.toastBackGoundColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('AI Astrologers').tr()),
      body: GetBuilder<AiAstrologerController>(builder: (c) {
        if (c.isLoadingList) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.listFailed || c.astrologers.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(c.listFailed
                        ? 'Failed to load'
                        : 'No AI astrologers available')
                    .tr(),
                TextButton(
                    onPressed: c.loadAstrologers, child: Text('Retry').tr()),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: c.loadAstrologers,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: c.astrologers.length,
            itemBuilder: (_, i) => _card(c.astrologers[i]),
          ),
        );
      }),
    );
  }

  Widget _card(AiAstrologer a) {
    final currency =
        global.getSystemFlagValueForLogin(global.systemFlagNameList.currency);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(
              imageUrl: global.buildImageUrl(a.image),
              imageBuilder: (_, p) => CircleAvatar(radius: 32, backgroundImage: p),
              placeholder: (_, __) =>
                  const CircleAvatar(radius: 32, child: Icon(Icons.person)),
              errorWidget: (_, __, ___) =>
                  const CircleAvatar(radius: 32, child: Icon(Icons.person)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: Text(
                        a.displayName.isEmpty ? a.name : a.displayName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('AI',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ),
                  ]),
                  if (a.skills.isNotEmpty)
                    Text(a.skills.join(', '),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (a.languages.isNotEmpty)
                    Text(a.languages.join(', '),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (a.experience != null)
                    Text('${tr('Experience')}: ${a.experience}'),
                  if (a.about.isNotEmpty)
                    Text(a.about,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$currency ${a.chatCharge}/min',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      ElevatedButton(
                        onPressed: () => _onChat(a),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white),
                        child: Text('Chat').tr(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
