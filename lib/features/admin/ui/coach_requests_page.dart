import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../coaching/ui/coaches_page.dart';
import '../ui/requests_inbox_page.dart';

class CoachRequestsPage extends StatefulWidget {
  const CoachRequestsPage({super.key});

  @override
  State<CoachRequestsPage> createState() => _CoachRequestsPageState();
}

class _CoachRequestsPageState extends State<CoachRequestsPage> with SingleTickerProviderStateMixin {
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
              child: Icon(Icons.groups, color: Colors.white, size: 22),
            ),
            SizedBox(width: 12),
            Text(
              'Coaches Management',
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
              icon: Icon(Icons.people_outline, size: 20),
              text: 'All Coaches',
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
          CoachesPage(isAdminView: true),
          RequestsInboxPage(),
        ],
      ),
    );
  }
}
