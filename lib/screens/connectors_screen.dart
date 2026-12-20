import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/connector.dart';
import '../state/awe_state.dart';
import '../widgets/connector_card.dart';
import '../widgets/connector_config_dialog.dart';

class ConnectorsScreen extends StatelessWidget {
  const ConnectorsScreen({super.key, required this.state, required this.compact});

  final AweState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final horizontal = compact ? 16.0 : 32.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontal, compact ? 18 : 28, horizontal, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '连接器',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1.1,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '本机直连各服务读取只读摘要；仅启用的连接器会作为上下文发送给模型，配置保存在本机偏好设置中。',
                style: TextStyle(fontSize: 14, color: colors.muted, height: 1.6),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 900
                      ? 4
                      : constraints.maxWidth >= 640
                          ? 3
                          : constraints.maxWidth >= 420
                              ? 2
                              : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.connectors.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisExtent: 184,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final connector = state.connectors[index];
                      return ConnectorCard(
                        connector: connector,
                        onToggle: () => state.setConnectorEnabled(
                          connector.id,
                          !connector.enabled,
                        ),
                        onConfigure: () {
                          if (connector.kind == ConnectorKind.calendar) {
                            state.configureConnector(
                              connector.id,
                              const <String, String>{'native': 'true'},
                            );
                          } else {
                            showConnectorConfigDialog(context, state, connector);
                          }
                        },
                        onRefresh: () => state.refreshConnector(connector.id),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
