import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/awe_state.dart';

/// 输入框上方的模型选择器：点击后向上弹出当前供应商的模型列表。
class ModelPicker extends StatefulWidget {
  const ModelPicker({
    super.key,
    required this.state,
    this.onOpenSettings,
  });

  final AweState state;
  final VoidCallback? onOpenSettings;

  @override
  State<ModelPicker> createState() => _ModelPickerState();
}

class _ModelPickerState extends State<ModelPicker> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;

  @override
  void dispose() {
    _remove();
    super.dispose();
  }

  void _toggle() {
    if (_entry != null) {
      _remove();
      return;
    }
    if (widget.state.models.isEmpty) {
      unawaited(widget.state.refreshModels());
    }
    _entry = OverlayEntry(builder: _buildOverlay);
    Overlay.of(context).insert(_entry!);
  }

  void _remove() {
    _entry?.remove();
    _entry = null;
  }

  void _select(String model) {
    _remove();
    widget.state.setActiveModel(model);
  }

  void _openSettings() {
    _remove();
    widget.onOpenSettings?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return CompositedTransformTarget(
      link: _link,
      child: Tooltip(
        message: widget.state.model,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.blur_on, size: 16, color: colors.muted),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _remove,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            offset: const Offset(0, -8),
            targetAnchor: Alignment.topLeft,
            followerAnchor: Alignment.bottomLeft,
            child: ListenableBuilder(
              listenable: widget.state,
              builder: _buildPanel,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanel(BuildContext context, Widget? _) {
    final colors = context.awe;
    final models = widget.state.models;
    final listHeight = models.isEmpty
        ? 88.0
        : math.min(220.0, math.max(36.0, models.length * 36.0 + 8));

    return SizedBox(
      width: 280,
      child: Material(
        color: colors.surface,
        elevation: 8,
        shadowColor: colors.shadow.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.ink.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Row(
                  children: <Widget>[
                    Text('模型', style: colors.micro),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.state.providerLabel,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: colors.caption,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: listHeight,
                child: models.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '暂无模型，可在 AI 设置中拉取',
                            textAlign: TextAlign.center,
                            style: colors.caption,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: models.length,
                        itemBuilder: (context, index) =>
                            _modelRow(colors, models[index]),
                      ),
              ),
              Divider(height: 1, color: colors.hairline),
              SizedBox(
                height: 38,
                child: InkWell(
                  onTap: _openSettings,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.tune, size: 14, color: colors.muted),
                        const SizedBox(width: 6),
                        Text('管理供应商与模型', style: colors.caption),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modelRow(AweColors colors, String model) {
    final selected = model == widget.state.model;

    return SizedBox(
      height: 36,
      child: Material(
        color: selected ? colors.ink.withValues(alpha: 0.05) : Colors.transparent,
        child: InkWell(
          onTap: () => _select(model),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    model,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: colors.ink,
                    ),
                  ),
                ),
                if (selected) Icon(Icons.check, size: 14, color: colors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
