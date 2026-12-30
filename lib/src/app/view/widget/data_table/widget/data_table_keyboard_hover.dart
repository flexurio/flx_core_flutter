import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable wrapper that enables hovering rows in a data table using the
/// keyboard `ArrowUp`, `ArrowDown`, and `Escape` keys.
///
/// When [globalNavigation] is `true` (the default), arrow keys immediately
/// move the hovered row without needing to click/focus the table first.
/// Events are ignored while typing in an [EditableText] or when another modal
/// route (such as a dialog or popup) is open above the table.
///
/// Clicking/tapping anywhere inside [child] also requests focus for this widget
/// (using a translucent [Listener] so inner buttons, checkboxes, and links keep
/// working normally).
class DataTableKeyboardHover extends StatefulWidget {
  const DataTableKeyboardHover({
    required this.rowCount,
    required this.hoveredRowIndex,
    required this.onHoveredRowChanged,
    required this.child,
    this.enabled = true,
    this.wrapAround = false,
    this.autofocus = false,
    this.globalNavigation = true,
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

  /// Whether arrow keys should navigate rows immediately without requiring
  /// the table to be clicked/focused first.
  ///
  /// When enabled, key events are still ignored while an [EditableText] is
  /// focused or when another modal route is displayed on top of this table.
  final bool globalNavigation;

  /// Optional external [FocusNode] for managing focus from a parent widget.
  final FocusNode? focusNode;

  @override
  State<DataTableKeyboardHover> createState() => _DataTableKeyboardHoverState();
}

class _DataTableKeyboardHoverState extends State<DataTableKeyboardHover> {
  FocusNode? _internalFocusNode;
  bool _hasHardwareHandler = false;
  KeyEvent? _lastHandledEvent;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode(debugLabel: 'DataTableKeyboardHover');
    }
    _syncHardwareHandler();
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
    _syncHardwareHandler();
  }

  @override
  void dispose() {
    _lastHandledEvent = null;
    _removeHardwareHandler();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _syncHardwareHandler() {
    final shouldListen = widget.enabled && widget.globalNavigation;
    if (shouldListen && !_hasHardwareHandler) {
      HardwareKeyboard.instance.addHandler(_handleHardwareKeyEvent);
      _hasHardwareHandler = true;
    } else if (!shouldListen && _hasHardwareHandler) {
      _removeHardwareHandler();
    }
  }

  void _removeHardwareHandler() {
    if (_hasHardwareHandler) {
      HardwareKeyboard.instance.removeHandler(_handleHardwareKeyEvent);
      _hasHardwareHandler = false;
    }
  }

  bool _isEditableTextFocused() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    if (focusContext.widget is EditableText) return true;
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _isCurrentRoute() {
    if (!mounted) return false;
    final route = ModalRoute.of(context);
    return route?.isCurrent ?? true;
  }

  bool _handleHardwareKeyEvent(KeyEvent event) {
    _lastHandledEvent = null;
    if (!widget.enabled || !widget.globalNavigation || widget.rowCount <= 0) {
      return false;
    }
    if (!_isCurrentRoute()) {
      return false;
    }
    if (_isEditableTextFocused()) {
      return false;
    }
    final result = _processKeyEvent(event);
    if (result == KeyEventResult.handled) {
      // Prevent _handleKeyEvent from processing the same event a second time
      // when FocusManager dispatches the key message immediately after this
      // hardware handler.
      _lastHandledEvent = event;
      // Move focus onto the table synchronously so default arrow-key focus
      // traversal (DirectionalFocusIntent) does not move focus from a toolbar
      // button (e.g. Refresh) into a search TextField and block further rows.
      if (!_focusNode.hasFocus) {
        _focusNode.requestFocus();
        FocusManager.instance.applyFocusChangesIfNeeded();
      }
      return true;
    }
    return false;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (identical(event, _lastHandledEvent)) {
      _lastHandledEvent = null;
      return KeyEventResult.handled;
    }
    if (_isEditableTextFocused()) {
      return KeyEventResult.ignored;
    }
    return _processKeyEvent(event);
  }

  KeyEventResult _processKeyEvent(KeyEvent event) {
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
