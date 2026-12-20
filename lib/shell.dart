import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/chat_screen.dart';
import 'screens/connectors_screen.dart';
import 'screens/memory_screen.dart';
import 'screens/today_screen.dart';
import 'state/awe_state.dart';
import 'widgets/ai_settings_dialog.dart';
import 'widgets/common.dart';
import 'widgets/context_rail.dart';
import 'widgets/sidebar.dart';
import 'widgets/top_bar.dart';

class AweShell extends StatefulWidget {
  const AweShell({super.key, required this.state});

  final AweState state;

  @override
  State<AweShell> createState() => _AweShellState();
}

class _AweShellState extends State<AweShell> {
  AweState get _state => widget.state;

  void _openSettings() {
    showDialog<void>(
      context: context,
      builder: (_) => AiSettingsDialog(state: _state),
    );
  }

  Widget _buildBody({required bool compact}) {
    return switch (_state.section) {
      AweSection.chat => ChatScreen(
            state: _state,
            compact: compact,
            onOpenSettings: _openSettings,
          ),
      AweSection.connectors => ConnectorsScreen(state: _state, compact: compact),
      AweSection.memory => MemoryScreen(state: _state, compact: compact),
      AweSection.today => TodayScreen(compact: compact),
    };
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showSidebar = width >= 720;
    final showRail = width >= 1120;
    final colors = context.awe;

    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[colors.gradientStart, colors.gradientEnd],
              ),
            ),
            child: Stack(
              children: <Widget>[
                const BackgroundOrbs(),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: aweMinWidth,
                      minHeight: aweMinHeight,
                    ),
                    child: SafeArea(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (showSidebar)
                            SizedBox(
                              width: 246,
                              child: Sidebar(
                                state: _state,
                                onOpenSettings: _openSettings,
                              ),
                            ),
                          Expanded(
                            child: Column(
                              children: <Widget>[
                                TopBar(
                                  state: _state,
                                  compact: !showSidebar,
                                  onOpenSettings: _openSettings,
                                ),
                                Expanded(
                                  child: _buildBody(compact: !showSidebar),
                                ),
                              ],
                            ),
                          ),
                          if (showRail)
                            SizedBox(
                              width: 320,
                              child: ContextRail(
                                state: _state,
                                onOpenSettings: _openSettings,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
