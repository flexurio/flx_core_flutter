import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable wrapper that enables hovering rows in a data table using the
/// keyboard `ArrowUp`, `ArrowDown`, and `Escape` keys.
///
/// Clicking/tapping anywhere inside [child] requests focus for this widget
/// (using a translucent [Listener] so inner buttons, checkboxes, and links keep
/// working normally) and pressing arrow keys updates the hovered row via
/// [onHoveredRowChanged].
class DataTableKeyboardHover extends StatefulWidget {
  const DataTableKeyboardHover({
    required this.rowCount,
    required this.hoveredRowIndex,
    required this.onHoveredRowChanged,
    required this.child,
    this.enabled = true,
    this.wrapAround = false,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  /// Total number of navigable rows in the table.
  final int rowCount;

  /// Currently hovered row index, or `null` if no row is hovered.
  final int? hoveredRowIndex;

  /// Called when keyboard navigation updates the hovered row index.
  final ValueChanged<int?> onHoveredRowChanged;

  /// Table widget wrapped by keyboard hover handling.
  final Widget child;

  /// Whether keyboard navigation is enabled.
  final bool enabled;

  /// Whether pressing Down on the last row wraps to the first row (and Up on
  /// the first row wraps to the last row).
  final bool wrapAround;

  /// Whether this widget should request focus automatically when mounted.
  final bool autofocus;

  /// Optional external [FocusNode] for managing focus from a parent widget.
  final FocusNode? focusNode;

  @override
  State<DataTableKeyboardHover> createState() => _DataTableKeyboardHoverState();
}

class _DataTableKeyboardHoverState extends State<DataTableKeyboardHover> {
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode(debugLabel: 'DataTableKeyboardHover');
    }
  }

  @override
  void didUpdateWidget(covariant DataTableKeyboardHover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode(debugLabel: 'DataTableKeyboardHover');
      }
    }
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enabled || widget.rowCount <= 0) {
      return KeyEventResult.ignored;
    }

    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final current = widget.hoveredRowIndex;

    if (key == LogicalKeyboardKey.arrowDown) {
      final int next;
      if (current == null || current < 0 || current >= widget.rowCount) {
        next = 0;
      } else if (current < widget.rowCount - 1) {
        next = current + 1;
      } else {
        next = widget.wrapAround ? 0 : current;
      }
      widget.onHoveredRowChanged(next);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowUp) {
      final int next;
      if (current == null || current < 0 || current >= widget.rowCount) {
        next = widget.rowCount - 1;
      } else if (current > 0) {
        next = current - 1;
      } else {
        next = widget.wrapAround ? widget.rowCount - 1 : current;
      }
      widget.onHoveredRowChanged(next);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.escape && current != null) {
      widget.onHoveredRowChanged(null);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return Focus(
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      onKeyEvent: _handleKeyEvent,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) {
          if (!_focusNode.hasFocus) {
            _focusNode.requestFocus();
          }
        },
        child: widget.child,
      ),
    );
  }
}
