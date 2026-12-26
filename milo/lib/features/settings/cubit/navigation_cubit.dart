import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:milo/core/storage/preferences_service.dart';

enum NavigationView { navbar, gridView }

enum NavigationTab {
  home,
  notes,
  chat,
  shop,
  social;

  String get label => switch (this) {
    home => 'Home',
    notes => 'Notes',
    chat => 'Chat',
    shop => 'Shop',
    social => 'Social',
  };

  String get route => switch (this) {
    home => '/',
    notes => '/notebook',
    chat => '/chat',
    shop => '/shop',
    social => '/social',
  };

  IconData get icon => switch (this) {
    home => LucideIcons.home,
    notes => LucideIcons.bookOpen,
    chat => LucideIcons.messageCircleMore,
    shop => LucideIcons.store,
    social => LucideIcons.pyramid,
  };

  bool get isRequired => this == home || this == notes;
}

class NavigationState {
  const NavigationState({
    required this.view,
    required this.tabOrder,
    required this.hiddenTabs,
  });

  final NavigationView view;
  final List<NavigationTab> tabOrder;
  final Set<NavigationTab> hiddenTabs;

  List<NavigationTab> get visibleTabs =>
      tabOrder.where((tab) => !hiddenTabs.contains(tab)).toList();

  bool isTabVisible(NavigationTab tab) => !hiddenTabs.contains(tab);
}

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit(this._preferences) : super(_initial(_preferences));

  final PreferencesService _preferences;

  static NavigationState _initial(PreferencesService preferences) {
    final savedOrder = preferences.navigationTabOrder;
    final savedHidden = preferences.hiddenNavigationTabs;

    final order = [
      ...savedOrder
          .map(
            (name) => NavigationTab.values.firstWhere(
              (tab) => tab.name == name,
              orElse: () => NavigationTab.home,
            ),
          )
          .where((tab) => savedOrder.contains(tab.name)),
      ...NavigationTab.values.where((tab) => !savedOrder.contains(tab.name)),
    ];

    final hidden = NavigationTab.values
        .where((tab) => !tab.isRequired && savedHidden.contains(tab.name))
        .toSet();

    return NavigationState(
      view: NavigationView.values.firstWhere(
        (view) => view.name == preferences.navigationView,
        orElse: () => NavigationView.navbar,
      ),
      tabOrder: order,
      hiddenTabs: hidden,
    );
  }

  Future<void> setView(NavigationView view) async {
    if (view == state.view) return;

    await _preferences.setNavigationView(view.name);

    emit(
      NavigationState(
        view: view,
        tabOrder: state.tabOrder,
        hiddenTabs: state.hiddenTabs,
      ),
    );
  }

  Future<void> setTabVisible(NavigationTab tab, bool visible) async {
    if (tab.isRequired || state.isTabVisible(tab) == visible) return;

    final hidden = {...state.hiddenTabs};

    if (visible) {
      hidden.remove(tab);
    } else {
      hidden.add(tab);
    }

    await _preferences.setHiddenNavigationTabs(
      hidden.map((tab) => tab.name).toList(),
    );

    emit(
      NavigationState(
        view: state.view,
        tabOrder: state.tabOrder,
        hiddenTabs: hidden,
      ),
    );
  }

  Future<void> reorderTabs(int oldIndex, int newIndex) async {
    if (oldIndex < 0 ||
        oldIndex >= state.tabOrder.length ||
        newIndex < 0 ||
        newIndex >= state.tabOrder.length ||
        oldIndex == newIndex) {
      return;
    }

    final tabs = [...state.tabOrder];
    final tab = tabs.removeAt(oldIndex);
    tabs.insert(newIndex, tab);

    await _preferences.setNavigationTabOrder(
      tabs.map((tab) => tab.name).toList(),
    );

    emit(
      NavigationState(
        view: state.view,
        tabOrder: tabs,
        hiddenTabs: state.hiddenTabs,
      ),
    );
  }
}
