import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'app_drawer.dart';

/// Base scaffold with consistent layout
class BaseScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final UserModel? currentUser;
  final String currentScreen;
  final Widget? floatingActionButton;
  final List<Widget>? actions;
  final bool showDrawer;
  final PreferredSizeWidget? bottom;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  const BaseScaffold({
    super.key,
    required this.title,
    required this.body,
    this.currentUser,
    this.currentScreen = '',
    this.floatingActionButton,
    this.actions,
    this.showDrawer = true,
    this.bottom,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(title),
        actions: actions,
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

/// Base scaffold with loading state
class BaseScaffoldWithLoading extends StatelessWidget {
  final String title;
  final Widget body;
  final bool isLoading;
  final String? loadingMessage;
  final UserModel? currentUser;
  final String currentScreen;
  final Widget? floatingActionButton;
  final List<Widget>? actions;

  const BaseScaffoldWithLoading({
    super.key,
    required this.title,
    required this.body,
    required this.isLoading,
    this.loadingMessage,
    this.currentUser,
    this.currentScreen = '',
    this.floatingActionButton,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: title,
      currentUser: currentUser,
      currentScreen: currentScreen,
      floatingActionButton: floatingActionButton,
      actions: actions,
      body: Stack(
        children: [
          body,
          if (isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppConstants.primaryColor,
                      ),
                    ),
                    if (loadingMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        loadingMessage!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
