import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';

class ModernDrawer extends ConsumerStatefulWidget {
  final String currentLocation;
  
  const ModernDrawer({super.key, required this.currentLocation});

  @override
  ConsumerState<ModernDrawer> createState() => _ModernDrawerState();
}

class _ModernDrawerState extends ConsumerState<ModernDrawer> {
  bool _storeExpanded = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final role = session?.role.name ?? 'user';
    
    return Drawer(
      backgroundColor: Colors.grey.shade50,
      child: SafeArea(
        child: Column(
          children: [
            // Header Card avec profil
            _buildHeaderCard(session, role),
            
            const SizedBox(height: 8),
            
            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildMenuItem(
                    icon: Icons.fitness_center,
                    label: 'Training',
                    route: _getRoute(role, 'training'),
                  ),
                  
                  _buildMenuItem(
                    icon: Icons.restaurant_menu,
                    label: 'Nutrition',
                    route: _getRoute(role, 'nutrition'),
                  ),
                  
                  // Store avec sous-menu
                  _buildExpandableMenuItem(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Store',
                    isExpanded: _storeExpanded,
                    onTap: () => setState(() => _storeExpanded = !_storeExpanded),
                    children: _getStoreSubMenu(role),
                  ),
                  
                  if (role == 'admin')
                    _buildMenuItem(
                      icon: Icons.groups_outlined,
                      label: 'Coaches',
                      route: '/admin/coaches',
                    ),
                  
                  if (role == 'coach')
                    _buildMenuItem(
                      icon: Icons.work_outline,
                      label: 'Jobs',
                      route: '/coach/jobs',
                    ),
                  
                  if (role == 'client')
                    _buildMenuItem(
                      icon: Icons.groups_outlined,
                      label: 'Coaches',
                      route: '/coaches',
                    ),
                  
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    label: 'Profile',
                    route: _getRoute(role, 'profile'),
                  ),
                ],
              ),
            ),
            
            // Bouton déconnexion
            _buildLogoutButton(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(SessionUser? session, String role) {
    final roleLabel = role == 'admin' ? 'ADMIN' : role == 'coach' ? 'COACH' : 'CLIENT';
    final roleColor = role == 'admin' ? Colors.orange : role == 'coach' ? Colors.green : AppColors.primary;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2F6BCB), Color(0xFF1E88E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Logo/Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.fitness_center,
                  color: Color(0xFF2F6BCB),
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FitTrack',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'Votre espace fitness',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // User Info Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.3),
                  radius: 20,
                  child: Text(
                    session?.firstName?.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${session?.firstName ?? ''} ${session?.lastName ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        session?.email ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    roleLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required String route,
  }) {
    final isSelected = widget.currentLocation.startsWith(route);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isSelected 
            ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5)
            : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 15,
            color: isSelected ? AppColors.primary : Colors.black87,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isSelected ? AppColors.primary : Colors.grey.shade400,
        ),
        onTap: () {
          Navigator.pop(context);
          context.go(route);
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildExpandableMenuItem({
    required IconData icon,
    required String label,
    required bool isExpanded,
    required VoidCallback onTap,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            title: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.expand_less : Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
            onTap: onTap,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          if (isExpanded) ...children,
        ],
      ),
    );
  }

  Widget _buildSubMenuItem({
    required IconData icon,
    required String label,
    required String route,
  }) {
    final isSelected = widget.currentLocation == route;
    
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 8, bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.softBlue : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primary : Colors.grey.shade600,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 14,
            color: isSelected ? AppColors.primary : Colors.black87,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          context.go(route);
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        minLeadingWidth: 20,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200, width: 1),
        ),
        child: ListTile(
          leading: const Icon(Icons.logout, color: Colors.red, size: 22),
          title: const Text(
            'Déconnexion',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          onTap: () => _showLogoutDialog(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(sessionProvider.notifier).signOut();
              Navigator.pop(context);
              Navigator.pop(context); // Close drawer
              context.go('/login');
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  String _getRoute(String role, String section) {
    if (role == 'admin') return '/admin/$section';
    if (role == 'coach') return '/coach/$section';
    if (section == 'training') return '/workout';
    return '/$section';
  }

  List<Widget> _getStoreSubMenu(String role) {
    if (role == 'admin') {
      return [
        _buildSubMenuItem(
          icon: Icons.inventory_2_outlined,
          label: 'Gestion Produits',
          route: '/admin/store',
        ),
        _buildSubMenuItem(
          icon: Icons.receipt_long_outlined,
          label: 'Commandes',
          route: '/admin/store/orders',
        ),
      ];
    } else if (role == 'coach') {
      return [
        _buildSubMenuItem(
          icon: Icons.shopping_bag_outlined,
          label: 'Catalogue',
          route: '/coach/store',
        ),
        _buildSubMenuItem(
          icon: Icons.favorite_outline,
          label: 'Ma Wishlist',
          route: '/coach/store/wishlist',
        ),
        _buildSubMenuItem(
          icon: Icons.shopping_cart_outlined,
          label: 'Mon Panier',
          route: '/coach/store/cart',
        ),
        _buildSubMenuItem(
          icon: Icons.receipt_outlined,
          label: 'Mes Commandes',
          route: '/coach/store/orders',
        ),
      ];
    } else {
      // Client (user role)
      return [
        _buildSubMenuItem(
          icon: Icons.shopping_bag_outlined,
          label: 'Catalogue',
          route: '/store',
        ),
        _buildSubMenuItem(
          icon: Icons.favorite_outline,
          label: 'Ma Wishlist',
          route: '/store/wishlist',
        ),
        _buildSubMenuItem(
          icon: Icons.shopping_cart_outlined,
          label: 'Mon Panier',
          route: '/store/cart',
        ),
        _buildSubMenuItem(
          icon: Icons.receipt_outlined,
          label: 'Mes Commandes',
          route: '/store/orders',
        ),
      ];
    }
  }
}
