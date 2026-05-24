import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'widgets/app_bottom_nav_bar.dart';

class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainShellScope(
      navigationShell: navigationShell,
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onTap,
        ),
      ),
    );
  }
}

/// Exposes the [StatefulNavigationShell] so descendants can switch branches
/// via [goBranch] instead of using `context.go(...)`, which would bypass the
/// shell's branch state and leave the bottom nav out of sync.
class MainShellScope extends InheritedWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellScope({
    super.key,
    required this.navigationShell,
    required super.child,
  });

  static MainShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MainShellScope>();

  static MainShellScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null,
        'MainShellScope.of() called outside of a MainShell subtree.');
    return scope!;
  }

  void goBranch(int index, {bool initialLocation = false}) {
    navigationShell.goBranch(
      index,
      initialLocation:
          initialLocation || index == navigationShell.currentIndex,
    );
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) =>
      oldWidget.navigationShell != navigationShell;
}

/// Bottom-nav branch indices, matching the order of branches in app_router.
class MainShellBranches {
  MainShellBranches._();
  static const int home = 0;
  static const int categories = 1;
  static const int chat = 2;
  static const int marketplace = 3;
  static const int settings = 4;
}
