enum MessageRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.time,
    this.providerLabel = 'AI',
    this.sources = const <String>[],
    this.isError = false,
  });

  final int id;
  final MessageRole role;
  final String text;
  final String time;
  final String providerLabel;
  final List<String> sources;
  final bool isError;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'role': role.name,
      'text': text,
      'time': time,
      'providerLabel': providerLabel,
      'sources': sources,
      'isError': isError,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'];
    final sources = <String>[];
    if (rawSources is List) {
      for (final source in rawSources) {
        if (source is String) sources.add(source);
      }
    }

    return ChatMessage(
      id: json['id'] is int ? json['id'] as int : 0,
      role: MessageRole.values.firstWhere(
        (role) => role.name == json['role'],
        orElse: () => MessageRole.user,
      ),
      text: json['text'] as String? ?? '',
      time: json['time'] as String? ?? '',
      providerLabel: json['providerLabel'] as String? ?? 'AI',
      sources: sources,
      isError: json['isError'] == true,
    );
  }
}
