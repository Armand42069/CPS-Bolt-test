import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'app_drawer.dart';
import 'notification_bell.dart';
import 'supabase_status_widget.dart';

/// Global base scaffold with all common features
class GlobalBaseScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final UserModel? currentUser;
  final String currentScreen;
  final Widget? floatingActionButton;
  final List<Widget>? additionalActions;
  final bool showDrawer;
  final bool showNotifications;
  final bool showStatus;
  final PreferredSizeWidget? bottom;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool centerTitle;

  const GlobalBaseScaffold({
    super.key,
    required this.title,
    required this.body,
    this.currentUser,
    this.currentScreen = '',
    this.floatingActionButton,
    this.additionalActions,
    this.showDrawer = true,
    this.showNotifications = true,
    this.showStatus = true,
    this.bottom,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(title),
        centerTitle: centerTitle,
        actions: [
          if (additionalActions != null) ...additionalActions!,
          if (showNotifications) const NotificationBell(),
          if (showStatus) const SupabaseStatusWidget(),
          const SizedBox(width: 8),
        ],
        bottom: bottom,
      ),
      drawer: showDrawer && currentUser != null
          ? AppDrawer(
              currentUser: currentUser!,
              currentScreen: currentScreen,
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
