class AiHistoryMessage {
  final String senderType; // 'customer' | 'ai'
  final String message;
  final DateTime? createdAt;

  AiHistoryMessage({
    required this.senderType,
    required this.message,
    this.createdAt,
  });

  bool get isFromUser => senderType == 'customer';

  factory AiHistoryMessage.fromJson(Map<String, dynamic> json) =>
      AiHistoryMessage(
        senderType: '${json['senderType'] ?? json['sender_type'] ?? ''}',
        message: '${json['message'] ?? ''}',
        createdAt: json['createdAt'] == null && json['created_at'] == null
            ? null
            : DateTime.tryParse('${json['createdAt'] ?? json['created_at']}'),
      );
}

class AiChatHistoryDetail {
  final int id;
  final String astrologerName;
  final String? astrologerImage;
  final String chatDuration;
  final bool isFree;
  final DateTime? createdAt;
  final List<AiHistoryMessage> messages;

  AiChatHistoryDetail({
    required this.id,
    required this.astrologerName,
    this.astrologerImage,
    required this.chatDuration,
    required this.isFree,
    this.createdAt,
    required this.messages,
  });

  factory AiChatHistoryDetail.fromJson(Map<String, dynamic> json) {
    final raw = json['messages'];
    final msgs = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => AiHistoryMessage.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <AiHistoryMessage>[];
    return AiChatHistoryDetail(
      id: int.tryParse('${json['id']}') ?? 0,
      astrologerName: '${json['astrologerName'] ?? 'AI Astrologer'}',
      astrologerImage: json['astrologerImage']?.toString(),
      chatDuration: '${json['chatDuration'] ?? '0'}',
      isFree: json['isFree'] == true,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse('${json['createdAt']}'),
      messages: msgs,
    );
  }
}
