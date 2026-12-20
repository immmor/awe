class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.text,
    required this.enabled,
  });

  final String id;
  final String text;
  final bool enabled;

  factory MemoryItem.create(String text) {
    return MemoryItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text.trim(),
      enabled: true,
    );
  }

  MemoryItem copyWith({
    String? id,
    String? text,
    bool? enabled,
  }) {
    return MemoryItem(
      id: id ?? this.id,
      text: text ?? this.text,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'enabled': enabled,
    };
  }

  factory MemoryItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] as String?;
    final rawText = json['text'] as String?;
    final id = rawId == null || rawId.isEmpty
        ? DateTime.now().microsecondsSinceEpoch.toString()
        : rawId;
    final text = (rawText ?? '').trim();
    if (text.isEmpty) return MemoryItem.create('');

    return MemoryItem(
      id: id,
      text: text,
      enabled: json['enabled'] != false,
    );
  }
}
