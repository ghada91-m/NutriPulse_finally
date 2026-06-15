class ChatMessageModel {
  final int id;
  final String content;
  final DateTime sentAt;
  final bool senderIsAdmin;

  const ChatMessageModel({
    required this.id,
    required this.content,
    required this.sentAt,
    required this.senderIsAdmin,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as int,
      content: json['content'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
      senderIsAdmin: json['senderIsAdmin'] as bool,
    );
  }
}
