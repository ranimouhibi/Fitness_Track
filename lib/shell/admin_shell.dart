import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/services/session_service.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/modern_drawer.dart';

class AdminShell extends ConsumerStatefulWidget {
  final Widget child;
  final String location;
  const AdminShell({super.key, required this.child, required this.location});

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _tabs = [
    ('/admin/training', 'Training', Icons.fitness_center),
    ('/admin/nutrition', 'Nutrition', Icons.restaurant_menu),
    ('/admin/store', 'Store', Icons.shopping_bag_outlined),
    ('/admin/coaches', 'Coaches', Icons.groups_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final index = _tabs.indexWhere((t) => widget.location.startsWith(t.$1));
    
    return Scaffold(
      key: _scaffoldKey,
      drawer: ModernDrawer(currentLocation: widget.location),
      body: widget.child,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        backgroundColor: const Color(0xFF2F6BCB),
        child: const Icon(Icons.menu, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => context.go(_tabs[i].$1),
        height: 65,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Icon(t.$3),
              label: t.$2,
            ),
        ],
      ),
    );
  }
}
