import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:awe/app.dart';

void main() {
  testWidgets('awe 工作台显示对话、连接器与 AI 设置', (WidgetTester tester) async {
    await tester.pumpWidget(
      const AweApp(autoInitialize: false, showWelcome: false),
    );

    expect(find.text('AWE / 对话'), findsOneWidget);
    expect(find.text('早上好，蓝鱼。'), findsOneWidget);
    expect(find.byIcon(Icons.blur_on), findsOneWidget);
    expect(find.text('llama3.2'), findsNothing);
    expect(find.textContaining('周二 14:00–17:00'), findsNothing);

    await tester.tap(find.text('连接器'));
    await tester.pump();
    expect(find.text('Google Calendar'), findsOneWidget);
    expect(find.text('已启用'), findsWidgets);

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('AI 设置'), findsOneWidget);
    expect(find.text('添加供应商'), findsOneWidget);

    await tester.tap(find.text('添加供应商'));
    await tester.pumpAndSettle();
    expect(find.text('协议'), findsOneWidget);
    expect(find.text('服务地址'), findsOneWidget);
    expect(find.text('API Key'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('AI 设置'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('AI 设置'), findsNothing);
  });
}
