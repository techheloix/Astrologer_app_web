import 'dart:async';

import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:get/get.dart';

import '../models/aiAstrologerModel.dart';
import '../services/aiAstrologerService.dart';

class AiAstrologerController extends GetxController {
  final _api = AiAstrologerService();

  // ---- list ----
  List<AiAstrologer> astrologers = [];
  bool isLoadingList = false;
  bool listFailed = false;

  Future<void> loadAstrologers() async {
    isLoadingList = true;
    listFailed = false;
    update();
    try {
      astrologers = await _api.getList();
    } catch (_) {
      listFailed = true;
    }
    isLoadingList = false;
    update();
  }

  /// Wallet check: status 400 / warning => low balance. Also carries
  /// `hasPrevious` so the caller can ask the user to continue or start new.
  Future<AiApiResult> startChat(AiAstrologer a, int durationSeconds) =>
      _api.chatButton(a.id, a.chatCharge, durationSeconds);

  /// Confirms the chat mode with the backend. `mode` is `'continue'` or
  /// `'new'` when `startChat` reported `hasPrevious`, otherwise null.
  Future<AiApiResult> startSession(
          AiAstrologer a, int durationSeconds, String? mode) =>
      _api.startSession(a.id, durationSeconds, mode);

  // ---- chat ----
  int astrologerId = 0;
  List<AiChatMessage> messages = [];
  bool isTyping = false;
  bool isLoadingHistory = false;
  bool historyLoaded = false;
  bool hasEmptyHistory = false;
  int currentPage = 1;
  int lastPage = 1;

  /// Set when the chat was just started as a fresh conversation (the user
  /// picked "Start New Chat" on the list screen's hasPrevious prompt, or
  /// there was no previous conversation) — history is not re-fetched.
  bool skipHistory = false;

  Timer? _timer;
  int totalSeconds = 0;

  void startTimer() {
    _timer?.cancel();
    totalSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      totalSeconds++;
      update();
    });
  }

  void stopTimer() => _timer?.cancel();

  String formatTime(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  void resetChat(int id, {bool skipHistory = false}) {
    astrologerId = id;
    messages = [];
    isTyping = false;
    historyLoaded = skipHistory;
    hasEmptyHistory = skipHistory;
    currentPage = 1;
    lastPage = 1;
    totalSeconds = 0;
    this.skipHistory = skipHistory;
  }

  /// Page 1 is the latest; older pages are prepended. Skipped entirely for
  /// a freshly started conversation (see [skipHistory]) — the mode/continue
  /// choice already happened on the list screen via `/ai-chat-button` +
  /// `/ai-chat-session/start`, so there's nothing to resume here.
  Future<void> loadHistory({bool older = false}) async {
    if (skipHistory) return;
    if (isLoadingHistory) return;
    if (older && currentPage >= lastPage) return;
    isLoadingHistory = true;
    update();
    try {
      final page = await _api.getHistory(astrologerId,
          page: older ? currentPage + 1 : 1);
      currentPage = page.currentPage;
      lastPage = page.lastPage;
      if (older) {
        messages = [...page.messages, ...messages];
      } else {
        messages = page.messages;
        hasEmptyHistory = page.messages.isEmpty;
      }
    } catch (_) {
      if (!older) hasEmptyHistory = true;
    }
    historyLoaded = true;
    isLoadingHistory = false;
    update();
  }

  /// Set once the backend rejects a message for low balance so the input
  /// is locked instead of letting the user keep typing into a dead chat.
  bool chatLocked = false;

  Future<void> send(String text) async {
    final t = text.trim();
    if (t.isEmpty || chatLocked) return;
    messages.add(AiChatMessage(text: t, isFromUser: true));
    isTyping = true;
    hasEmptyHistory = false;
    update();
    try {
      final r = await _api.sendMessage(t, astrologerId);
      messages.add(AiChatMessage(
          text: r.message.isEmpty ? 'Please try again.' : r.message,
          isFromUser: false));
      if (r.lowBalance) chatLocked = true;
    } catch (_) {
      messages.add(AiChatMessage(
          text: 'Something went wrong. Please try again.', isFromUser: false));
    }
    isTyping = false;
    update();
  }

  /// Bills the session and refreshes the wallet in the UI.
  Future<void> endChat() async {
    stopTimer();
    if (totalSeconds <= 0) return;
    final minutes = (totalSeconds / 60).ceil();
    try {
      final r = await _api.endChat(astrologerId, totalSeconds, minutes);
      final v = double.tryParse('${r.body['walletAmount']}');
      if (v != null) {
        global.splashController.currentUser?.walletAmount = v;
        Get.find<SplashController>().update();
      }
    } catch (_) {}
  }
}
