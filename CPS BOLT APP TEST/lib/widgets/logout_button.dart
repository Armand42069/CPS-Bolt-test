import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import 'confirmation_dialog.dart';

/// Logout button widget
class LogoutButton extends StatelessWidget {
  final VoidCallback? onLogoutSuccess;
  final bool showIcon;
  final bool showText;

  const LogoutButton({
    super.key,
    this.onLogoutSuccess,
    this.showIcon = true,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: showIcon
          ? const Icon(Icons.logout, color: AppConstants.errorColor)
          : null,
      title: showText
          ? const Text(
              'Logout',
              style: TextStyle(color: AppConstants.errorColor),
            )
          : null,
      onTap: () => _handleLogout(context),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await ConfirmationDialog.showLogoutConfirmation(context);
    
    if (confirmed && context.mounted) {
      try {
        final authService = AuthService();
        await authService.signOut();
        
        if (context.mounted) {
          if (onLogoutSuccess != null) {
            onLogoutSuccess!();
          } else {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error logging out: $e')),
          );
        }
      }
    }
  }
}

/// Logout icon button
class LogoutIconButton extends StatelessWidget {
  final VoidCallback? onLogoutSuccess;

  const LogoutIconButton({
    super.key,
    this.onLogoutSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.logout, color: AppConstants.errorColor),
      onPressed: () => _handleLogout(context),
      tooltip: 'Logout',
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await ConfirmationDialog.showLogoutConfirmation(context);
    
    if (confirmed && context.mounted) {
      try {
        final authService = AuthService();
        await authService.signOut();
        
        if (context.mounted) {
          if (onLogoutSuccess != null) {
            onLogoutSuccess!();
          } else {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error logging out: $e')),
          );
        }
      }
    }
  }
}
