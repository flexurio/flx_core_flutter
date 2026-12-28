import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:screen_identifier/screen_identifier.dart';

class MenuContent extends StatelessWidget {
  const MenuContent({
    required this.appName,
    this.showConnectionStatus = false,
    super.key,
  });

  final String appName;
  final bool showConnectionStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<SidebarPositionBloc, SidebarPosition>(
      bloc: SidebarPositionBloc.instance,
      builder: (context, sidebarPosition) {
        final isTopBar = sidebarPosition.isTopBar;
        return BlocBuilder<MenuCollapseBloc, bool>(
          builder: (context, state) {
            return ScreenIdentifierBuilder(
              builder: (context, screenIdentifier) {
                return AnimatedContainer(
                  decoration: BoxDecoration(color: theme.cardColor),
                  duration: const Duration(milliseconds: 200),
                  padding: screenIdentifier.conditions(
                    md: EdgeInsets.only(
                      left: isTopBar
                          ? paddingHorizontalPage
                          : (state ? sideNavWidthCollapsed : sideNavWidth),
                      bottom: 24,
                      right: paddingHorizontalPage,
                      top: isTopBar
                          ? topBarHeight + topNavBarHeight + 16
                          : topBarHeight,
                    ),
                    sm: const EdgeInsets.only(top: 64),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: theme.modeCondition(
                                  const [Color(0xFFF5F7FB), Color(0xFFEEF2FF)],
                                  [
                                    theme.scaffoldBackgroundColor,
                                    theme.scaffoldBackgroundColor,
                                  ],
                                ),
                              ),
                            ),
                            child: Stack(
                              children: [
                                BlocBuilder<MenuBloc, MenuState>(
                                  bloc: MenuBloc.instance,
                                  builder: (context, state) {
                                    return MaterialApp(
                                      key: ValueKey(state.label),
                                      title: '$appName - ${state.label}',
                                      debugShowCheckedModeBanner: false,
                                      theme: theme,
                                      home: Material(
                                        color: Colors.transparent,
                                        child: state.home,
                                      ),
                                    );
                                  },
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  left: 0,
                                  child:
                                      showConnectionStatus
                                          ? const ConnectionStatusIndicator(
                                            autoHide: true,
                                          )
                                          : const OfflineIndicator(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
