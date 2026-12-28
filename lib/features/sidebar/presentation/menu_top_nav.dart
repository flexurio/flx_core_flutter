import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flx_core_flutter/features/sidebar/presentation/menu_side_nav.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:gap/gap.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

class MenuTopNav extends StatefulWidget {
  const MenuTopNav({
    required this.menu,
    required this.accountPermission,
    required this.bypassPermission,
    this.showMenuName,
    super.key,
  });

  final List<Menu1> menu;
  final List<String> accountPermission;
  final bool bypassPermission;
  final bool? showMenuName;

  @override
  State<MenuTopNav> createState() => _MenuTopNavState();
}

class _MenuTopNavState extends State<MenuTopNav> {
  String? _openGroupKey;
  final Map<String, LayerLink> _layerLinks = {};
  final OverlayPortalController _overlayController = OverlayPortalController();
  _TopNavDropdownData? _activeDropdown;

  LayerLink _linkFor(String key) {
    return _layerLinks.putIfAbsent(key, LayerLink.new);
  }

  void _toggleGroup({
    required String groupKey,
    required LayerLink link,
    required Menu1 menu1,
    required List<Menu2> menu2List,
  }) {
    if (_openGroupKey == groupKey && _overlayController.isShowing) {
      _closeDropdown();
      return;
    }

    setState(() {
      _openGroupKey = groupKey;
      _activeDropdown = _TopNavDropdownData(
        groupKey: groupKey,
        link: link,
        menu1: menu1,
        menu2List: menu2List,
      );
    });
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
  }

  void _closeDropdown() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    if (_openGroupKey != null || _activeDropdown != null) {
      setState(() {
        _openGroupKey = null;
        _activeDropdown = null;
      });
    }
  }

  @override
  void dispose() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final menuFiltered = filterMenuByPermission(
      menu: widget.menu,
      permissions: widget.accountPermission,
      bypassPermission: widget.bypassPermission,
    );

    return OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: (overlayContext) {
        final active = _activeDropdown;
        if (active == null) return const SizedBox.shrink();
        return _TopNavDropdownOverlay(
          data: active,
          onClose: _closeDropdown,
        );
      },
      child: PointerInterceptor(
        child: Material(
          color: theme.cardColor,
          child: Container(
            height: topNavBarHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: theme.modeCondition(
                    Colors.black.withValues(alpha: 0.06),
                    Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                bottom: BorderSide(
                  color: theme.modeCondition(
                    Colors.black.withValues(alpha: 0.06),
                    Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            child: BlocBuilder<SidebarMenuDisplayBloc, SidebarMenuDisplay>(
              bloc: SidebarMenuDisplayBloc.instance,
              builder: (context, menuDisplay) {
                final effectiveShowMenuName =
                    widget.showMenuName ?? menuDisplay.showMenuName;

                return BlocBuilder<MenuBloc, MenuState>(
                  bloc: MenuBloc.instance,
                  builder: (context, menuState) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: paddingHorizontalPage,
                      ),
                      child: Row(
                        children: _buildTopItems(
                          menuFiltered: menuFiltered,
                          menuState: menuState,
                          showMenuName: effectiveShowMenuName,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTopItems({
    required List<Menu1> menuFiltered,
    required MenuState menuState,
    required bool showMenuName,
  }) {
    final widgets = <Widget>[];

    for (var i = 0; i < menuFiltered.length; i++) {
      final menu1 = menuFiltered[i];
      if (menu1.menu.isEmpty) continue;

      if (menu1.label != null && menu1.label!.trim().isNotEmpty) {
        final groupKey = 'm1#$i#${menu1.label}';
        final link = _linkFor(groupKey);
        final isActive = menu1.menu.any(
          (m2) => m2.menu.any((m3) => m3.label == menuState.label),
        );
        final isOpen = _openGroupKey == groupKey;
        if (widgets.isNotEmpty) widgets.add(const Gap(6));
        widgets.add(
          _TopNavBarItem(
            link: link,
            icon: menu1.menu.first.icon,
            label: menu1.label!.tr(),
            isActive: isActive,
            isOpen: isOpen,
            showMenuName: showMenuName,
            onTap: () => _toggleGroup(
              groupKey: groupKey,
              link: link,
              menu1: menu1,
              menu2List: menu1.menu,
            ),
          ),
        );
      } else {
        for (var j = 0; j < menu1.menu.length; j++) {
          final menu2 = menu1.menu[j];
          final groupKey = 'm2#$i#$j#${menu2.label}';
          final link = _linkFor(groupKey);
          final isActive = menu2.menu.any((m3) => m3.label == menuState.label);
          final isOpen = _openGroupKey == groupKey;
          if (widgets.isNotEmpty) widgets.add(const Gap(6));
          widgets.add(
            _TopNavBarItem(
              link: link,
              icon: menu2.icon,
              label: menu2.labelShort ?? menu2.label.tr(),
              isActive: isActive,
              isOpen: isOpen,
              showMenuName: showMenuName,
              onTap: () => _toggleGroup(
                groupKey: groupKey,
                link: link,
                menu1: menu1,
                menu2List: [menu2],
              ),
            ),
          );
        }
      }
    }

    return widgets;
  }
}

class _TopNavDropdownData {
  const _TopNavDropdownData({
    required this.groupKey,
    required this.link,
    required this.menu1,
    required this.menu2List,
  });

  final String groupKey;
  final LayerLink link;
  final Menu1 menu1;
  final List<Menu2> menu2List;
}

class _TopNavBarItem extends StatelessWidget {
  const _TopNavBarItem({
    required this.link,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isOpen,
    required this.showMenuName,
    required this.onTap,
  });

  final LayerLink link;
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isOpen;
  final bool showMenuName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final highlighted = isActive || isOpen;

    final fgColor = highlighted
        ? primaryColor
        : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.85) ??
            theme.colorScheme.onSurface;

    final item = CompositedTransformTarget(
      link: link,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          padding: EdgeInsets.symmetric(horizontal: showMenuName ? 12 : 10),
          decoration: BoxDecoration(
            color: highlighted
                ? primaryColor.withValues(alpha: theme.isDark ? 0.2 : 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: highlighted
                ? Border.all(
                    color: primaryColor.withValues(alpha: 0.3),
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: showMenuName ? 16 : 18,
                color: fgColor,
              ),
              if (showMenuName) ...[
                const Gap(8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: highlighted ? FontWeight.bold : FontWeight.w500,
                    color: fgColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(4),
                Icon(
                  isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: fgColor.withValues(alpha: 0.7),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!showMenuName) {
      return Tooltip(
        message: label,
        child: item,
      );
    }

    return item;
  }
}

class _TopNavDropdownOverlay extends StatefulWidget {
  const _TopNavDropdownOverlay({
    required this.data,
    required this.onClose,
  });

  final _TopNavDropdownData data;
  final VoidCallback onClose;

  @override
  State<_TopNavDropdownOverlay> createState() => _TopNavDropdownOverlayState();
}

class _TopNavDropdownOverlayState extends State<_TopNavDropdownOverlay> {
  final Set<String> _expandedKeys = {};

  @override
  void initState() {
    super.initState();
    _resetExpanded();
  }

  @override
  void didUpdateWidget(covariant _TopNavDropdownOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data.groupKey != widget.data.groupKey) {
      _resetExpanded();
    }
  }

  void _resetExpanded() {
    _expandedKeys
      ..clear()
      ..addAll(widget.data.menu2List.map((m2) => m2.label));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxDropdownHeight =
        (screenHeight - topBarHeight - topNavBarHeight - 40)
            .clamp(180.0, 520.0);

    return Stack(
      children: [
        Positioned.fill(
          child: PointerInterceptor(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.onClose,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        CompositedTransformFollower(
          link: widget.data.link,
          targetAnchor: Alignment.bottomLeft,
          followerAnchor: Alignment.topLeft,
          offset: const Offset(0, 6),
          child: PointerInterceptor(
            child: Material(
              elevation: 10,
              shadowColor: Colors.black.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
              color: theme.cardColor,
              child: Container(
                width: 300,
                constraints: BoxConstraints(maxHeight: maxDropdownHeight),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.modeCondition(
                      Colors.black.withValues(alpha: 0.08),
                      Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BlocBuilder<MenuBloc, MenuState>(
                    bloc: MenuBloc.instance,
                    builder: (context, menuState) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: widget.data.menu2List.map((menu2) {
                            final isExpanded =
                                _expandedKeys.contains(menu2.label);
                            final isMenu2Active = menu2.menu.any(
                              (m3) => m3.label == menuState.label,
                            );
                            return _TopNavDropdownMenu2Section(
                              menu1: widget.data.menu1,
                              menu2: menu2,
                              activeMenu3Label: menuState.label,
                              isExpanded: isExpanded,
                              isActive: isMenu2Active,
                              onToggle: () {
                                setState(() {
                                  if (isExpanded) {
                                    _expandedKeys.remove(menu2.label);
                                  } else {
                                    _expandedKeys.add(menu2.label);
                                  }
                                });
                              },
                              onSelectMenu3: (menu3) {
                                final menuKey =
                                    '${widget.data.menu1.label}#${menu2.label}';
                                MenuBloc.instance
                                  ..add(Menu2Expanded(menuKey))
                                  ..add(
                                    Menu3Selected(
                                      home: menu3.home,
                                      label: menu3.label,
                                    ),
                                  );
                                widget.onClose();
                              },
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopNavDropdownMenu2Section extends StatelessWidget {
  const _TopNavDropdownMenu2Section({
    required this.menu1,
    required this.menu2,
    required this.activeMenu3Label,
    required this.isExpanded,
    required this.isActive,
    required this.onToggle,
    required this.onSelectMenu3,
  });

  final Menu1 menu1;
  final Menu2 menu2;
  final String activeMenu3Label;
  final bool isExpanded;
  final bool isActive;
  final VoidCallback onToggle;
  final void Function(Menu3 menu3) onSelectMenu3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final headerColor = isActive
        ? primaryColor
        : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.9) ??
            theme.colorScheme.onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Center(
                    child: Icon(
                      menu2.icon,
                      size: 16,
                      color: headerColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    menu2.label.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isExpanded || isActive
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: headerColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: headerColor.withValues(alpha: 0.65),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: menu2.menu.map((menu3) {
                    return _TopNavDropdownMenu3Item(
                      menu3: menu3,
                      isSelected: menu3.label == activeMenu3Label,
                      onTap: () => onSelectMenu3(menu3),
                    );
                  }).toList(),
                ),
                Positioned(
                  left: 24,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: theme.modeCondition(
                        primaryColor.lighten(.33),
                        primaryColor.darken(.1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TopNavDropdownMenu3Item extends StatelessWidget {
  const _TopNavDropdownMenu3Item({
    required this.menu3,
    required this.isSelected,
    required this.onTap,
  });

  final Menu3 menu3;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(8);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(left: 40, right: 16),
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: isSelected
              ? BoxDecoration(
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: theme.modeCondition(
                      primaryColor.lighten(0.3),
                      Colors.transparent,
                    ),
                  ),
                  gradient: theme.modeCondition(
                    LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryColor.lighten(0.33),
                        theme.cardColor,
                      ],
                    ),
                    LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryColor.darken(.1),
                        primaryColor.darken(.1),
                      ],
                    ),
                  ),
                )
              : null,
          child: Text(
            menu3.label.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? theme.modeCondition(
                      primaryColor,
                      theme.cardColor,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
