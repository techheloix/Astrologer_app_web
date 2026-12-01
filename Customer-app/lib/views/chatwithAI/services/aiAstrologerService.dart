import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;

import 'package:astrodev_guru_customer/utils/config.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:http/http.dart' as http;

import '../models/aiAstrologerModel.dart';
import '../models/aiChatHistoryDetailModel.dart';

/// Result of a call that can succeed, warn (low balance) or fail.
class AiApiResult {
  final int status;
  final Map<String, dynamic> body;
  AiApiResult(this.status, this.body);

  bool get ok => status == 200;
  bool get lowBalance => status == 400 || body['warning'] != null;
  String get message => '${body['warning'] ?? body['message'] ?? ''}';

  /// From `/ai-chat-button`: true if the customer already has an earlier
  /// conversation with this astrologer that is eligible to continue.
  bool get hasPrevious => body['hasPrevious'] == true;

  /// Preview of that earlier conversation (`conversation_id`,
  /// `last_message_at`, `last_message_preview`), or empty if none.
  Map<String, dynamic> get previous =>
      body['previous'] is Map ? Map<String, dynamic>.from(body['previous']) : {};

  /// From `/ai-chat-session/start`: the active session snapshot.
  Map<String, dynamic> get session =>
      body['session'] is Map ? Map<String, dynamic>.from(body['session']) : {};

  /// Backend error code, e.g. `MODE_REQUIRED`, `INSUFFICIENT_BALANCE`.
  String get code => '${body['code'] ?? ''}';
}

class AiAstrologerService {
  Future<Map<String, String>> _h() => global.getApiHeaders(true);

  AiApiResult _wrap(http.Response r) {
    Map<String, dynamic> body = {};
    try {
      final d = json.decode(r.body);
      if (d is Map<String, dynamic>) body = d;
    } catch (_) {}
    final status = int.tryParse('${body['status']}') ?? r.statusCode;
    return AiApiResult(status, body);
  }

  Future<List<AiAstrologer>> getList() async {
    final r = await http.get(Uri.parse('$baseUrl/ai-astrologer-list'),
        headers: await _h());
    debugPrint('AI-API ai-astrologer-list [${r.statusCode}] ${r.body}');
    final d = json.decode(r.body);
    final list =
        d is Map ? (d['recordList'] ?? d['data'] ?? d['astrologers']) : d;
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => AiAstrologer.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<AiApiResult> chatButton(
      int astrologerId, double charge, int durationSeconds) async {
    final r = await http.post(Uri.parse('$baseUrl/ai-chat-button'),
        headers: await _h(),
        body: json.encode({
          'astrologerId': astrologerId,
          'charge': charge,
          'chat_duration': durationSeconds,
        }));
    debugPrint('AI-API ai-chat-button [${r.statusCode}] ${r.body}');
    return _wrap(r);
  }

  /// Any 200 message (including graceful declines) is a normal reply.
  Future<AiApiResult> sendMessage(String message, int astrologerId) async {
    final r = await http.post(Uri.parse('$baseUrl/master-ai-response'),
        headers: await _h(),
        body: json.encode({'message': message, 'astrologerId': astrologerId}));
    debugPrint('AI-API master-ai-response [${r.statusCode}] ${r.body}');
    return _wrap(r);
  }

  /// Starts (or resumes) a chat session, mirroring the website's
  /// `/admin/ai-chat-session/start`. `mode` must be `'continue'` or `'new'`
  /// when `hasPrevious` was true on the preceding `chatButton` call — the
  /// backend returns 409 `MODE_REQUIRED` otherwise.
  Future<AiApiResult> startSession(
      int astrologerId, int chatDurationSeconds, String? mode) async {
    final r = await http.post(Uri.parse('$baseUrl/ai-chat-session/start'),
        headers: await _h(),
        body: json.encode({
          'astrologer_id': astrologerId,
          'chat_duration': chatDurationSeconds,
          if (mode != null) 'mode': mode,
        }));
    debugPrint('AI-API ai-chat-session/start [${r.statusCode}] ${r.body}');
    return _wrap(r);
  }

  /// One past billed session's transcript, for the "My Ai Chats" history
  /// list (`GET /api/ai-chat-history/{id}`, `id` = ai_chat_histories.id).
  Future<AiChatHistoryDetail?> getHistoryDetail(int historyId) async {
    final r = await http.get(
        Uri.parse('$baseUrl/ai-chat-history/$historyId'),
        headers: await _h());
    debugPrint('AI-API ai-chat-history/$historyId [${r.statusCode}] ${r.body}');
    if (r.statusCode != 200) return null;
    final d = json.decode(r.body);
    final record = d is Map ? d['recordList'] : null;
    if (record is! Map) return null;
    return AiChatHistoryDetail.fromJson(Map<String, dynamic>.from(record));
  }

  Future<AiHistoryPage> getHistory(int astrologerId,
      {int page = 1, int perPage = 20}) async {
    final r = await http.get(
        Uri.parse(
            '$baseUrl/ai-conversation-history?astrologerId=$astrologerId&page=$page&per_page=$perPage'),
        headers: await _h());
    debugPrint('AI-API ai-conversation-history [${r.statusCode}] ${r.body}');
    final d = json.decode(r.body);
    final Map m = d is Map ? d : {};
    final raw = m['messages'];
    final msgs = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => AiChatMessage.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <AiChatMessage>[];
    return AiHistoryPage(msgs, int.tryParse('${m['currentPage']}') ?? page,
        int.tryParse('${m['lastPage']}') ?? page);
  }

  Future<AiApiResult> endChat(
      int astrologerId, int actualSeconds, int chatMinutes) async {
    final r = await http.post(Uri.parse('$baseUrl/store-ai-chat-history'),
        headers: await _h(),
        body: json.encode({
          'astrologer_id': astrologerId,
          'actualDuration': actualSeconds,
          'chatDuration': chatMinutes,
        }));
    debugPrint('AI-API store-ai-chat-history [${r.statusCode}] ${r.body}');
    return _wrap(r);
  }
}
