import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/ai_provider.dart';
import '../state/awe_state.dart';
import 'glass_card.dart';

class AiSettingsDialog extends StatefulWidget {
  const AiSettingsDialog({super.key, required this.state});

  final AweState state;

  @override
  State<AiSettingsDialog> createState() => _AiSettingsDialogState();
}

class _AiSettingsDialogState extends State<AiSettingsDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _baseUrl = TextEditingController();
  final TextEditingController _apiKey = TextEditingController();
  final TextEditingController _model = TextEditingController();

  bool _editing = false;
  String? _editingId;
  ProviderKind _kind = ProviderKind.ollama;
  List<String> _models = <String>[];
  bool _fetching = false;
  String? _formError;

  @override
  void dispose() {
    _name.dispose();
    _baseUrl.dispose();
    _apiKey.dispose();
    _model.dispose();
    super.dispose();
  }

  void _startAdd() {
    setState(() {
      _editing = true;
      _editingId = null;
      _kind = ProviderKind.ollama;
      _name.text = ProviderKind.ollama.label;
      _baseUrl.text = ProviderKind.ollama.defaultBaseUrl;
      _apiKey.clear();
      _model.text = ProviderKind.ollama.defaultModel;
      _models = <String>[];
      _formError = null;
    });
  }

  void _startEdit(AiProvider provider) {
    setState(() {
      _editing = true;
      _editingId = provider.id;
      _kind = provider.kind;
      _name.text = provider.name;
      _baseUrl.text = provider.baseUrl;
      _apiKey.text = provider.apiKey;
      _model.text = provider.model;
      _models = <String>[];
      _formError = null;
    });
  }

  void _closeForm() {
    setState(() {
      _editing = false;
      _formError = null;
      _models = <String>[];
    });
  }

  void _changeKind(ProviderKind kind) {
    if (kind == _kind) return;
    final previous = _kind;
    setState(() {
      _kind = kind;
      if (_baseUrl.text.trim().isEmpty ||
          _baseUrl.text.trim() == previous.defaultBaseUrl) {
        _baseUrl.text = kind.defaultBaseUrl;
      }
      if (_model.text.trim().isEmpty ||
          _model.text.trim() == previous.defaultModel) {
        _model.text = kind.defaultModel;
      }
      if (_name.text.trim().isEmpty ||
          _name.text.trim() == previous.label) {
        _name.text = kind.label;
      }
      _models = <String>[];
      _formError = null;
    });
  }

  AiProvider _draft() {
    return AiProvider(
      id: _editingId ?? AiProvider.newId(),
      name: _name.text.trim().isEmpty ? _kind.label : _name.text.trim(),
      kind: _kind,
      baseUrl: _baseUrl.text.trim().isEmpty
          ? _kind.defaultBaseUrl
          : _baseUrl.text.trim(),
      apiKey: _apiKey.text.trim(),
      model: _model.text.trim().isEmpty
          ? _kind.defaultModel
          : _model.text.trim(),
    );
  }

  Future<void> _fetchModels() async {
    setState(() {
      _fetching = true;
      _formError = null;
      _models = <String>[];
    });

    try {
      final models = await widget.state.fetchModelsFor(_draft());
      if (!mounted) return;
      setState(() {
        _models = models;
        if (models.isNotEmpty && _model.text.trim().isEmpty) {
          _model.text = models.first;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = '拉取模型失败：$error';
      });
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  void _save() {
    if (_baseUrl.text.trim().isEmpty) {
      setState(() => _formError = '请填写服务地址');
      return;
    }

    final provider = _draft();
    if (_editingId == null) {
      widget.state.addProvider(provider);
    } else {
      widget.state.updateProvider(provider);
    }
    _closeForm();
  }

  Future<void> _confirmDelete(AiProvider provider) async {
    final colors = context.awe;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          '删除 ${provider.name}？',
          style: TextStyle(fontSize: 16, color: colors.ink),
        ),
        content: Text(
          '删除后需要重新填写地址与 API Key。',
          style: TextStyle(fontSize: 13, color: colors.muted),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('删除', style: TextStyle(color: colors.accent)),
          ),
        ],
      ),
    );

    if (confirmed == true) widget.state.deleteProvider(provider.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: GlassCard(
          radius: 24,
          opacity: 0.96,
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 620),
            child: SingleChildScrollView(
              child: _editing ? _buildForm(colors) : _buildList(colors),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(AweColors colors) {
    final providers = widget.state.providers;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'AI 设置',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: colors.ink,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, size: 18),
              color: colors.muted,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '对话使用的模型服务。可以添加本地 Ollama、任意 OpenAI 兼容接口或 Anthropic。',
          style: colors.caption,
        ),
        const SizedBox(height: 16),
        for (final provider in providers) _providerRow(colors, provider),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          height: 40,
          child: OutlinedButton.icon(
            onPressed: _startAdd,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('添加供应商', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.ink,
              side: BorderSide(color: colors.ink.withValues(alpha: 0.18)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _providerRow(AweColors colors, AiProvider provider) {
    final active = provider.id == widget.state.activeProviderId;
    final canDelete = widget.state.providers.length > 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: active
            ? colors.ink.withValues(alpha: 0.05)
            : colors.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active
              ? colors.ink.withValues(alpha: 0.28)
              : colors.ink.withValues(alpha: 0.07),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => widget.state.setActiveProvider(provider.id),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          child: Row(
            children: <Widget>[
              Icon(
                active ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 16,
                color: active ? colors.ink : colors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            provider.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.ink,
                            ),
                          ),
                        ),
                        if (active) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.ink,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '使用中',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: colors.onInk,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${provider.kind.label} · ${provider.model}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: colors.caption,
                    ),
                    Text(
                      provider.baseUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: colors.caption,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _startEdit(provider),
                tooltip: '编辑',
                icon: const Icon(Icons.edit_outlined, size: 16),
                color: colors.muted,
                visualDensity: VisualDensity.compact,
              ),
              if (canDelete)
                IconButton(
                  onPressed: () => _confirmDelete(provider),
                  tooltip: '删除',
                  icon: const Icon(Icons.delete_outline, size: 16),
                  color: colors.muted,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildForm(AweColors colors) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              onPressed: _closeForm,
              icon: const Icon(Icons.arrow_back, size: 18),
              color: colors.muted,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 10),
            Text(
              _editingId == null ? '添加供应商' : '编辑供应商',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: colors.ink,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, size: 18),
              color: colors.muted,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _label(colors, '名称'),
        const SizedBox(height: 8),
        _field(colors, _name, hint: _kind.label),
        const SizedBox(height: 14),
        _label(colors, '协议'),
        const SizedBox(height: 8),
        _kindSelector(colors),
        const SizedBox(height: 14),
        _label(colors, '服务地址'),
        const SizedBox(height: 8),
        _field(colors, _baseUrl, hint: _kind.defaultBaseUrl),
        if (_kind.requiresKey) ...<Widget>[
          const SizedBox(height: 14),
          _label(colors, 'API Key'),
          const SizedBox(height: 8),
          _field(colors, _apiKey, hint: 'sk-…', obscure: true),
        ],
        const SizedBox(height: 14),
        _label(colors, '模型'),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(child: _field(colors, _model, hint: _kind.defaultModel)),
            const SizedBox(width: 8),
            SizedBox(
              height: 42,
              child: OutlinedButton(
                onPressed: _fetching ? null : _fetchModels,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.ink,
                  side: BorderSide(color: colors.ink.withValues(alpha: 0.18)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _fetching
                    ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.muted,
                        ),
                      )
                    : const Text('拉取模型', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
        if (_models.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 96),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final model in _models)
                    _ModelChip(
                      label: model,
                      selected: model == _model.text.trim(),
                      onTap: () => setState(() => _model.text = model),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (_formError != null) ...<Widget>[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.accent.withValues(alpha: 0.2)),
            ),
            child: Text(
              _formError!,
              style: colors.caption.copyWith(color: colors.accent, height: 1.5),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            TextButton(
              onPressed: _closeForm,
              child: const Text('取消', style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: colors.ink,
                foregroundColor: colors.onInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('保存', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _label(AweColors colors, String text) {
    return Text(text, style: colors.micro);
  }

  Widget _field(
    AweColors colors,
    TextEditingController controller, {
    required String hint,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(fontSize: 13, color: colors.ink),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: colors.surfaceAlt,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: colors.hairline),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
  }

  Widget _kindSelector(AweColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.hairline),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ProviderKind>(
          value: _kind,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.circular(10),
          dropdownColor: colors.surface,
          icon: Icon(Icons.expand_more, size: 16, color: colors.muted),
          style: TextStyle(fontSize: 13, color: colors.ink),
          items: <DropdownMenuItem<ProviderKind>>[
            for (final kind in ProviderKind.values)
              DropdownMenuItem<ProviderKind>(
                value: kind,
                child: Text(
                  '${kind.label} · ${kind.scope}',
                  style: TextStyle(fontSize: 13, color: colors.ink),
                ),
              ),
          ],
          onChanged: (kind) {
            if (kind != null) _changeKind(kind);
          },
        ),
      ),
    );
  }
}

class _ModelChip extends StatelessWidget {
  const _ModelChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Material(
      color: selected ? colors.ink : colors.surface.withValues(alpha: 0.8),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? colors.ink : colors.hairline,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? colors.onInk : colors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
