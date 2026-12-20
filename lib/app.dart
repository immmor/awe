import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'shell.dart';
import 'state/awe_state.dart';
import 'widgets/welcome_animation.dart';

class AweApp extends StatefulWidget {
  const AweApp({
    super.key,
    this.autoInitialize = true,
    this.showWelcome = true,
  });

  final bool autoInitialize;
  final bool showWelcome;

  @override
  State<AweApp> createState() => _AweAppState();
}

class _AweAppState extends State<AweApp> {
  late final AweState _state;
  late bool _welcomeVisible;

  @override
  void initState() {
    super.initState();
    _state = AweState();
    _welcomeVisible = widget.showWelcome;
    if (widget.autoInitialize) _state.initialize();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'awe — AI 个人助理',
          debugShowCheckedModeBanner: false,
          theme: buildAweTheme(),
          darkTheme: buildAweTheme(dark: true),
          themeMode: _state.isDark ? ThemeMode.dark : ThemeMode.light,
          home: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AweShell(state: _state),
              if (_welcomeVisible)
                AweWelcome(
                  onDone: () => setState(() => _welcomeVisible = false),
                ),
            ],
          ),
        );
      },
    );
  }
}
