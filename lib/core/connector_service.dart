import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../models/connector.dart';

class ConnectorException implements Exception {
  const ConnectorException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ConnectorResult {
  const ConnectorResult({required this.summary, required this.context});

  final String summary;
  final String context;
}

/// 直连各家服务的只读连接器：只拉取摘要，不做任何写操作。
class ConnectorService {
  static const Duration _timeout = Duration(seconds: 20);
  static const MethodChannel _calendarChannel = MethodChannel('awe/calendar');

  Future<ConnectorResult> fetch(AppConnector connector) {
    return switch (connector.kind) {
      ConnectorKind.calendar => _calendar(),
      ConnectorKind.github => _github(connector.config['token'] ?? ''),
      ConnectorKind.todoist => _todoist(connector.config['token'] ?? ''),
      ConnectorKind.rss => _rss(connector.config['url'] ?? ''),
      ConnectorKind.planned => throw const ConnectorException('该连接器暂未接入'),
    };
  }

  Future<ConnectorResult> _github(String token) async {
    final clean = token.trim();
    if (clean.isEmpty) throw const ConnectorException('请先填写 GitHub Token');

    final body = await _getText(
      'https://api.github.com/notifications?per_page=20&all=false',
      headers: <String, String>{
        'Authorization': 'Bearer $clean',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
      },
    );

    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const ConnectorException('GitHub 返回了无法识别的内容');
    }
    final items = decoded.whereType<Map>().toList();
    if (items.isEmpty) {
      return const ConnectorResult(
        summary: '没有未读通知',
        context: 'GitHub：当前没有未读通知。',
      );
    }

    final lines = <String>[];
    for (final item in items.take(10)) {
      final subject = item['subject'] is Map
          ? Map<String, dynamic>.from(item['subject'] as Map)
          : const <String, dynamic>{};
      final repo = item['repository'] is Map
          ? (item['repository'] as Map)['full_name']
          : null;
      final title = subject['title'];
      if (title is String && title.isNotEmpty) {
        final type = subject['type'] is String ? subject['type'] as String : '通知';
        lines.add('- [$repo] $title（$type）');
      }
    }

    final latest = items.first['subject'] is Map
        ? (items.first['subject'] as Map)['title']
        : null;
    final summary = latest is String && latest.isNotEmpty
        ? '${items.length} 条未读 · $latest'
        : '${items.length} 条未读通知';

    return ConnectorResult(
      summary: summary,
      context: 'GitHub 未读通知（${items.length} 条）：\n${lines.join('\n')}',
    );
  }

  Future<ConnectorResult> _todoist(String token) async {
    final clean = token.trim();
    if (clean.isEmpty) throw const ConnectorException('请先填写 Todoist Token');

    final headers = <String, String>{'Authorization': 'Bearer $clean'};
    dynamic decoded;
    try {
      decoded = jsonDecode(
        await _getText('https://api.todoist.com/api/v1/tasks', headers: headers),
      );
    } on ConnectorException catch (error) {
      if (!error.message.contains('404') && !error.message.contains('410')) rethrow;
      decoded = jsonDecode(
        await _getText('https://api.todoist.com/rest/v2/tasks', headers: headers),
      );
    }

    final raw = decoded is Map ? decoded['results'] : decoded;
    if (raw is! List) {
      throw const ConnectorException('Todoist 返回了无法识别的内容');
    }
    final tasks = raw.whereType<Map>().toList();
    if (tasks.isEmpty) {
      return const ConnectorResult(
        summary: '没有待办任务',
        context: 'Todoist：当前没有未完成任务。',
      );
    }

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    var overdue = 0;
    final entries = <(DateTime, String)>[];

    for (final task in tasks) {
      final content = task['content'] is String ? task['content'] as String : '';
      if (content.isEmpty) continue;
      final due = task['due'] is Map
          ? Map<String, dynamic>.from(task['due'] as Map)
          : const <String, dynamic>{};
      final dueDate = due['date'] is String ? DateTime.tryParse(due['date'] as String) : null;
      final dueLabel = due['string'] is String ? due['string'] as String : '';
      if (dueDate != null && dueDate.isBefore(todayDate)) overdue++;
      final suffix = dueLabel.isNotEmpty ? '（$dueLabel）' : '';
      entries.add((
        dueDate ?? DateTime(9999),
        '- $content$suffix',
      ));
    }
    entries.sort((a, b) => a.$1.compareTo(b.$1));

    final lines = entries.take(10).map((entry) => entry.$2).join('\n');
    final summary = overdue > 0
        ? '${tasks.length} 项待办 · $overdue 项逾期'
        : '${tasks.length} 项待办';

    return ConnectorResult(
      summary: summary,
      context: 'Todoist 待办（${tasks.length} 项，按截止时间排序）：\n$lines',
    );
  }

  Future<ConnectorResult> _calendar() async {
    if (!Platform.isMacOS) {
      throw const ConnectorException('系统日历授权目前仅支持 macOS');
    }

    List<dynamic> raw;
    try {
      raw = await _calendarChannel.invokeMethod<List<dynamic>>('todayEvents') ??
          const <dynamic>[];
    } on MissingPluginException {
      throw const ConnectorException('当前构建未包含日历通道，请重新构建应用');
    } on PlatformException catch (error) {
      throw ConnectorException(error.message ?? '无法访问系统日历');
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final events = <_CalendarEvent>[];
    for (final item in raw.whereType<Map>()) {
      final start = DateTime.tryParse('${item['start'] ?? ''}')?.toLocal();
      if (start == null || !_isSameDay(start, today)) continue;
      final title = item['title'];
      events.add(
        _CalendarEvent(
          title: title is String && title.isNotEmpty ? title : '未命名日程',
          start: start,
          location: item['location'] is String ? item['location'] as String : '',
          allDay: item['allDay'] == true,
        ),
      );
    }
    events.sort((a, b) => a.start.compareTo(b.start));

    if (events.isEmpty) {
      return const ConnectorResult(
        summary: '今天暂无日程',
        context: '日历：今天没有安排任何日程。',
      );
    }

    final lines = <String>[];
    for (final event in events) {
      final time = event.allDay ? '全天' : _hhmm(event.start);
      final place = event.location.isEmpty ? '' : ' @ ${event.location}';
      lines.add('- $time ${event.title}$place');
    }

    final next = events.firstWhere(
      (event) => !event.allDay && event.start.isAfter(now),
      orElse: () => events.first,
    );
    final nextTime = next.allDay ? '全天' : _hhmm(next.start);

    return ConnectorResult(
      summary: '${events.length} 个日程 · $nextTime ${next.title}',
      context: '日历（${_dateLabel(today)}）：\n${lines.join('\n')}',
    );
  }

  Future<ConnectorResult> _rss(String url) async {
    final clean = url.trim();
    if (clean.isEmpty) throw const ConnectorException('请先填写 RSS 地址');

    final text = await _getText(clean);
    final matches = RegExp(
      r'<(item|entry)[\s>]([\s\S]*?)</\1>',
      caseSensitive: false,
    ).allMatches(text);

    final entries = <(String, String, String)>[];
    for (final match in matches) {
      final block = match.group(2) ?? '';
      final title = _xmlText(block, 'title');
      if (title.isEmpty) continue;
      final link = _xmlLink(block);
      final date = _xmlText(block, 'pubDate').isNotEmpty
          ? _xmlText(block, 'pubDate')
          : _xmlText(block, 'updated');
      entries.add((title, link, date));
    }

    if (entries.isEmpty) {
      throw const ConnectorException('没有解析到文章，请确认地址是 RSS / Atom');
    }

    final lines = <String>[];
    for (final entry in entries.take(5)) {
      final suffix = entry.$3.isEmpty ? '' : '（${_shortDate(entry.$3)}）';
      lines.add('- ${entry.$1}$suffix');
    }

    return ConnectorResult(
      summary: '${entries.length} 篇 · 最新：${entries.first.$1}',
      context: 'RSS 最新文章：\n${lines.join('\n')}',
    );
  }

  Future<String> _getText(
    String url, {
    Map<String, String> headers = const <String, String>{},
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw const ConnectorException('地址无效，请填写完整的 http(s) 地址');
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw const ConnectorException('只支持 http / https 地址');
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..userAgent = 'awe/1.0';
    try {
      final request = await client.getUrl(uri);
      headers.forEach(request.headers.set);
      final response = await request.close().timeout(_timeout);
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ConnectorException(_httpError(response.statusCode));
      }
      return body;
    } on ConnectorException {
      rethrow;
    } on TimeoutException {
      throw const ConnectorException('请求超时，请检查网络');
    } on SocketException {
      throw const ConnectorException('无法连接网络，请检查网络或代理设置');
    } on HandshakeException {
      throw const ConnectorException('HTTPS 握手失败，请检查证书或代理');
    } finally {
      client.close(force: true);
    }
  }

  String _httpError(int status) {
    if (status == 401 || status == 403) return '鉴权失败（HTTP $status），请检查 Token 权限';
    if (status == 404) return '地址不存在（HTTP 404）';
    if (status == 410) return '接口已下线（HTTP 410）';
    if (status == 429) return '请求过于频繁（HTTP 429），请稍后再试';
    return '请求失败（HTTP $status）';
  }

  bool _isSameDay(DateTime value, DateTime day) =>
      value.year == day.year && value.month == day.month && value.day == day.day;

  String _hhmm(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  String _dateLabel(DateTime value) =>
      '${value.month} 月 ${value.day} 日';

  String _xmlText(String block, String tag) {
    final match = RegExp(
      '<$tag(?:\\s[^>]*)?>([\\s\\S]*?)</$tag>',
      caseSensitive: false,
    ).firstMatch(block);
    if (match == null) return '';
    return _cleanXml(match.group(1) ?? '');
  }

  String _xmlLink(String block) {
    final child = _xmlText(block, 'link');
    if (child.isNotEmpty) return child;
    final match = RegExp(
      r'<link[^>]*href="([^"]+)"',
      caseSensitive: false,
    ).firstMatch(block);
    return match?.group(1)?.trim() ?? '';
  }

  String _cleanXml(String raw) {
    var text = raw;
    text = text.replaceAllMapped(
      RegExp(r'<!\[CDATA\[([\s\S]*?)\]\]>'),
      (match) => match.group(1) ?? '',
    );
    text = text.replaceAll(RegExp(r'<[^>]+>'), ' ');
    const entities = <String, String>{
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#39;': "'",
      '&apos;': "'",
      '&nbsp;': ' ',
    };
    entities.forEach((key, value) => text = text.replaceAll(key, value));
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _shortDate(String raw) {
    final cleaned = raw.trim();
    final parsed = DateTime.tryParse(cleaned) ?? _tryHttpDate(cleaned);
    if (parsed == null) return cleaned.length > 16 ? cleaned.substring(0, 16) : cleaned;
    final local = parsed.toLocal();
    return '${local.month}/${local.day} ${_hhmm(local)}';
  }

  DateTime? _tryHttpDate(String raw) {
    try {
      return HttpDate.parse(raw);
    } catch (_) {
      return null;
    }
  }
}

class _CalendarEvent {
  const _CalendarEvent({
    required this.title,
    required this.start,
    required this.location,
    required this.allDay,
  });

  final String title;
  final DateTime start;
  final String location;
  final bool allDay;
}
