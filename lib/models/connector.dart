import 'package:flutter/material.dart';

/// 连接器类型。`planned` 表示尚未接入的占位卡片。
enum ConnectorKind { calendar, github, todoist, rss, planned }

class AppConnector {
  const AppConnector({
    required this.id,
    required this.name,
    required this.detail,
    required this.scope,
    required this.icon,
    required this.color,
    required this.kind,
    this.enabled = false,
    this.config = const <String, String>{},
    this.summary = '',
    this.context = '',
    this.error = '',
    this.busy = false,
    this.lastSynced,
  });

  final String id;
  final String name;

  /// 未配置时的提示文案。
  final String detail;
  final String scope;
  final IconData icon;
  final Color color;
  final ConnectorKind kind;
  final bool enabled;

  /// 连接的字段配置，例如 `{'url': ...}` 或 `{'token': ...}`。
  final Map<String, String> config;
  final String summary;
  final String context;
  final String error;
  final bool busy;
  final DateTime? lastSynced;

  bool get isSupported => kind != ConnectorKind.planned;

  bool get isConfigured =>
      isSupported && config.values.any((value) => value.trim().isNotEmpty);

  /// 卡片上展示的状态文案：错误 > 实时摘要 > 配置提示。
  String get displayDetail {
    if (!isSupported) return '即将支持';
    if (error.isNotEmpty) return error;
    if (summary.isNotEmpty) return summary;
    return detail;
  }

  AppConnector copyWith({
    bool? enabled,
    Map<String, String>? config,
    String? summary,
    String? context,
    String? error,
    bool? busy,
    DateTime? lastSynced,
    bool clearSynced = false,
  }) {
    return AppConnector(
      id: id,
      name: name,
      detail: detail,
      scope: scope,
      icon: icon,
      color: color,
      kind: kind,
      enabled: enabled ?? this.enabled,
      config: config ?? this.config,
      summary: summary ?? this.summary,
      context: context ?? this.context,
      error: error ?? this.error,
      busy: busy ?? this.busy,
      lastSynced: clearSynced ? null : (lastSynced ?? this.lastSynced),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'enabled': enabled,
        'config': config,
        'summary': summary,
        'context': context,
        'lastSynced': lastSynced?.toIso8601String(),
      };
}
