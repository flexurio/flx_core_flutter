import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:flx_core_flutter/src/app/view/widget/search_box/search_dialog.dart';
import 'package:gap/gap.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

class SearchBoxLarge extends StatelessWidget {
  const SearchBoxLarge({
    required this.menu,
    required this.permissions,
    required this.searchData,
    this.placeholderMenuList,
    this.showSearchShortcut = false,
    this.showOnlyMenuTab = false,
    super.key,
  });

  final List<Menu1> menu;
  final List<String> permissions;
  final List<Widget> Function(BuildContext context, String query) searchData;
  final Widget? placeholderMenuList;
  final bool showSearchShortcut;
  final bool showOnlyMenuTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: Colors.black12,
        child: InkWell(
          onTap: () {
            showSearchDialog(
              context: context,
              menu: menu,
              accountPermissions: permissions,
              searchData: searchData,
              placeholderMenuList: placeholderMenuList,
              showOnlyMenuTab: showOnlyMenuTab,
            );
          },
          child: Container(
            height: 50,
            color: theme.scaffoldBackgroundColor.darken(.08),
            padding: const EdgeInsets.symmetric(
              horizontal: paddingHorizontalPage,
            ),
            child: Row(
              children: [
                const Icon(Icons.search),
                const Gap(12),
                Text('${'search'.tr()} ...'),
                if (showSearchShortcut) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('⌥ + S', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showSearchDialog({
  required BuildContext context,
  required List<Menu1> menu,
  required List<String> accountPermissions,
  required List<Widget> Function(BuildContext context, String query) searchData,
  Widget? placeholderMenuList,
  bool showOnlyMenuTab = false,
}) {
  final menuBloc = MenuBloc.instance;
  return showDialog<void>(
    context: context,
    builder: (context) {
      return PointerInterceptor(
        child: SearchDialog(
          searchData: searchData,
          menu: menu,
          permissions: accountPermissions,
          placeholderMenuList: placeholderMenuList,
          showOnlyMenuTab: showOnlyMenuTab,
          onTap: (menu, menu2) {
            menuBloc
              ..add(Menu2Expanded(menu2))
              ..add(Menu3Selected(home: menu.home, label: menu.label));
            Navigator.pop(context);
          },
        ),
      );
    },
  );
}

class SearchIntent extends Intent {}

class SearchBox extends StatelessWidget {
  const SearchBox({super.key, this.onChanged});
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: '${'type_here_to_search'.tr()} ...',
          hintStyle: TextStyle(
            color: theme.textTheme.bodyMedium?.color?.withValues(
              alpha: theme.modeCondition(.7, .3),
            ),
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
