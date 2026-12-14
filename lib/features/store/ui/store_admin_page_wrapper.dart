import 'package:flutter/material.dart';
import 'store_admin_page.dart';

/// Wrapper qui enlève l'AppBar de StoreAdminPage
class StoreAdminPageWrapper extends StatelessWidget {
  const StoreAdminPageWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const StoreAdminPage();
  }
}
