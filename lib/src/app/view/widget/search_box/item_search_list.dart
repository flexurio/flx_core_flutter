import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:flx_core_flutter/src/app/util/fuzzy.dart';
import 'package:flx_core_flutter/src/app/view/widget/search_box/menu_tile.dart';

class ItemSearchList extends StatefulWidget {
  const ItemSearchList({
    required this.query,
    required this.onTap,
    required this.menu,
    required this.permissions,
    required this.searchData,
    this.placeholderMenuList,
    super.key,
  });

  final String query;
  final void Function(Menu3, String) onTap;
  final List<Menu1> menu;
  final List<String> permissions;
  final List<Widget> Function(BuildContext context, String query) searchData;
  final Widget? placeholderMenuList;

  @override
  State<ItemSearchList> createState() => ItemSearchListState();
}

class _SearchEntry {
  const _SearchEntry.menu({
    required this.menu3,
    required this.menu2,
    required this.group,
    required this.title,
    required this.icon,
  }) : widget = null;

  const _SearchEntry.widget(this.widget)
      : menu3 = null,
        menu2 = null,
        group = null,
        title = null,
        icon = null;

  final Menu3? menu3;
  final String? menu2;
  final String? group;
  final String? title;
  final IconData? icon;
  final Widget? widget;

  bool get isMenu => menu3 != null && menu2 != null;
}

class ItemSearchListState extends State<ItemSearchList> {
  final ScrollController _scrollController = ScrollController();
  late List<_SearchEntry> _entries;
  List<GlobalKey> _itemKeys = [];
  late FocusNode _focusNode;
  int? _hoveredIndex;

  bool get _showingPlaceholder =>
      widget.placeholderMenuList != null && widget.query.trim().isEmpty;

  int? get hoveredIndex => _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _entries = _buildEntries();
    _syncItemKeys();
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ItemSearchList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query ||
        oldWidget.menu != widget.menu ||
        oldWidget.permissions != widget.permissions) {
      _entries = _buildEntries();
      _syncItemKeys();
      _hoveredIndex = null;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _syncItemKeys() {
    _itemKeys = List.generate(_entries.length, (_) => GlobalKey());
  }

  List<_SearchEntry> _buildEntries() {
    final entries = <_SearchEntry>[];
    for (final menu in widget.menu) {
      final menu1 = menu.label;

      for (final menu in menu.menu) {
        final menu2 = menu.label;
        final icon = menu.icon;

        for (final menu3 in menu.menu) {
          final key = menu3.label.tr().toLowerCase();

          if ((menu3.permission == null ||
                  widget.permissions.contains(menu3.permission)) &&
              fuzzyMatch(widget.query, key)) {
            entries.add(
              _SearchEntry.menu(
                menu3: menu3,
                menu2: menu2,
                group:
                    '${menu1 == null ? '' : '${menu1.tr()} / '}${menu2.tr()}',
                title: menu3.label.tr(),
                icon: icon,
              ),
            );
          }
        }
      }
    }

    if (widget.query.length > 2) {
      for (final element in widget.searchData(context, widget.query)) {
        entries.add(_SearchEntry.widget(element));
      }
    }

    return entries;
  }

  bool moveHoverDown() {
    if (_showingPlaceholder || _entries.isEmpty) {
      return false;
    }

    final current = _hoveredIndex;
    final int next;
    if (current == null || current < 0 || current >= _entries.length) {
      next = 0;
    } else if (current < _entries.length - 1) {
      next = current + 1;
    } else {
      next = current;
    }

    setState(() => _hoveredIndex = next);
    _scrollToIndex(next);
    return true;
  }

  bool moveHoverUp() {
    if (_showingPlaceholder || _entries.isEmpty) {
      return false;
    }

    final current = _hoveredIndex;
    final int next;
    if (current == null || current < 0 || current >= _entries.length) {
      next = _entries.length - 1;
    } else if (current > 0) {
      next = current - 1;
    } else {
      next = current;
    }

    setState(() => _hoveredIndex = next);
    _scrollToIndex(next);
    return true;
  }

  bool activateHovered() {
    if (_showingPlaceholder || _hoveredIndex == null) {
      return false;
    }
    final index = _hoveredIndex!;
    if (index < 0 || index >= _entries.length) {
      return false;
    }

    final entry = _entries[index];
    if (entry.isMenu) {
      widget.onTap(entry.menu3!, entry.menu2!);
      return true;
    }
    return false;
  }

  void _scrollToIndex(int index) {
    if (index < 0 || index >= _itemKeys.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final itemContext = _itemKeys[index].currentContext;
      if (itemContext != null) {
        Scrollable.ensureVisible(
          itemContext,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  void _handleMouseHover(int index, bool hovered) {
    if (hovered && _hoveredIndex != index) {
      setState(() => _hoveredIndex = index);
    } else if (!hovered && _hoveredIndex == index) {
      setState(() => _hoveredIndex = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showingPlaceholder) {
      return ListView(children: [widget.placeholderMenuList!]);
    }

    final theme = Theme.of(context);
    final children = <Widget>[];
    for (var i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      final isHovered = _hoveredIndex == i;
      final key = i < _itemKeys.length ? _itemKeys[i] : null;

      if (entry.isMenu) {
        children.add(
          ItemList(
            key: key,
            onTap: () => widget.onTap(entry.menu3!, entry.menu2!),
            group: entry.group!,
            query: widget.query,
            title: entry.title!,
            icon: Icon(entry.icon),
            isHovered: isHovered,
            onHover: (hovered) => _handleMouseHover(i, hovered),
          ),
        );
      } else {
        children.add(
          MouseRegion(
            key: key,
            onEnter: (_) => _handleMouseHover(i, true),
            onExit: (_) => _handleMouseHover(i, false),
            child: ColoredBox(
              color: isHovered ? theme.hoverColor : Colors.transparent,
              child: entry.widget,
            ),
          ),
        );
      }
    }

    return ListView(
      controller: _scrollController,
      children: children,
    );
  }
}
