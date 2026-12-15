import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../store/ui/store_admin_page.dart';
import '../../store/ui/admin_orders_page.dart';
import '../../store/ui/store_stats_page.dart';

class AdminStoreManagementPage extends StatefulWidget {
  const AdminStoreManagementPage({super.key});

  @override
  State<AdminStoreManagementPage> createState() => _AdminStoreManagementPageState();
}

class _AdminStoreManagementPageState extends State<AdminStoreManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(55),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2F6BCB), Color(0xFF173B7A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
              tabs: [
                Tab(
                  icon: Icon(Icons.inventory_2_outlined, size: 22),
                  text: 'Products',
                ),
                Tab(
                  icon: Icon(Icons.receipt_long_outlined, size: 22),
                  text: 'Orders',
                ),
                Tab(
                  icon: Icon(Icons.bar_chart_outlined, size: 22),
                  text: 'Stats',
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          StoreAdminPage(embedded: true),
          AdminOrdersPage(embedded: true),
          StoreStatsPage(),
        ],
      ),
    );
  }
}
