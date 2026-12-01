// Money/decimal columns (chat_rate, deduction, inr_usd_conversion_rate) come
// back as JSON strings from Laravel (PDO returns DECIMAL columns as PHP
// strings), not numbers — parsing them straight into `int?` crashed the
// whole list with "type 'String' is not a subtype of type 'int?'" and left
// "AI Chat History" permanently empty, so every numeric-ish field below is
// parsed defensively instead of assigned directly.
int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v') ?? double.tryParse('$v')?.toInt();
}

class AiChatHistoryModel {
  int? id;
  int? userId;
  int? aiAstrologerId;
  dynamic chatMin;
  int? chatRate;
  int? inrUsdConversionRate;
  int? deduction;
  String? chatDuration;
  bool? isFree;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? astrologerId;
  String? astrologerName;
  String? image;
  String? chatCharge;

  AiChatHistoryModel({
    this.id,
    this.userId,
    this.aiAstrologerId,
    this.chatMin,
    this.chatRate,
    this.inrUsdConversionRate,
    this.deduction,
    this.chatDuration,
    this.isFree,
    this.createdAt,
    this.updatedAt,
    this.astrologerId,
    this.astrologerName,
    this.image,
    this.chatCharge,
  });

  factory AiChatHistoryModel.fromJson(Map<String, dynamic> json) =>
      AiChatHistoryModel(
        id: _toInt(json["id"]),
        userId: _toInt(json["user_id"]),
        aiAstrologerId: _toInt(json["ai_astrologer_id"]),
        chatMin: json["chat_min"],
        chatRate: _toInt(json["chat_rate"]),
        inrUsdConversionRate: _toInt(json["inr_usd_conversion_rate"]),
        deduction: _toInt(json["deduction"]),
        chatDuration: json["chat_duration"]?.toString(),
        isFree: json["is_free"] == true || json["is_free"] == 1,
        createdAt: json["created_at"] == null
            ? null
            : DateTime.tryParse('${json["created_at"]}'),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.tryParse('${json["updated_at"]}'),
        astrologerId: _toInt(json["astrologerId"]),
        astrologerName: json["astrologerName"]?.toString(),
        image: json["image"]?.toString(),
        chatCharge: json["chat_charge"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "ai_astrologer_id": aiAstrologerId,
        "chat_min": chatMin,
        "chat_rate": chatRate,
        "inr_usd_conversion_rate": inrUsdConversionRate,
        "deduction": deduction,
        "chat_duration": chatDuration,
        "is_free": isFree,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "astrologerId": astrologerId,
        "astrologerName": astrologerName,
        "image": image,
        "chat_charge": chatCharge,
      };
}
