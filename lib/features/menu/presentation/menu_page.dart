import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flx_core_flutter/features/menu/presentation/widgets/menu_content.dart';
import 'package:flx_core_flutter/features/sidebar/presentation/menu_side_nav.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:flx_core_flutter/src/app/view/widget/data_set_action.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:screen_identifier/screen_identifier.dart';

class MenuPage extends StatefulWidget {
  const MenuPage._(
    this.menu,
    this.accountPermissions,
    this.userName,
    this.userSubtitle,
    this.onLogout,
    this.appName,
    this.onChangePassword,
    this.searchData,
    this.logoUrl,
    this.logoNamed,
    this.initialState,
    this.bypassPermission,
    this.placeholderMenuList,
    this.searchMode,
    this.tableHoverEffect,
    this.welcomePage, {
    this.withAppearance = false,
    this.showChangePassword = true,
    this.showMenuName,
    this.keepLoginWidget,
    this.showConnectionStatus = false,
    this.showSearchShortcut = false,
    this.showOnlyMenuTab = false,
    this.onUpdateWeb,
    this.accountAvatarUrl,
    this.onProfileTap,
  });

  final List<Widget> Function(BuildContext context, String query) searchData;
  final String appName;
  final List<Menu1> menu;
  final List<String> accountPermissions;
  final String userName;
  final String userSubtitle;
  final String? accountAvatarUrl;
  final void Function(BuildContext context)? onProfileTap;
  final String? logoUrl;
  final String? logoNamed;
  final void Function() onLogout;
  final void Function(BuildContext context) onChangePassword;
  final VoidCallback? initialState;
  final bool bypassPermission;
  final Widget? placeholderMenuList;
  final DataTableSearchMode searchMode;
  final bool tableHoverEffect;
  final Widget? welcomePage;
  final bool withAppearance;
  final bool showChangePassword;
  final bool? showMenuName;
  final Widget? keepLoginWidget;
  final bool showConnectionStatus;
  final bool showSearchShortcut;
  final bool showOnlyMenuTab;
  final VoidCallback? onUpdateWeb;

  // Static Getter

  static DataTableSearchMode tableSearchMode = DataTableSearchMode.submit;
  static bool enableHoverEffect = false;
  static Widget? customWelcomePage;

  static Widget prepare({
    required String appName,
    required List<Menu1> menu,
    required List<String> accountPermissions,
    required String accountName,
    required String accountSubtitle,
    required void Function() onLogout,
    required void Function(BuildContext context) onChangePassword,
    required List<Widget> Function(BuildContext context, String query)
    searchData,
    String? logoUrl,
    String? logoNamed,
    VoidCallback? initialState,
    bool bypassPermission = false,
    Widget? placeholderMenuList,
    Widget? welcomePage,
    DataTableSearchMode searchMode = DataTableSearchMode.submit,
    bool tableHoverEffect = false,
    bool withAppearance = false,
    bool showChangePassword = true,
    bool? showMenuName,
    Widget? keepLoginWidget,
    bool showConnectionStatus = false,
    bool showSearchShortcut = false,
    bool showOnlyMenuTab = false,
    VoidCallback? onUpdateWeb,
    String? accountAvatarUrl,
    void Function(BuildContext context)? onProfileTap,
  }) {
    customWelcomePage = welcomePage;
    tableSearchMode = searchMode;
    enableHoverEffect = tableHoverEffect;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MenuBloc(logoUrl: logoUrl, logoNamedUrl: logoNamed),
        ),
        BlocProvider(create: (_) => MenuCollapseBloc()),
        BlocProvider.value(value: SidebarMenuDisplayBloc.instance),
        BlocProvider.value(value: SidebarPositionBloc.instance),
      ],
      child: MenuPage._(
        menu,
        accountPermissions,
        accountName,
        accountSubtitle,
        onLogout,
        appName,
        onChangePassword,
        searchData,
        logoUrl,
        logoNamed,
        initialState,
        bypassPermission,
        placeholderMenuList,
        searchMode,
        tableHoverEffect,
        welcomePage,
        withAppearance: withAppearance,
        showChangePassword: showChangePassword,
        showMenuName: showMenuName,
        keepLoginWidget: keepLoginWidget,
        showConnectionStatus: showConnectionStatus,
        showSearchShortcut: showSearchShortcut,
        showOnlyMenuTab: showOnlyMenuTab,
        onUpdateWeb: onUpdateWeb,
        accountAvatarUrl: accountAvatarUrl,
        onProfileTap: onProfileTap,
      ),
    );
  }

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    widget.initialState?.call();
  }

  Widget _buildContent(ScreenIdentifier screenIdentifier) {
    return BlocListener<MenuBloc, MenuState>(
      bloc: MenuBloc.instance,
      listener: (context, state) {
        if (state.triggerCloseDrawer) {
          _scaffoldKey.currentState?.closeDrawer();
        }
      },
      child: BlocBuilder<SidebarPositionBloc, SidebarPosition>(
        bloc: SidebarPositionBloc.instance,
        builder: (context, sidebarPosition) {
          final isTopBar = sidebarPosition.isTopBar;
          return Stack(
            children: [
              MenuContent(
                appName: widget.appName,
                showConnectionStatus: widget.showConnectionStatus,
              ),
              _buildTopBar(isTopBarNav: isTopBar),
              if (isTopBar)
                Positioned(
                  top: topBarHeight,
                  left: 0,
                  right: 0,
                  child: Visibility(
                    visible: screenIdentifier.conditions(sm: false, md: true),
                    child: MenuTopNav(
                      menu: widget.menu,
                      accountPermission: widget.accountPermissions,
                      bypassPermission: widget.bypassPermission,
                      showMenuName: widget.showMenuName,
                    ),
                  ),
                )
              else
                _buildSideNav(screenIdentifier),
              const Align(
                alignment: Alignment.bottomRight,
                child: VersionInfo(),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collapse = context.read<MenuCollapseBloc>();
    return Shortcuts(
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.keyS, alt: true):
            SearchIntent(),
        LogicalKeySet(
              LogicalKeyboardKey.shift,
              LogicalKeyboardKey.alt,
              LogicalKeyboardKey.keyT,
            ):
            GoToTicketIntent(),
        LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyD):
            MenuCollapseIntent(),
      },
      child: Actions(
        actions: {
          SearchIntent: CallbackAction(
            onInvoke: (i) {
              showSearchDialog(
                context: context,
                menu: widget.menu,
                accountPermissions: widget.accountPermissions,
                searchData: widget.searchData,
                placeholderMenuList: widget.placeholderMenuList,
                showOnlyMenuTab: widget.showOnlyMenuTab,
              );
              return null;
            },
          ),
          MenuCollapseIntent: CallbackAction(
            onInvoke: (i) {
              if (SidebarPositionBloc.instance.state.isSidebar) {
                collapse.add(!collapse.state);
              }
              return null;
            },
          ),
        },
        child: BlocBuilder<MenuCollapseBloc, bool>(
          builder: (context, collapsed) {
            return ScreenIdentifierBuilder(
              builder: (context, screenIdentifier) {
                // Controlled by user collapse state
                return Scaffold(
                  key: _scaffoldKey,
                  drawer: MenuSideNav(
                    bypassPermission: widget.bypassPermission,
                    logoNamedUrl: widget.logoNamed,
                    logoUrl: widget.logoUrl,
                    noCollapse: true,
                    menu: widget.menu,
                    accountPermission: widget.accountPermissions,
                    showMenuName: widget.showMenuName,
                  ),
                  body: _Boxed(
                    enabled: false,
                    child: _buildContent(screenIdentifier),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSideNav(ScreenIdentifier screenIdentifier) {
    return Visibility(
      visible: screenIdentifier.conditions(sm: false, md: true),
      child: MenuSideNav(
        logoNamedUrl: widget.logoNamed,
        logoUrl: widget.logoUrl,
        menu: widget.menu,
        accountPermission: widget.accountPermissions,
        showMenuName: widget.showMenuName,
        drawerTriggered: () {
          _scaffoldKey.currentState?.openDrawer();
        },
        bypassPermission: widget.bypassPermission,
      ),
    );
  }

  TopBar _buildTopBar({bool isTopBarNav = false}) {
    return TopBar(
      logoNamedUrl: widget.logoNamed,
      logoUrl: widget.logoUrl,
      isTopBarNav: isTopBarNav,
      searchData: widget.searchData,
      menu: widget.menu,
      accountName: widget.userName,
      accountSubtitle: widget.userSubtitle,
      accountAvatarUrl: widget.accountAvatarUrl,
      onProfileTap: widget.onProfileTap,
      accountPermission: widget.accountPermissions,
      onLogout: widget.onLogout,
      onChangePassword: widget.onChangePassword,
      placeholderMenuList: widget.placeholderMenuList,
      withAppearance: widget.withAppearance,
      showChangePassword: widget.showChangePassword,
      keepLoginWidget: widget.keepLoginWidget,
      showSearchShortcut: widget.showSearchShortcut,
      showOnlyMenuTab: widget.showOnlyMenuTab,
      onUpdateWeb: widget.onUpdateWeb,
      drawerTriggered: () {
        _scaffoldKey.currentState?.openDrawer();
      },
    );
  }
}

class _Boxed extends StatelessWidget {
  const _Boxed({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Container(
          decoration: BoxDecoration(
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 40)],
            borderRadius: BorderRadius.circular(24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: child,
          ),
        ),
      ),
    );
  }
}

class VersionInfo extends StatelessWidget {
  const VersionInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Opacity(
        opacity: 0.3,
        child: FutureBuilder(
          builder: (context, snapshot) {
            return Text(
              snapshot.data?.version ?? '',
              style: const TextStyle(fontSize: 12),
            );
          },
          future: PackageInfo.fromPlatform(),
        ),
      ),
    );
  }
}

class GoToTicketIntent extends Intent {}

class MenuCollapseIntent extends Intent {}
