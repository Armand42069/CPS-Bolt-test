import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import '../services/auth_service.dart';
import 'confirmation_dialog.dart';

/// Main application drawer
class AppDrawer extends StatelessWidget {
  final UserModel currentUser;
  final String currentScreen;

  const AppDrawer({
    super.key,
    required this.currentUser,
    required this.currentScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMainSection(context),
                const Divider(),
                _buildAdminSection(context),
                const Divider(),
                _buildUserSection(context),
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return DrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppConstants.primaryColor,
            AppConstants.darkOrangeColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: 35,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${currentUser.firstName} ${currentUser.lastName}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            currentUser.email ?? '',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainSection(BuildContext context) {
    return Column(
      children: [
        _buildMenuItem(
          context,
          icon: Icons.home,
          title: 'Home',
          route: '/home',
          isSelected: currentScreen == 'home',
        ),
        _buildMenuItem(
          context,
          icon: Icons.description,
          title: 'Quotes',
          route: '/quotes',
          isSelected: currentScreen == 'quotes',
        ),
        _buildMenuItem(
          context,
          icon: Icons.people,
          title: 'Clients',
          route: '/clients',
          isSelected: currentScreen == 'clients',
        ),
        _buildMenuItem(
          context,
          icon: Icons.assessment,
          title: 'Reports',
          route: '/reports',
          isSelected: currentScreen == 'reports',
        ),
      ],
    );
  }

  Widget _buildAdminSection(BuildContext context) {
    if (currentUser.role != 'admin') {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'ADMINISTRATION',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
        ),
        _buildMenuItem(
          context,
          icon: Icons.admin_panel_settings,
          title: 'Admin Panel',
          route: '/admin',
          isSelected: currentScreen == 'admin',
        ),
        _buildMenuItem(
          context,
          icon: Icons.settings,
          title: 'Settings',
          route: '/settings',
          isSelected: currentScreen == 'settings',
        ),
      ],
    );
  }

  Widget _buildUserSection(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'ACCOUNT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
        ),
        _buildMenuItem(
          context,
          icon: Icons.info_outline,
          title: 'About',
          onTap: () => _showAboutDialog(context),
        ),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? route,
    VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppConstants.primaryColor : AppConstants.textSecondaryColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppConstants.primaryColor : AppConstants.textPrimaryColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppConstants.primaryColor.withOpacity(0.1),
      onTap: () {
        Navigator.pop(context);
        if (onTap != null) {
          onTap();
        } else if (route != null && !isSelected) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade800,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.logout, color: AppConstants.errorColor),
            title: const Text(
              'Logout',
              style: TextStyle(color: AppConstants.errorColor),
            ),
            onTap: () => _handleLogout(context),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppConstants.appName} v${AppConstants.appVersion}',
            style: TextStyle(
              fontSize: 10,
              color: AppConstants.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: const Icon(
        Icons.business,
        size: 48,
        color: AppConstants.primaryColor,
      ),
      children: [
        const SizedBox(height: 16),
        Text(AppConstants.appTagline),
        const SizedBox(height: 8),
        Text(AppConstants.companyName),
        Text(AppConstants.companyLocation),
        const SizedBox(height: 8),
        Text('Phone: ${AppConstants.companyPhone}'),
        Text('Email: ${AppConstants.companyEmail}'),
      ],
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await ConfirmationDialog.showLogoutConfirmation(context);
    if (confirmed && context.mounted) {
      final authService = AuthService();
      await authService.signOut();
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }
}
