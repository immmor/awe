import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/awe_state.dart';
import 'glass_card.dart';
import 'model_picker.dart';

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.state,
    required this.compact,
    required this.onOpenSettings,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final AweState state;
  final bool compact;
  final VoidCallback onOpenSettings;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant Composer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  void _submit() {
    final text = widget.controller.text.trim();
    if (text.isEmpty || widget.state.isLoading) return;
    widget.controller.clear();
    widget.state.sendMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final colors = context.awe;
    final canSend = widget.controller.text.trim().isNotEmpty && !state.isLoading;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        widget.compact ? 16 : 32,
        8,
        widget.compact ? 16 : 32,
        widget.compact ? 16 : 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: GlassCard(
            radius: 24,
            opacity: 0.82,
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    hintText: '问 Awe 任何事…',
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.ink,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: () => state.setSection(AweSection.connectors),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.apps_outlined,
                            size: 16,
                            color: colors.muted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ModelPicker(
                      state: state,
                      onOpenSettings: widget.onOpenSettings,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: canSend ? _submit : null,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: canSend ? colors.ink : colors.hairline,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_upward,
                          size: 17,
                          color: canSend ? colors.onInk : colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
