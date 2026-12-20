/// 支持的 AI 服务协议。
enum ProviderKind {
  ollama(
    label: 'Ollama',
    scope: '本地',
    defaultBaseUrl: 'http://127.0.0.1:11434',
    defaultModel: 'llama3.2',
    requiresKey: false,
  ),
  openai(
    label: 'OpenAI 兼容',
    scope: '云端',
    defaultBaseUrl: 'https://api.openai.com/v1',
    defaultModel: 'gpt-4o-mini',
    requiresKey: true,
  ),
  anthropic(
    label: 'Anthropic',
    scope: '云端',
    defaultBaseUrl: 'https://api.anthropic.com/v1',
    defaultModel: 'claude-3-5-sonnet-latest',
    requiresKey: true,
  );

  const ProviderKind({
    required this.label,
    required this.scope,
    required this.defaultBaseUrl,
    required this.defaultModel,
    required this.requiresKey,
  });

  final String label;
  final String scope;
  final String defaultBaseUrl;
  final String defaultModel;
  final bool requiresKey;
}

class AiProvider {
  const AiProvider({
    required this.id,
    required this.name,
    required this.kind,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  final String id;
  final String name;
  final ProviderKind kind;
  final String baseUrl;
  final String apiKey;
  final String model;

  static const AiProvider defaultOllama = AiProvider(
    id: 'ollama',
    name: 'Ollama',
    kind: ProviderKind.ollama,
    baseUrl: 'http://127.0.0.1:11434',
    apiKey: '',
    model: 'llama3.2',
  );

  static String newId() => 'p${DateTime.now().microsecondsSinceEpoch}';

  AiProvider copyWith({
    String? name,
    ProviderKind? kind,
    String? baseUrl,
    String? apiKey,
    String? model,
  }) {
    return AiProvider(
      id: id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'kind': kind.name,
        'baseUrl': baseUrl,
        'apiKey': apiKey,
        'model': model,
      };

  factory AiProvider.fromJson(Map<String, dynamic> json) {
    return AiProvider(
      id: json['id'] as String? ?? newId(),
      name: json['name'] as String? ?? ProviderKind.ollama.label,
      kind: ProviderKind.values.firstWhere(
        (kind) => kind.name == json['kind'],
        orElse: () => ProviderKind.ollama,
      ),
      baseUrl: json['baseUrl'] as String? ?? ProviderKind.ollama.defaultBaseUrl,
      apiKey: json['apiKey'] as String? ?? '',
      model: json['model'] as String? ?? ProviderKind.ollama.defaultModel,
    );
  }
}
