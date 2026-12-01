class AiAstrologer {
  final int id;
  final String name;
  final String displayName;
  final String? image;
  final String about;
  final double chatCharge;
  final double chatChargeUsd;
  final dynamic experience;
  final List<String> skills;
  final List<String> languages;

  AiAstrologer({
    required this.id,
    required this.name,
    required this.displayName,
    this.image,
    this.about = '',
    this.chatCharge = 0,
    this.chatChargeUsd = 0,
    this.experience,
    this.skills = const [],
    this.languages = const [],
  });

  static double _d(dynamic v) => double.tryParse('${v ?? 0}') ?? 0;

  static List<String> _list(dynamic v) =>
      v is List ? v.map((e) => '$e').toList() : <String>[];

  factory AiAstrologer.fromJson(Map<String, dynamic> json) => AiAstrologer(
        id: int.tryParse('${json['id']}') ?? 0,
        name: '${json['name'] ?? ''}',
        displayName: '${json['display_name'] ?? json['name'] ?? ''}',
        image: json['image']?.toString(),
        about: '${json['about'] ?? ''}',
        chatCharge: _d(json['chat_charge']),
        chatChargeUsd: _d(json['chat_charge_usd']),
        experience: json['experience'],
        skills: _list(json['all_skills_names']),
        languages: _list(json['languages_names']),
      );
}

class AiChatMessage {
  final String text;
  final bool isFromUser;
  final DateTime? createdAt;

  AiChatMessage({required this.text, required this.isFromUser, this.createdAt});

  factory AiChatMessage.fromJson(Map<String, dynamic> json) => AiChatMessage(
        text: '${json['message'] ?? ''}',
        isFromUser: json['sender_type'] == 'customer',
        createdAt: DateTime.tryParse('${json['created_at']}'),
      );
}

class AiHistoryPage {
  final List<AiChatMessage> messages;
  final int currentPage;
  final int lastPage;
  AiHistoryPage(this.messages, this.currentPage, this.lastPage);
}
