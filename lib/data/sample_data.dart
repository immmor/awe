import 'package:flutter/material.dart';

import '../models/agenda_item.dart';
import '../models/connector.dart';

const List<AppConnector> sampleConnectors = <AppConnector>[
  AppConnector(
    id: 'calendar',
    name: '日历',
    detail: '点击授权读取本机日历',
    scope: '本机日历的今日日程',
    kind: ConnectorKind.calendar,
    icon: Icons.calendar_month_outlined,
    color: Color(0xFF3B73E8),
  ),
  AppConnector(
    id: 'github',
    name: 'GitHub',
    detail: '添加 Personal Access Token',
    scope: '未读通知、仓库与 PR',
    kind: ConnectorKind.github,
    icon: Icons.code,
    color: Color(0xFF2C2C2C),
  ),
  AppConnector(
    id: 'todoist',
    name: 'Todoist',
    detail: '添加 API Token',
    scope: '任务、项目与截止日期',
    kind: ConnectorKind.todoist,
    icon: Icons.check_circle_outline,
    color: Color(0xFFE44332),
  ),
  AppConnector(
    id: 'rss',
    name: 'RSS 订阅',
    detail: '添加 RSS / Atom 地址',
    scope: '最新文章标题与链接',
    kind: ConnectorKind.rss,
    icon: Icons.rss_feed,
    color: Color(0xFFE58A2E),
  ),
  AppConnector(
    id: 'gmail',
    name: 'Gmail',
    detail: '即将支持',
    scope: '邮件摘要与发件人',
    kind: ConnectorKind.planned,
    icon: Icons.mail_outline,
    color: Color(0xFFE5484D),
  ),
  AppConnector(
    id: 'slack',
    name: 'Slack',
    detail: '即将支持',
    scope: '提及、频道与线程摘要',
    kind: ConnectorKind.planned,
    icon: Icons.chat_bubble_outline,
    color: Color(0xFF7B4BC7),
  ),
  AppConnector(
    id: 'notion',
    name: 'Notion',
    detail: '即将支持',
    scope: '页面、文档与任务状态',
    kind: ConnectorKind.planned,
    icon: Icons.description_outlined,
    color: Color(0xFF333333),
  ),
  AppConnector(
    id: 'feishu',
    name: '飞书',
    detail: '即将支持',
    scope: '消息、日历与任务',
    kind: ConnectorKind.planned,
    icon: Icons.forum_outlined,
    color: Color(0xFF3370FF),
  ),
];

const List<AgendaItem> sampleAgenda = <AgendaItem>[
  AgendaItem(
    time: '09:30',
    title: '晨间整理',
    detail: 'Awe 已汇总日历、邮件和消息更新',
    source: 'AWE',
  ),
  AgendaItem(
    time: '10:30',
    title: '产品评审',
    detail: '与 Lin 及产品组 · 设计稿有 3 处新改动',
    source: 'GOOGLE CALENDAR',
  ),
  AgendaItem(
    time: '14:00',
    title: '设计同步',
    detail: '议题已收到 · 待确认验收标准',
    source: 'SLACK',
  ),
  AgendaItem(
    time: '16:30',
    title: '1:1 with Sarah',
    detail: '上次会议留下 2 个待跟进问题',
    source: 'GOOGLE CALENDAR',
  ),
];

const List<String> starterPrompts = <String>[
  '总结今天的会议',
  '有哪些未读邮件？',
  '帮我排一下任务优先级',
];
