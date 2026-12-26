import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/services/session_service.dart';
import '../core/widgets/modern_drawer.dart';

class UserShell extends ConsumerStatefulWidget {
  final Widget child;
  final String location;
  const UserShell({super.key, required this.child, required this.location});

  @override
  ConsumerState<UserShell> createState() => _UserShellState();
}

class _UserShellState extends ConsumerState<UserShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _tabs = [
    ('/workout', 'Training', Icons.fitness_center),
    ('/nutrition', 'Nutrition', Icons.restaurant_menu),
    ('/store', 'Store', Icons.shopping_bag_outlined),
    ('/coaches', 'Coaches', Icons.groups_outlined),
    ('/profile', 'Profile', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final index = _tabs.indexWhere((t) => widget.location.startsWith(t.$1));
    return Scaffold(
      key: _scaffoldKey,
      drawer: ModernDrawer(currentLocation: widget.location),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(_getPageTitle()),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2F6BCB), Color(0xFF1E88E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => context.go(_tabs[i].$1),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(icon: Icon(t.$3), label: t.$2),
        ],
      ),
    );
  }

  String _getPageTitle() {
    for (final tab in _tabs) {
      if (widget.location.startsWith(tab.$1)) return tab.$2;
    }
    return 'FitTrack';
  }
}