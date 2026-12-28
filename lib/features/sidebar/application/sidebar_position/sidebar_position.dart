import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

enum SidebarPosition {
  sidebar,
  topBar;

  String get label {
    switch (this) {
      case SidebarPosition.sidebar:
        return 'Sidebar';
      case SidebarPosition.topBar:
        return 'Top Bar';
    }
  }

  String get description {
    switch (this) {
      case SidebarPosition.sidebar:
        return 'Display navigation menu on the left side of the page '
            '(Default)';
      case SidebarPosition.topBar:
        return 'Move navigation menu below the top navigation bar for a '
            'full-width view';
    }
  }

  IconData get icon {
    switch (this) {
      case SidebarPosition.sidebar:
        return Icons.view_sidebar_rounded;
      case SidebarPosition.topBar:
        return Icons.web_asset_rounded;
    }
  }

  bool get isTopBar => this == SidebarPosition.topBar;
  bool get isSidebar => this == SidebarPosition.sidebar;
}

class SidebarPositionBloc
    extends HydratedBloc<SidebarPosition, SidebarPosition> {
  SidebarPositionBloc([
    super.initial = SidebarPosition.sidebar,
  ]) {
    on<SidebarPosition>((event, emit) {
      emit(event);
    });
  }

  static SidebarPositionBloc? _instance;
  // ignore: prefer_constructors_over_static_methods
  static SidebarPositionBloc get instance =>
      _instance ??= SidebarPositionBloc();
  static set instance(SidebarPositionBloc bloc) => _instance = bloc;

  @override
  SidebarPosition? fromJson(Map<String, dynamic> json) {
    try {
      final value = json['value'] as String?;
      if (value == 'topBar') {
        return SidebarPosition.topBar;
      }
      return SidebarPosition.sidebar;
    } catch (_) {
      return SidebarPosition.sidebar;
    }
  }

  @override
  Map<String, dynamic>? toJson(SidebarPosition state) {
    return {'value': state.name};
  }
}
