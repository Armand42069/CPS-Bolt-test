import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/permission_model.dart';
import '../utils/logger.dart';
import '../utils/constants.dart';

/// Service for managing user permissions
class PermissionService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Check if user has a specific permission
  Future<bool> hasPermission(String userId, String permission) async {
    try {
      Logger.debug('Checking permission $permission for user $userId');

      final response = await _supabase
          .from('permissions')
          .select()
          .eq('user_id', userId)
          .eq('permission_name', permission)
          .eq('is_granted', true)
          .maybeSingle();

      return response != null;
    } catch (e) {
      Logger.error('Error checking permission: $e');
      return false;
    }
  }

  /// Check if user has any of the specified permissions
  Future<bool> hasAnyPermission(String userId, List<String> permissions) async {
    for (final permission in permissions) {
      if (await hasPermission(userId, permission)) {
        return true;
      }
    }
    return false;
  }

  /// Check if user has all specified permissions
  Future<bool> hasAllPermissions(String userId, List<String> permissions) async {
    for (final permission in permissions) {
      if (!await hasPermission(userId, permission)) {
        return false;
      }
    }
    return true;
  }

  /// Get all permissions for a user
  Future<List<PermissionModel>> getUserPermissions(String userId) async {
    try {
      Logger.info('Fetching permissions for user $userId');

      final response = await _supabase
          .from('permissions')
          .select()
          .eq('user_id', userId);

      return response.map<PermissionModel>((json) => PermissionModel.fromJson(json)).toList();
    } catch (e) {
      Logger.error('Error fetching user permissions: $e');
      return [];
    }
  }

  /// Grant a permission to a user
  Future<bool> grantPermission(String userId, String permission) async {
    try {
      Logger.info('Granting permission $permission to user $userId');

      // Check if permission already exists
      final existing = await _supabase
          .from('permissions')
          .select()
          .eq('user_id', userId)
          .eq('permission_name', permission)
          .maybeSingle();

      if (existing != null) {
        // Update existing permission
        await _supabase
            .from('permissions')
            .update({'is_granted': true})
            .eq('user_id', userId)
            .eq('permission_name', permission);
      } else {
        // Create new permission
        await _supabase.from('permissions').insert({
          'user_id': userId,
          'permission_name': permission,
          'is_granted': true,
          'granted_at': DateTime.now().toIso8601String(),
        });
      }

      Logger.info('Permission granted successfully');
      return true;
    } catch (e) {
      Logger.error('Error granting permission: $e');
      return false;
    }
  }

  /// Revoke a permission from a user
  Future<bool> revokePermission(String userId, String permission) async {
    try {
      Logger.info('Revoking permission $permission from user $userId');

      await _supabase
          .from('permissions')
          .update({'is_granted': false})
          .eq('user_id', userId)
          .eq('permission_name', permission);

      Logger.info('Permission revoked successfully');
      return true;
    } catch (e) {
      Logger.error('Error revoking permission: $e');
      return false;
    }
  }

  /// Grant multiple permissions to a user
  Future<bool> grantPermissions(String userId, List<String> permissions) async {
    try {
      Logger.info('Granting ${permissions.length} permissions to user $userId');

      for (final permission in permissions) {
        await grantPermission(userId, permission);
      }

      return true;
    } catch (e) {
      Logger.error('Error granting permissions: $e');
      return false;
    }
  }

  /// Set user role and associated permissions
  Future<bool> setUserRole(String userId, String role) async {
    try {
      Logger.info('Setting role $role for user $userId');

      // Get role-based permissions
      final permissions = _getRolePermissions(role);

      // Clear existing permissions
      await _supabase
          .from('permissions')
          .delete()
          .eq('user_id', userId);

      // Grant new permissions
      await grantPermissions(userId, permissions);

      // Update user role
      await _supabase
          .from('users_extended')
          .update({'role': role})
          .eq('id', userId);

      Logger.info('User role set successfully');
      return true;
    } catch (e) {
      Logger.error('Error setting user role: $e');
      return false;
    }
  }

  /// Get permissions for a role
  List<String> _getRolePermissions(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return [
          AppConstants.permissionViewQuotes,
          AppConstants.permissionCreateQuotes,
          AppConstants.permissionEditQuotes,
          AppConstants.permissionDeleteQuotes,
          AppConstants.permissionViewClients,
          AppConstants.permissionCreateClients,
          AppConstants.permissionEditClients,
          AppConstants.permissionDeleteClients,
          AppConstants.permissionViewProducts,
          AppConstants.permissionCreateProducts,
          AppConstants.permissionEditProducts,
          AppConstants.permissionDeleteProducts,
          AppConstants.permissionViewReports,
          AppConstants.permissionManageUsers,
          AppConstants.permissionManageSettings,
        ];
      case 'manager':
        return [
          AppConstants.permissionViewQuotes,
          AppConstants.permissionCreateQuotes,
          AppConstants.permissionEditQuotes,
          AppConstants.permissionViewClients,
          AppConstants.permissionCreateClients,
          AppConstants.permissionEditClients,
          AppConstants.permissionViewProducts,
          AppConstants.permissionCreateProducts,
          AppConstants.permissionEditProducts,
          AppConstants.permissionViewReports,
        ];
      case 'user':
        return [
          AppConstants.permissionViewQuotes,
          AppConstants.permissionViewClients,
          AppConstants.permissionViewProducts,
        ];
      default:
        return [];
    }
  }

  /// Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final response = await _supabase
          .from('users_extended')
          .select('role')
          .eq('id', userId)
          .single();

      return response['role']?.toString().toLowerCase() == 'admin';
    } catch (e) {
      Logger.error('Error checking admin status: $e');
      return false;
    }
  }

  /// Check if user is manager
  Future<bool> isManager(String userId) async {
    try {
      final response = await _supabase
          .from('users_extended')
          .select('role')
          .eq('id', userId)
          .single();

      final role = response['role']?.toString().toLowerCase();
      return role == 'admin' || role == 'manager';
    } catch (e) {
      Logger.error('Error checking manager status: $e');
      return false;
    }
  }

  /// Get all available permissions
  List<String> getAllPermissions() {
    return [
      AppConstants.permissionViewQuotes,
      AppConstants.permissionCreateQuotes,
      AppConstants.permissionEditQuotes,
      AppConstants.permissionDeleteQuotes,
      AppConstants.permissionViewClients,
      AppConstants.permissionCreateClients,
      AppConstants.permissionEditClients,
      AppConstants.permissionDeleteClients,
      AppConstants.permissionViewProducts,
      AppConstants.permissionCreateProducts,
      AppConstants.permissionEditProducts,
      AppConstants.permissionDeleteProducts,
      AppConstants.permissionViewReports,
      AppConstants.permissionManageUsers,
      AppConstants.permissionManageSettings,
    ];
  }

  /// Get permission display name
  String getPermissionDisplayName(String permission) {
    return permission
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
