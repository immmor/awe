import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/connector.dart';
import '../state/awe_state.dart';

Future<void> showConnectorConfigDialog(
  BuildContext context,
  AweState state,
  AppConnector connector,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => ConnectorConfigDialog(
      state: state,
      connector: connector,
    ),
  );
}

class ConnectorConfigDialog extends StatefulWidget {
  const ConnectorConfigDialog({
    super.key,
    required this.state,
    required this.connector,
  });

  final AweState state;
  final AppConnector connector;

  @override
  State<ConnectorConfigDialog> createState() => _ConnectorConfigDialogState();
}

class _ConnectorConfigDialogState extends State<ConnectorConfigDialog> {
  late final _ConnectorField _field = _fieldFor(widget.connector.kind);
  late final TextEditingController _controller = TextEditingController(
    text: widget.connector.config[_field.key] ?? '',
  );
  late bool _obscured = _field.obscure;
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = '请填写${_field.label}');
      return;
    }
    if (_field.isUrl) {
      final uri = Uri.tryParse(value);
      if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
        setState(() => _error = '请填写完整的 http(s) 地址');
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = '';
    });

    final ok = await widget.state.configureConnector(
      widget.connector.id,
      <String, String>{_field.key: value},
    );
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
      return;
    }

    final current = widget.state.connectors.firstWhere(
      (connector) => connector.id == widget.connector.id,
      orElse: () => widget.connector,
    );
    setState(() {
      _saving = false;
      _error = current.error.isEmpty ? '连接失败，请检查配置' : current.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Dialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                widget.connector.name,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.connector.scope,
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _controller,
                autofocus: true,
                obscureText: _field.obscure && _obscured,
                keyboardType: _field.isUrl ? TextInputType.url : TextInputType.text,
                style: TextStyle(fontSize: 13, color: colors.ink),
                onSubmitted: (_) => _saving ? null : _save(),
                decoration: InputDecoration(
                  labelText: _field.label,
                  hintText: _field.hint,
                  labelStyle: TextStyle(fontSize: 12, color: colors.muted),
                  hintStyle: TextStyle(fontSize: 12, color: colors.hint),
                  filled: true,
                  fillColor: colors.surfaceAlt,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.hairline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.hairline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: colors.ink.withValues(alpha: 0.35),
                    ),
                  ),
                  suffixIcon: _field.obscure
                      ? IconButton(
                          onPressed: () =>
                              setState(() => _obscured = !_obscured),
                          icon: Icon(
                            _obscured
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 16,
                            color: colors.muted,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _field.help,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: colors.muted,
                ),
              ),
              if (_error.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _error,
                  style: TextStyle(fontSize: 11, height: 1.5, color: colors.accent),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  if (widget.connector.isConfigured)
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () {
                              widget.state.clearConnector(widget.connector.id);
                              Navigator.of(context).pop();
                            },
                      child: Text(
                        '清除配置',
                        style: TextStyle(fontSize: 12, color: colors.accent),
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      '取消',
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.ink,
                      foregroundColor: colors.onInk,
                      minimumSize: const Size(96, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _saving
                        ? SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.6,
                              color: colors.onInk,
                            ),
                          )
                        : const Text(
                            '保存并连接',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectorField {
  const _ConnectorField({
    required this.key,
    required this.label,
    required this.hint,
    required this.help,
    this.obscure = false,
    this.isUrl = false,
  });

  final String key;
  final String label;
  final String hint;
  final String help;
  final bool obscure;
  final bool isUrl;
}

_ConnectorField _fieldFor(ConnectorKind kind) {
  return switch (kind) {
    ConnectorKind.calendar => const _ConnectorField(
        key: 'native',
        label: '系统日历',
        hint: '',
        help: '日历使用 macOS 原生授权，无需填写地址。',
      ),
    ConnectorKind.github => const _ConnectorField(
        key: 'token',
        label: 'Personal Access Token',
        hint: 'ghp_...',
        help: 'GitHub → Settings → Developer settings → Personal access tokens，'
            '建议只勾选 notifications 权限。',
        obscure: true,
      ),
    ConnectorKind.todoist => const _ConnectorField(
        key: 'token',
        label: 'API Token',
        hint: '粘贴 Todoist API Token',
        help: 'Todoist → 设置 → 集成 → 开发者 → API Token。',
        obscure: true,
      ),
    ConnectorKind.rss => const _ConnectorField(
        key: 'url',
        label: 'RSS / Atom 地址',
        hint: 'https://example.com/feed.xml',
        help: '支持 RSS 2.0 与 Atom，读取最新 5 篇文章标题。',
        isUrl: true,
      ),
    ConnectorKind.planned => const _ConnectorField(
        key: 'url',
        label: '地址',
        hint: '',
        help: '该连接器暂未接入。',
      ),
  };
}
