import 'chat_message.dart';

class ChatSession {
  const ChatSession({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  static const String defaultTitle = '新的对话';

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  factory ChatSession.create({
    String? id,
    String title = defaultTitle,
    DateTime? updatedAt,
  }) {
    return ChatSession(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      updatedAt: updatedAt ?? DateTime.now(),
      messages: const <ChatMessage>[],
    );
  }

  int get messageCount => messages.length;

  String get preview {
    if (messages.isEmpty) return '暂无消息';
    final text = messages.last.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return '暂无消息';
    return text.length > 42 ? '${text.substring(0, 42)}…' : text;
  }

  ChatSession copyWith({
    String? id,
    String? title,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'updatedAt': updatedAt.toIso8601String(),
      'messages': <Map<String, dynamic>>[
        for (final message in messages) message.toJson(),
      ],
    };
  }

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    final messages = <ChatMessage>[];
    if (rawMessages is List) {
      for (final item in rawMessages) {
        if (item is Map) {
          messages.add(ChatMessage.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return ChatSession(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? defaultTitle,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      messages: messages,
    );
  }
}
