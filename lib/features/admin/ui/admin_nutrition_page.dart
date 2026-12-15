import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../nutrition/ui/nutrition_page.dart';
import '../../nutrition/ui/pending_foods_page.dart';

class AdminNutritionPage extends StatefulWidget {
  const AdminNutritionPage({super.key});

  @override
  State<AdminNutritionPage> createState() => _AdminNutritionPageState();
}

class _AdminNutritionPageState extends State<AdminNutritionPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2F6BCB), Color(0xFF173B7A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.restaurant_menu, color: Colors.white, size: 22),
            ),
            SizedBox(width: 12),
            Text(
              'Nutrition Management',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          tabs: [
            Tab(
              icon: Icon(Icons.library_books_outlined, size: 20),
              text: 'Content',
            ),
            Tab(
              icon: Icon(Icons.pending_actions_outlined, size: 20),
              text: 'Requests',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          NutritionPage(isAdmin: true, embedded: true),
          PendingFoodsPage(),
        ],
      ),
    );
  }
}
