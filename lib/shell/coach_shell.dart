import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/services/session_service.dart';

class CoachShell extends ConsumerWidget {
  final Widget child;
  final String location;
  const CoachShell({super.key, required this.child, required this.location});

  static const _tabs = [
    ('/coach/training', 'Training', Icons.fitness_center),
    ('/coach/nutrition', 'Nutrition', Icons.restaurant_menu),
    ('/coach/store', 'Store', Icons.shopping_bag_outlined),
    ('/coach/jobs', 'Jobs', Icons.work_outline),
    ('/coach/profile', 'Profile', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = _tabs.indexWhere((t) => location.startsWith(t.$1));
    return Scaffold(
      body: child,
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
}