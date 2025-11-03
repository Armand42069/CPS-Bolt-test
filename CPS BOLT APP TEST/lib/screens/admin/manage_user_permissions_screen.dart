import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/permission_model.dart';
import '../../services/permission_service.dart';
import '../../utils/constants.dart';
import '../../utils/logger.dart';
import '../../widgets/global_base_scaffold.dart';
import '../../widgets/loading_indicator.dart';

/// Manage user permissions screen
class ManageUserPermissionsScreen extends StatefulWidget {
  final UserModel currentUser;
  final UserModel userToManage;

  const ManageUserPermissionsScreen({
    super.key,
    required this.currentUser,
    required this.userToManage,
  });

  @override
  State<ManageUserPermissionsScreen> createState() => _ManageUserPermissionsScreenState();
}

class _ManageUserPermissionsScreenState extends State<ManageUserPermissionsScreen> {
  final PermissionService _permissionService = PermissionService();
  
  List<PermissionModel> _userPermissions = [];
  List<String> _allPermissions = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    setState(() => _isLoading = true);

    try {
      final userPerms = await _permissionService.getUserPermissions(widget.userToManage.id!);
      final allPerms = _permissionService.getAllPermissions();

      setState(() {
        _userPermissions = userPerms;
        _allPermissions = allPerms;
        _isLoading = false;
      });
    } catch (e) {
      Logger.error('Error loading permissions: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading permissions: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  bool _hasPermission(String permission) {
    return _userPermissions.any((p) => p.permissionName == permission && p.isGranted);
  }

  Future<void> _togglePermission(String permission, bool value) async {
    setState(() => _isSaving = true);

    try {
      bool success;
      if (value) {
        success = await _permissionService.grantPermission(widget.userToManage.id!, permission);
      } else {
        success = await _permissionService.revokePermission(widget.userToManage.id!, permission);
      }

      if (success) {
        await _loadPermissions();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Permission ${value ? 'granted' : 'revoked'}')),
          );
        }
      }
    } catch (e) {
      Logger.error('Error toggling permission: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating permission: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBaseScaffold(
      title: 'Manage Permissions',
      currentUser: widget.currentUser,
      currentScreen: 'manage_permissions',
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppConstants.primaryColor,
                      child: Text(
                        _getInitials(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.userToManage.firstName} ${widget.userToManage.lastName}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.userToManage.email ?? '',
                            style: TextStyle(
                              color: AppConstants.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.userToManage.role?.toUpperCase() ?? 'USER',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildPermissionSection('Quotes', [
          AppConstants.permissionViewQuotes,
          AppConstants.permissionCreateQuotes,
          AppConstants.permissionEditQuotes,
          AppConstants.permissionDeleteQuotes,
        ]),
        const SizedBox(height: 16),
        _buildPermissionSection('Clients', [
          AppConstants.permissionViewClients,
          AppConstants.permissionCreateClients,
          AppConstants.permissionEditClients,
          AppConstants.permissionDeleteClients,
        ]),
        const SizedBox(height: 16),
        _buildPermissionSection('Products', [
          AppConstants.permissionViewProducts,
          AppConstants.permissionCreateProducts,
          AppConstants.permissionEditProducts,
          AppConstants.permissionDeleteProducts,
        ]),
        const SizedBox(height: 16),
        _buildPermissionSection('Administration', [
          AppConstants.permissionViewReports,
          AppConstants.permissionManageUsers,
          AppConstants.permissionManageSettings,
        ]),
      ],
    );
  }

  Widget _buildPermissionSection(String title, List<String> permissions) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...permissions.map((permission) => _buildPermissionTile(permission)),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionTile(String permission) {
    final hasPermission = _hasPermission(permission);
    final displayName = _permissionService.getPermissionDisplayName(permission);

    return SwitchListTile(
      title: Text(displayName),
      value: hasPermission,
      onChanged: _isSaving ? null : (value) => _togglePermission(permission, value),
      contentPadding: EdgeInsets.zero,
    );
  }

  String _getInitials() {
    final first = widget.userToManage.firstName.isNotEmpty 
        ? widget.userToManage.firstName[0] 
        : '';
    final last = widget.userToManage.lastName.isNotEmpty 
        ? widget.userToManage.lastName[0] 
        : '';
    return (first + last).toUpperCase();
  }
}
