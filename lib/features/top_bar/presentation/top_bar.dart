import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:gap/gap.dart';
import 'package:screen_identifier/screen_identifier.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    required this.accountName,
    required this.accountSubtitle,
    required this.menu,
    required this.accountPermission,
    required this.onLogout,
    required this.drawerTriggered,
    required this.onChangePassword,
    required this.searchData,
    required this.logoNamedUrl,
    this.accountAvatarUrl,
    this.onProfileTap,
    this.logoUrl,
    this.isTopBarNav = false,
    this.placeholderMenuList,
    this.withAppearance = false,
    this.showChangePassword = true,
    this.keepLoginWidget,
    this.showSearchShortcut = false,
    this.showOnlyMenuTab = false,
    this.onUpdateWeb,
    super.key,
  });

  final List<Widget> Function(BuildContext context, String query) searchData;
  final String accountName;
  final String accountSubtitle;
  final String? accountAvatarUrl;
  final void Function(BuildContext context)? onProfileTap;
  final List<Menu1> menu;
  final List<String> accountPermission;
  final String? logoNamedUrl;
  final String? logoUrl;
  final bool isTopBarNav;
  final void Function() onLogout;
  final void Function() drawerTriggered;
  final void Function(BuildContext context) onChangePassword;
  final Widget? placeholderMenuList;
  final bool withAppearance;
  final bool showChangePassword;
  final Widget? keepLoginWidget;
  final bool showSearchShortcut;
  final bool showOnlyMenuTab;
  final VoidCallback? onUpdateWeb;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ScreenIdentifierBuilder(
      builder: (context, screenIdentifier) {
        return screenIdentifier.conditions(
          md: _buildLargeTopBar(theme),
          sm: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                IconButton(
                  onPressed: drawerTriggered,
                  icon: const Icon(Icons.menu),
                ),
                const Gap(6),
                Named(logoNamedUrl: logoNamedUrl),
                const Spacer(),
                AccountButton(
                  onChangePassword: onChangePassword,
                  title: accountName,
                  subtitle: accountSubtitle,
                  avatarUrl: accountAvatarUrl,
                  onProfileTap: onProfileTap,
                  onLogout: onLogout,
                  withAppearance: withAppearance,
                  showChangePassword: showChangePassword,
                  onUpdateWeb: onUpdateWeb,
                ),
                // const Gap(24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLargeTopBar(ThemeData theme) {
    return Container(
      height: topBarHeight,
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: paddingHorizontalPage,
          vertical: 12,
        ),
        child: Row(
          children: [
            if (isTopBarNav) ...[
              LogoNamed(
                logoUrl: logoUrl,
                logoNamedUrl: logoNamedUrl,
                height: 36,
                padding: EdgeInsets.zero,
              ),
              const Gap(24),
            ] else
              BlocBuilder<MenuCollapseBloc, bool>(
                builder: (context, state) {
                  return SizedBox(
                    width: state ? sideNavWidthCollapsed : sideNavWidth,
                  );
                },
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('today'.tr(), style: const TextStyle(color: Colors.grey)),
                Text(
                  DateFormat('E, MMM d, yyyy').format(DateTime.now()),
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),
            const Gap(24),
            Expanded(
              child: SearchBoxLarge(
                menu: menu,
                permissions: accountPermission,
                searchData: searchData,
                placeholderMenuList: placeholderMenuList,
                showSearchShortcut: showSearchShortcut,
                showOnlyMenuTab: showOnlyMenuTab,
              ),
            ),
            const SizedBox(width: 24),
            ScreenIdentifierBuilder(
              builder: (context, screenIdentifier) {
                return screenIdentifier.conditions(
                  md: _buildAccountButton(),
                  lg: Row(
                    children: [
                      _buildThemeLanguage(),
                      const Gap(24),
                      _buildAccountButton(),
                    ],
                  ),
                  xl: Row(
                    children: [
                      _buildAvatarNameEmail(),
                      _buildThemeLanguage(),
                      const Gap(24),
                      _buildLogoutButton(),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  AccountButton _buildAccountButton() {
    return AccountButton(
      onChangePassword: onChangePassword,
      padding: 0,
      title: accountName,
      subtitle: accountSubtitle,
      avatarUrl: accountAvatarUrl,
      onProfileTap: onProfileTap,
      onLogout: onLogout,
      withAppearance: withAppearance,
      showChangePassword: showChangePassword,
      onUpdateWeb: onUpdateWeb,
    );
  }

  _RoundedContainer _buildThemeLanguage() {
    return _RoundedContainer(
      child: Row(
        children: [
          const SwitchLightDarkMode(),
          const Gap(24),
          const SwitchLanguage(),
          if (keepLoginWidget != null) ...[const Gap(12), keepLoginWidget!],
          const Gap(6),
        ],
      ),
    );
  }

  SizedBox _buildAvatarNameEmail() {
    return SizedBox(
      width: 300,
      child: AvatarNameEmail(
        isOnPop: false,
        onLogout: onLogout,
        onChangePassword: onChangePassword,
        avatarWidth: 50,
        title: accountName,
        subtitle: accountSubtitle,
        avatarUrl: accountAvatarUrl,
        onProfileTap: onProfileTap,
        withAppearance: withAppearance,
        showChangePassword: showChangePassword,
        onUpdateWeb: onUpdateWeb,
      ),
    );
  }

  _RoundedContainer _buildLogoutButton() {
    return _RoundedContainer(child: LogOutButton(onLogout: onLogout));
  }
}

class SwitchLightDarkMode extends StatelessWidget {
  const SwitchLightDarkMode({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<ThemeBloc, ThemeMode>(
      bloc: ThemeBloc.instance,
      builder: (context, state) {
        return IconButton(
          onPressed: () {
            ThemeBloc.instance.add(
              state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
            );
          },
          icon: Icon(
            state == ThemeMode.light ? Icons.light_mode : Icons.dark_mode,
            color: theme.modeCondition(
              Colors.orange.shade700,
              Colors.blue.shade100,
            ),
          ),
        );
      },
    );
  }
}

class LogOutButton extends StatelessWidget {
  const LogOutButton({required this.onLogout, super.key});

  final void Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      tooltip: 'logout'.tr(),
      color: theme.isDark ? Colors.white70 : Colors.black54,
      onPressed: () async {
        final logout = await showDialogLogout(context: context);
        if (logout ?? false) onLogout();
      },
      icon: const Icon(Icons.exit_to_app),
    );
  }
}

class _RoundedContainer extends StatelessWidget {
  const _RoundedContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor.darken(.03),
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}
