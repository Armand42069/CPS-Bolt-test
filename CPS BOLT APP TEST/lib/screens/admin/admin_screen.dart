import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: [
          _buildAdminCard(
            context,
            icon: Icons.people_outlined,
            title: 'User Management',
            subtitle: 'Manage users',
            onTap: () {},
          ),
          _buildAdminCard(
            context,
            icon: Icons.inventory_outlined,
            title: 'Product Management',
            subtitle: 'Manage products',
            onTap: () {},
          ),
          _buildAdminCard(
            context,
            icon: Icons.person_add_outlined,
            title: 'Access Requests',
            subtitle: 'Review requests',
            onTap: () {},
          ),
          _buildAdminCard(
            context,
            icon: Icons.settings_outlined,
            title: 'System Settings',
            subtitle: 'Configure system',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Theme.of(context).primaryColor),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
