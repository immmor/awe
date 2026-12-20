import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ai_client.dart';
import '../core/connector_service.dart';
import '../data/sample_data.dart';
import '../models/ai_provider.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../models/connector.dart';
import '../models/memory_item.dart';

enum AweSection { chat, connectors, memory, today }

enum AiConnectionStatus { unknown, online, offline }

class AweState extends ChangeNotifier {
  AweState() {
    _activeSessionId = _sessions.first.id;
  }

  static const String _providersKey = 'awe.providers';
  static const String _activeKey = 'awe.activeProvider';
  static const String _connectorsKey = 'awe.connectors';
  static const String _sessionsKey = 'awe.sessions';
  static const String _activeSessionKey = 'awe.activeSession';
  static const String _memoriesKey = 'awe.memories';

  final ConnectorService _connectorService = ConnectorService();

  final List<ChatSession> _sessions = <ChatSession>[ChatSession.create()];
  final List<MemoryItem> _memories = <MemoryItem>[];
  final List<AppConnector> _connectors = List<AppConnector>.of(sampleConnectors);
  final List<AiProvider> _providers = <AiProvider>[AiProvider.defaultOllama];

  String _activeProviderId = AiProvider.defaultOllama.id;
  late String _activeSessionId;
  List<String> _models = <String>[];
  AweSection _section = AweSection.chat;
  AiConnectionStatus _status = AiConnectionStatus.unknown;
  bool _dark = false;
  bool _isLoading = false;
  String? _error;
  int _nextId = 0;

  ChatSession get _activeSession => _sessions.firstWhere(
        (session) => session.id == _activeSessionId,
        orElse: () => _sessions.first,
      );

  List<ChatMessage> get messages =>
      List<ChatMessage>.unmodifiable(_activeSession.messages);
  List<ChatSession> get sessions => List<ChatSession>.unmodifiable(_sessions);
  List<MemoryItem> get memories => List<MemoryItem>.unmodifiable(_memories);
  List<AppConnector> get connectors => List<AppConnector>.unmodifiable(_connectors);
  List<AiProvider> get providers => List<AiProvider>.unmodifiable(_providers);
  List<String> get models => List<String>.unmodifiable(_models);
  AweSection get section => _section;
  AiConnectionStatus get status => _status;
  bool get isDark => _dark;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get enabledCount => _connectors.where((connector) => connector.enabled).length;

  AiProvider get activeProvider => _providers.firstWhere(
        (provider) => provider.id == _activeProviderId,
        orElse: () => _providers.first,
      );

  String get activeProviderId => activeProvider.id;
  String get activeSessionId => _activeSession.id;
  String get providerLabel => activeProvider.name;
  String get baseUrl => activeProvider.baseUrl;
  String get model => activeProvider.model;

  bool get isOnline => _status == AiConnectionStatus.online;

  Future<void> initialize() async {
    await _restoreProviders();
    await _restoreConnectors();
    await _restoreMemories();
    await _restoreSessions();
    await refreshModels();
    unawaited(refreshConnectors());
  }

  Future<void> refreshModels() async {
    final provider = activeProvider;
    final client = createAiClient(provider);
    try {
      final models = await client.fetchModels();
      _models = models;
      final adoptModel = provider.model.trim().isEmpty ||
          (provider.kind == ProviderKind.ollama &&
              models.isNotEmpty &&
              !models.contains(provider.model));
      if (adoptModel && models.isNotEmpty) {
        final index = _providers.indexWhere((item) => item.id == provider.id);
        if (index != -1) {
          _providers[index] = provider.copyWith(model: models.first);
        }
      }
      _status = AiConnectionStatus.online;
      _error = null;
    } catch (error) {
      _status = AiConnectionStatus.offline;
      _error = '无法连接 ${provider.name}（${provider.baseUrl}）：${_errorText(error)}';
    } finally {
      client.close();
      _persistProviders();
      notifyListeners();
    }
  }

  /// 拉取指定供应商的模型列表，供设置弹窗“测试连接”使用。
  Future<List<String>> fetchModelsFor(AiProvider provider) async {
    final client = createAiClient(provider);
    try {
      return await client.fetchModels();
    } finally {
      client.close();
    }
  }

  void addProvider(AiProvider provider) {
    _providers.add(provider);
    _activeProviderId = provider.id;
    _resetConnection();
    _persistProviders();
    notifyListeners();
    unawaited(refreshModels());
  }

  void updateProvider(AiProvider provider) {
    final index = _providers.indexWhere((item) => item.id == provider.id);
    if (index == -1) return;

    _providers[index] = provider;
    _persistProviders();

    if (provider.id == _activeProviderId) {
      _resetConnection();
      notifyListeners();
      unawaited(refreshModels());
    } else {
      notifyListeners();
    }
  }

  void deleteProvider(String id) {
    if (_providers.length <= 1) return;

    final wasActive = id == _activeProviderId;
    _providers.removeWhere((provider) => provider.id == id);
    if (wasActive) {
      _activeProviderId = _providers.first.id;
      _resetConnection();
    }
    _persistProviders();
    notifyListeners();
    if (wasActive) unawaited(refreshModels());
  }

  void setActiveProvider(String id) {
    if (id == _activeProviderId) return;
    if (!_providers.any((provider) => provider.id == id)) return;

    _activeProviderId = id;
    _resetConnection();
    _persistProviders();
    notifyListeners();
    unawaited(refreshModels());
  }

  void setActiveModel(String model) {
    final value = model.trim();
    if (value.isEmpty) return;

    final provider = activeProvider;
    if (provider.model == value) return;

    final index = _providers.indexWhere((item) => item.id == provider.id);
    if (index == -1) return;

    _providers[index] = provider.copyWith(model: value);
    _persistProviders();
    notifyListeners();
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isLoading) return;

    final provider = activeProvider;
    final session = _activeSession;
    final sessionId = session.id;
    final isFirstUserMessage =
        !session.messages.any((item) => item.role == MessageRole.user);
    final title = session.title == ChatSession.defaultTitle && isFirstUserMessage
        ? _titleFrom(text)
        : session.title;

    _replaceSession(
      session.copyWith(
        title: title,
        updatedAt: DateTime.now(),
        messages: <ChatMessage>[
          ...session.messages,
          ChatMessage(
            id: _nextId++,
            role: MessageRole.user,
            text: text,
            time: _nowLabel(),
          ),
        ],
      ),
    );
    _isLoading = true;
    _error = null;
    notifyListeners();

    final client = createAiClient(provider);
    try {
      final reply = await client.chat(
        model: provider.model,
        messages: _requestMessages(_sessionById(sessionId) ?? session),
      );
      _appendMessage(
        sessionId,
        ChatMessage(
          id: _nextId++,
          role: MessageRole.assistant,
          text: reply,
          time: _nowLabel(),
          providerLabel: provider.name,
          sources: _enabledNames(),
        ),
      );
      _status = AiConnectionStatus.online;
    } catch (error) {
      final message = '连接 ${provider.name} 失败：${_errorText(error)}\n'
          '请确认服务地址与 API Key 正确，且模型 ${provider.model} 可用。';
      _appendMessage(
        sessionId,
        ChatMessage(
          id: _nextId++,
          role: MessageRole.assistant,
          text: message,
          time: _nowLabel(),
          isError: true,
        ),
      );
      _status = AiConnectionStatus.offline;
      _error = message;
    } finally {
      client.close();
      _isLoading = false;
      notifyListeners();
    }
  }

  void askAboutFocusBlock() {
    sendMessage('请帮我规划今天 10:00–10:20 的产品评审准备，并给出一条简短提醒文案。');
  }

  void setConnectorEnabled(String id, bool enabled) {
    final index = _connectors.indexWhere((connector) => connector.id == id);
    if (index == -1) return;

    final connector = _connectors[index];
    if (!connector.isSupported || !connector.isConfigured || connector.busy) return;

    _connectors[index] = connector.copyWith(enabled: enabled);
    _persistConnectors();
    notifyListeners();

    if (enabled && connector.context.isEmpty) {
      unawaited(refreshConnector(id));
    }
  }

  /// 保存配置并立即拉取一次；返回是否连接成功。
  Future<bool> configureConnector(String id, Map<String, String> config) async {
    final index = _connectors.indexWhere((connector) => connector.id == id);
    if (index == -1) return false;

    final connector = _connectors[index];
    final cleaned = <String, String>{
      for (final entry in config.entries)
        if (entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
    };

    final updated = connector.copyWith(config: cleaned, busy: true, error: '');
    _connectors[index] = updated;
    notifyListeners();

    try {
      final result = await _connectorService.fetch(updated);
      _connectors[index] = updated.copyWith(
        busy: false,
        enabled: true,
        summary: result.summary,
        context: result.context,
        error: '',
        lastSynced: DateTime.now(),
      );
      _persistConnectors();
      notifyListeners();
      return true;
    } catch (error) {
      _connectors[index] = updated.copyWith(
        busy: false,
        enabled: false,
        summary: '',
        context: '',
        error: _connectorError(error),
      );
      _persistConnectors();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshConnector(String id) async {
    final index = _connectors.indexWhere((connector) => connector.id == id);
    if (index == -1) return;

    final connector = _connectors[index];
    if (!connector.isConfigured || connector.busy) return;

    _connectors[index] = connector.copyWith(busy: true, error: '');
    notifyListeners();

    try {
      final result = await _connectorService.fetch(connector);
      _connectors[index] = connector.copyWith(
        busy: false,
        summary: result.summary,
        context: result.context,
        error: '',
        lastSynced: DateTime.now(),
      );
    } catch (error) {
      _connectors[index] = connector.copyWith(
        busy: false,
        error: _connectorError(error),
      );
    }
    _persistConnectors();
    notifyListeners();
  }

  Future<void> refreshConnectors() async {
    final ids = _connectors
        .where((connector) => connector.enabled && connector.isConfigured)
        .map((connector) => connector.id)
        .toList();
    await Future.wait(ids.map(refreshConnector));
  }

  void clearConnector(String id) {
    final index = _connectors.indexWhere((connector) => connector.id == id);
    if (index == -1) return;

    _connectors[index] = _connectors[index].copyWith(
      enabled: false,
      config: const <String, String>{},
      summary: '',
      context: '',
      error: '',
      busy: false,
      clearSynced: true,
    );
    _persistConnectors();
    notifyListeners();
  }

  void setSection(AweSection section) {
    if (_section == section) return;
    _section = section;
    notifyListeners();
  }

  void toggleTheme() {
    _dark = !_dark;
    notifyListeners();
  }

  String createSession() {
    final current = _activeSession;
    if (current.messages.isEmpty) {
      _error = null;
      notifyListeners();
      return current.id;
    }

    final session = ChatSession.create();
    _sessions.insert(0, session);
    _activeSessionId = session.id;
    _error = null;
    unawaited(_persistSessions());
    notifyListeners();
    return session.id;
  }

  void selectSession(String id) {
    if (id == _activeSessionId || _sessionById(id) == null) return;
    _activeSessionId = id;
    _error = null;
    unawaited(_persistSessions());
    notifyListeners();
  }

  void renameSession(String id, String rawTitle) {
    final title = rawTitle.trim();
    final session = _sessionById(id);
    if (title.isEmpty || session == null || session.title == title) return;
    _replaceSession(session.copyWith(title: title));
    notifyListeners();
  }

  void deleteSession(String id) {
    final index = _sessions.indexWhere((session) => session.id == id);
    if (index == -1) return;
    if (_sessions.length == 1) {
      clearChat();
      return;
    }

    _sessions.removeAt(index);
    if (_activeSessionId == id) _activeSessionId = _sessions.first.id;
    _error = null;
    unawaited(_persistSessions());
    notifyListeners();
  }

  void clearChat() {
    final session = _activeSession;
    _replaceSession(
      session.copyWith(
        title: ChatSession.defaultTitle,
        updatedAt: DateTime.now(),
        messages: const <ChatMessage>[],
      ),
    );
    _error = null;
    notifyListeners();
  }

  void addMemory(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;
    _memories.add(MemoryItem.create(text));
    unawaited(_persistMemories());
    notifyListeners();
  }

  void updateMemory(String id, String rawText) {
    final text = rawText.trim();
    final index = _memories.indexWhere((memory) => memory.id == id);
    if (text.isEmpty || index == -1) return;
    _memories[index] = _memories[index].copyWith(text: text);
    unawaited(_persistMemories());
    notifyListeners();
  }

  void deleteMemory(String id) {
    if (_memories.every((memory) => memory.id != id)) return;
    _memories.removeWhere((memory) => memory.id == id);
    unawaited(_persistMemories());
    notifyListeners();
  }

  void setMemoryEnabled(String id, bool enabled) {
    final index = _memories.indexWhere((memory) => memory.id == id);
    if (index == -1 || _memories[index].enabled == enabled) return;
    _memories[index] = _memories[index].copyWith(enabled: enabled);
    unawaited(_persistMemories());
    notifyListeners();
  }

  ChatSession? _sessionById(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  void _replaceSession(ChatSession session) {
    final index = _sessions.indexWhere((item) => item.id == session.id);
    if (index == -1) return;
    _sessions[index] = session;
    unawaited(_persistSessions());
  }

  void _appendMessage(String sessionId, ChatMessage message) {
    final session = _sessionById(sessionId);
    if (session == null) return;
    _replaceSession(
      session.copyWith(
        updatedAt: DateTime.now(),
        messages: <ChatMessage>[...session.messages, message],
      ),
    );
  }

  String _titleFrom(String text) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.length <= 18) return clean;
    return '${clean.substring(0, 18)}…';
  }

  void dismissError() {
    _error = null;
    notifyListeners();
  }

  void _resetConnection() {
    _models = <String>[];
    _status = AiConnectionStatus.unknown;
    _error = null;
  }

  Future<void> _restoreProviders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_providersKey);
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final restored = <AiProvider>[];
      for (final item in decoded) {
        if (item is Map) {
          restored.add(AiProvider.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      if (restored.isEmpty) return;

      _providers
        ..clear()
        ..addAll(restored);

      final active = prefs.getString(_activeKey);
      _activeProviderId = restored.any((provider) => provider.id == active)
          ? active!
          : restored.first.id;
    } catch (_) {
      // 配置损坏时回退到默认供应商。
    }
  }

  Future<void> _persistProviders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _providersKey,
        jsonEncode(<Map<String, dynamic>>[
          for (final provider in _providers) provider.toJson(),
        ]),
      );
      await prefs.setString(_activeKey, _activeProviderId);
    } catch (_) {
      // 持久化失败不影响当前会话。
    }
  }

  Future<void> _restoreConnectors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_connectorsKey);
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final states = <String, Map<String, dynamic>>{};
      for (final item in decoded) {
        if (item is Map && item['id'] is String) {
          states[item['id'] as String] = Map<String, dynamic>.from(item);
        }
      }

      for (var index = 0; index < _connectors.length; index++) {
        final state = states[_connectors[index].id];
        if (state == null) continue;

        final config = <String, String>{};
        final rawConfig = state['config'];
        if (rawConfig is Map) {
          for (final entry in rawConfig.entries) {
            if (entry.value is String) config['${entry.key}'] = entry.value as String;
          }
        }

        _connectors[index] = _connectors[index].copyWith(
          enabled: state['enabled'] == true,
          config: config,
          summary: state['summary'] as String? ?? '',
          context: state['context'] as String? ?? '',
          lastSynced: DateTime.tryParse(state['lastSynced'] as String? ?? ''),
        );
      }
    } catch (_) {
      // 配置损坏时回退到默认连接器列表。
    }
  }

  Future<void> _persistConnectors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _connectorsKey,
        jsonEncode(<Map<String, dynamic>>[
          for (final connector in _connectors)
            if (connector.isSupported) connector.toJson(),
        ]),
      );
    } catch (_) {
      // 持久化失败不影响当前会话。
    }
  }

  Future<void> _restoreSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionsKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final restored = <ChatSession>[];
          for (final item in decoded) {
            if (item is Map) {
              restored.add(ChatSession.fromJson(Map<String, dynamic>.from(item)));
            }
          }
          if (restored.isNotEmpty) {
            _sessions
              ..clear()
              ..addAll(restored);
          }
        }
      }

      final active = prefs.getString(_activeSessionKey);
      _activeSessionId =
          _sessions.any((session) => session.id == active) ? active! : _sessions.first.id;

      for (final session in _sessions) {
        for (final message in session.messages) {
          if (message.id >= _nextId) _nextId = message.id + 1;
        }
      }
    } catch (_) {
      _activeSessionId = _sessions.first.id;
    }
  }

  Future<void> _persistSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _sessionsKey,
        jsonEncode(<Map<String, dynamic>>[
          for (final session in _sessions) session.toJson(),
        ]),
      );
      await prefs.setString(_activeSessionKey, _activeSessionId);
    } catch (_) {
      // 持久化失败不影响当前会话。
    }
  }

  Future<void> _restoreMemories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_memoriesKey);
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final restored = <MemoryItem>[];
      for (final item in decoded) {
        if (item is Map) {
          restored.add(MemoryItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      _memories
        ..clear()
        ..addAll(restored.where((memory) => memory.text.isNotEmpty));
    } catch (_) {
      // 配置损坏时忽略长期记忆。
    }
  }

  Future<void> _persistMemories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _memoriesKey,
        jsonEncode(<Map<String, dynamic>>[
          for (final memory in _memories) memory.toJson(),
        ]),
      );
    } catch (_) {
      // 持久化失败不影响当前会话。
    }
  }

  List<Map<String, String>> _requestMessages(ChatSession session) {
    return <Map<String, String>>[
      <String, String>{'role': 'system', 'content': _systemPrompt()},
      for (final message in session.messages.where((item) => !item.isError))
        <String, String>{
          'role': message.role == MessageRole.user ? 'user' : 'assistant',
          'content': message.text,
        },
    ];
  }

  String _systemPrompt() {
    final data = _connectorData();
    final memories = _memoryData();

    return '你是 Awe，一个简洁、结构化、主动的中文个人助理。\n'
        '${memories.isEmpty ? '用户暂无长期记忆。' : '以下是用户明确要求记住的长期记忆。除非与当前指令冲突，否则优先遵守，不要重复追问这些信息：\n$memories'}\n'
        '${data.isEmpty ? '当前没有可用的连接器数据。' : '以下是用户本机连接器提供的真实数据，可能已经过期；可以据此回答，但不要编造未列出的内容：\n$data'}\n'
        '回答要求：使用中文；优先用短要点；需要步骤时编号；引用连接器数据时说明来源；不确定时明确说明。';
  }

  String _memoryData() {
    return _memories
        .where((memory) => memory.enabled && memory.text.isNotEmpty)
        .map((memory) => '- ${memory.text}')
        .join('\n');
  }

  String _connectorData() {
    return _connectors
        .where(
          (connector) =>
              connector.enabled &&
              connector.isConfigured &&
              (connector.context.isNotEmpty || connector.summary.isNotEmpty),
        )
        .map(
          (connector) =>
              '### ${connector.name}\n${connector.context.isNotEmpty ? connector.context : connector.summary}',
        )
        .join('\n\n');
  }

  List<String> _enabledNames() {
    return _connectors
        .where((connector) => connector.enabled && connector.isConfigured)
        .map((connector) => connector.name)
        .take(4)
        .toList();
  }

  String _connectorError(Object error) {
    if (error is ConnectorException) return error.message;
    if (error is SocketException) return '无法连接网络，请检查网络或代理设置';
    return error.toString();
  }

  String _nowLabel() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _errorText(Object error) {
    if (error is AiException) return error.message;
    if (error is SocketException) {
      final host = error.address?.host ?? baseUrl;
      return '无法访问 $host:${error.port}。请确认服务已启动，'
          '且 macOS 沙盒已开启「网络客户端」权限。';
    }
    return error.toString();
  }
}
