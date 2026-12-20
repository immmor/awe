import 'dart:convert';
import 'dart:io';

import '../models/ai_provider.dart';

class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AiClient {
  Future<List<String>> fetchModels();

  Future<String> chat({
    required String model,
    required List<Map<String, String>> messages,
  });

  void close();
}

AiClient createAiClient(AiProvider provider) {
  return switch (provider.kind) {
    ProviderKind.ollama => OllamaClient(baseUrl: provider.baseUrl),
    ProviderKind.openai => OpenAiClient(
        baseUrl: provider.baseUrl,
        apiKey: provider.apiKey,
      ),
    ProviderKind.anthropic => AnthropicClient(
        baseUrl: provider.baseUrl,
        apiKey: provider.apiKey,
      ),
  };
}

abstract class HttpAiClient implements AiClient {
  HttpAiClient({
    required String baseUrl,
    required this.displayName,
    required String fallbackBaseUrl,
    bool preferHttps = false,
  }) : _baseUrl = normalizeBaseUrl(
          baseUrl,
          fallback: fallbackBaseUrl,
          preferHttps: preferHttps,
        );

  final HttpClient _httpClient = HttpClient();
  final String _baseUrl;
  final String displayName;

  String get baseUrl => _baseUrl;

  Map<String, String> headers() => const <String, String>{};

  static String normalizeBaseUrl(
    String value, {
    String fallback = 'http://127.0.0.1:11434',
    bool preferHttps = false,
  }) {
    var normalized = value.trim();
    if (normalized.isEmpty) normalized = fallback;
    if (!normalized.startsWith('http://') && !normalized.startsWith('https://')) {
      normalized = preferHttps ? 'https://$normalized' : 'http://$normalized';
    }
    return normalized.replaceFirst(RegExp(r'/+$'), '');
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<dynamic> getJson(String path) async {
    final request = await _httpClient.getUrl(_uri(path));
    headers().forEach((key, value) => request.headers.set(key, value));
    return _read(request);
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> payload) async {
    final request = await _httpClient.postUrl(_uri(path));
    headers().forEach((key, value) => request.headers.set(key, value));
    request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    request.add(utf8.encode(jsonEncode(payload)));
    return _read(request);
  }

  Future<dynamic> _read(HttpClientRequest request) async {
    final response = await request.close();
    final body = await utf8.decoder.bind(response).join();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiException(_parseError(body, response.statusCode));
    }
    if (body.trim().isEmpty) return null;
    return jsonDecode(body);
  }

  String _parseError(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final error = decoded['error'];
        if (error is Map) {
          final message = error['message'];
          if (message is String && message.isNotEmpty) return message;
        }
        if (error is String && error.isNotEmpty) return error;
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {
      // 非 JSON 响应直接使用原始文本。
    }

    var text = body.trim();
    if (text.length > 240) text = '${text.substring(0, 240)}…';
    return text.isEmpty ? 'HTTP $statusCode' : 'HTTP $statusCode: $text';
  }

  List<String> _idsFromData(Object? decoded) {
    if (decoded is! Map) return const <String>[];
    final data = decoded['data'];
    if (data is! List) return const <String>[];
    return data
        .whereType<Map>()
        .map((item) => item['id'] as String?)
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toList()
      ..sort();
  }

  String _emptyReply() => throw AiException('$displayName 返回了空回复');

  @override
  void close() => _httpClient.close();
}

class OllamaClient extends HttpAiClient {
  OllamaClient({required String baseUrl})
      : super(
          baseUrl: baseUrl,
          displayName: 'Ollama',
          fallbackBaseUrl: 'http://127.0.0.1:11434',
        );

  @override
  Future<List<String>> fetchModels() async {
    final decoded = await getJson('/api/tags');
    final models = decoded is Map
        ? (decoded['models'] as List<dynamic>? ?? const <dynamic>[])
            .map((item) => item is Map ? item['name'] as String? : null)
            .whereType<String>()
            .where((name) => name.isNotEmpty)
            .toList()
        : <String>[];

    return models..sort();
  }

  @override
  Future<String> chat({
    required String model,
    required List<Map<String, String>> messages,
  }) async {
    final decoded = await postJson('/api/chat', <String, dynamic>{
      'model': model,
      'messages': messages,
      'stream': false,
      'options': <String, dynamic>{'temperature': 0.7},
    });

    final message = decoded is Map ? decoded['message'] : null;
    final content = message is Map ? message['content'] as String? : null;

    if (content == null || content.trim().isEmpty) return _emptyReply();
    return content.trim();
  }
}

class OpenAiClient extends HttpAiClient {
  OpenAiClient({required String baseUrl, required this.apiKey})
      : super(
          baseUrl: baseUrl,
          displayName: 'OpenAI 兼容接口',
          fallbackBaseUrl: ProviderKind.openai.defaultBaseUrl,
          preferHttps: true,
        );

  final String apiKey;

  @override
  Map<String, String> headers() => <String, String>{
        if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
      };

  @override
  Future<List<String>> fetchModels() async => _idsFromData(await getJson('/models'));

  @override
  Future<String> chat({
    required String model,
    required List<Map<String, String>> messages,
  }) async {
    final decoded = await postJson('/chat/completions', <String, dynamic>{
      'model': model,
      'messages': messages,
      'stream': false,
      'temperature': 0.7,
    });

    final choices = decoded is Map ? decoded['choices'] : null;
    final first = choices is List && choices.isNotEmpty ? choices.first : null;
    final message = first is Map ? first['message'] : null;
    final content = message is Map ? message['content'] as String? : null;

    if (content == null || content.trim().isEmpty) return _emptyReply();
    return content.trim();
  }
}

class AnthropicClient extends HttpAiClient {
  AnthropicClient({required String baseUrl, required this.apiKey})
      : super(
          baseUrl: baseUrl,
          displayName: 'Anthropic',
          fallbackBaseUrl: ProviderKind.anthropic.defaultBaseUrl,
          preferHttps: true,
        );

  final String apiKey;

  @override
  Map<String, String> headers() => <String, String>{
        if (apiKey.isNotEmpty) 'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      };

  @override
  Future<List<String>> fetchModels() async => _idsFromData(await getJson('/models'));

  @override
  Future<String> chat({
    required String model,
    required List<Map<String, String>> messages,
  }) async {
    final system = messages
        .where((message) => message['role'] == 'system')
        .map((message) => message['content'] ?? '')
        .join('\n')
        .trim();

    final payload = <String, dynamic>{
      'model': model,
      'max_tokens': 1024,
      'temperature': 0.7,
      'messages': <Map<String, String>>[
        for (final message in messages)
          if (message['role'] != 'system')
            <String, String>{
              'role': message['role'] == 'assistant' ? 'assistant' : 'user',
              'content': message['content'] ?? '',
            },
      ],
    };
    if (system.isNotEmpty) payload['system'] = system;

    final decoded = await postJson('/messages', payload);
    final content = decoded is Map ? decoded['content'] : null;
    final text = content is List
        ? content
            .whereType<Map>()
            .map((block) => block['text'] as String?)
            .whereType<String>()
            .join('\n')
        : null;

    if (text == null || text.trim().isEmpty) return _emptyReply();
    return text.trim();
  }
}
