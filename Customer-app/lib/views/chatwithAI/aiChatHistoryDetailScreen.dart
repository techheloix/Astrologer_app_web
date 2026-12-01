import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'models/aiChatHistoryDetailModel.dart';
import 'services/aiAstrologerService.dart';

/// Read-only transcript of one past AI-astrologer chat session, opened from
/// the "My Ai Chats" history list.
class AiChatHistoryDetailScreen extends StatefulWidget {
  final int historyId;
  final String fallbackAstrologerName;
  final String? fallbackAstrologerImage;

  const AiChatHistoryDetailScreen({
    super.key,
    required this.historyId,
    this.fallbackAstrologerName = 'AI Astrologer',
    this.fallbackAstrologerImage,
  });

  @override
  State<AiChatHistoryDetailScreen> createState() =>
      _AiChatHistoryDetailScreenState();
}

class _AiChatHistoryDetailScreenState
    extends State<AiChatHistoryDetailScreen> {
  final _api = AiAstrologerService();
  bool _loading = true;
  AiChatHistoryDetail? _detail;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _detail = await _api.getHistoryDetail(widget.historyId);
    } catch (_) {
      _detail = null;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final name = _detail?.astrologerName ?? widget.fallbackAstrologerName;
    final image = _detail?.astrologerImage ?? widget.fallbackAstrologerImage;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          CachedNetworkImage(
            imageUrl: image ?? '',
            imageBuilder: (_, p) => CircleAvatar(radius: 18, backgroundImage: p),
            errorWidget: (_, __, ___) =>
                const CircleAvatar(radius: 18, child: Icon(Icons.person)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(name,
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _detail == null
              ? Center(child: Text('Failed to load chat history').tr())
              : _detail!.messages.isEmpty
                  ? Center(
                      child: Text('No messages available for this session')
                          .tr())
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _detail!.messages.length,
                      itemBuilder: (_, i) => _bubble(_detail!
                          .messages[_detail!.messages.length - 1 - i]),
                    ),
    );
  }

  Widget _bubble(AiHistoryMessage m) {
    return Align(
      alignment: m.isFromUser ? Alignment.topRight : Alignment.topLeft,
      child: Container(
        margin: EdgeInsets.fromLTRB(
            m.isFromUser ? 60 : 8, 5, m.isFromUser ? 8 : 60, 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: m.isFromUser ? Get.theme.primaryColor : Colors.grey[300],
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(m.message,
            style: TextStyle(
                color: m.isFromUser ? Colors.white : Colors.black)),
      ),
    );
  }
}
