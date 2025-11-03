import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/permission_model.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  String? get currentUserId => _client.auth.currentUser?.id;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<UserModel?> getCurrentUserProfile() async {
    if (currentUserId == null) return null;

    final response = await _client
        .from('users_extended')
        .select()
        .eq('user_id', currentUserId!)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(response);
  }

  Future<PermissionModel?> getCurrentUserPermissions() async {
    if (currentUserId == null) return null;

    final response = await _client
        .from('permissions')
        .select()
        .eq('user_id', currentUserId!)
        .maybeSingle();

    if (response == null) return null;
    return PermissionModel.fromJson(response);
  }

  Future<Map<String, dynamic>> signInWithPin({
    required String email,
    required String pin,
  }) async {
    try {
      // First, authenticate with Supabase Auth using email and PIN as password
      final authResponse = await _client.auth.signInWithPassword(
        email: email.toLowerCase().trim(),
        password: pin,
      );

      if (authResponse.user == null) {
        return {
          'success': false,
          'error': 'Invalid email or PIN',
        };
      }

      // Then get the user's extended profile
      final userResponse = await _client
          .from('users_extended')
          .select()
          .eq('user_id', authResponse.user!.id)
          .maybeSingle();

      if (userResponse == null) {
        return {
          'success': false,
          'error': 'User profile not found',
        };
      }

      final user = UserModel.fromJson(userResponse);

      if (user.isActive == false) {
        await _client.auth.signOut();
        return {
          'success': false,
          'error': 'Account is not active. Please contact administrator.',
        };
      }

      // Update last login time
      await _client
          .from('users_extended')
          .update({'last_login_at': DateTime.now().toIso8601String()})
          .eq('user_id', authResponse.user!.id);

      return {
        'success': true,
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> requestAccess({
    required String email,
    required String fullName,
    String? phone,
    String? reason,
  }) async {
    try {
      final existingRequest = await _client
          .from('access_requests')
          .select()
          .eq('email', email.toLowerCase())
          .eq('status', 'pending')
          .maybeSingle();

      if (existingRequest != null) {
        return {
          'success': false,
          'error': 'An access request is already pending for this email',
        };
      }

      await _client.from('access_requests').insert({
        'email': email.toLowerCase(),
        'full_name': fullName,
        'phone': phone,
        'reason': reason,
        'status': 'pending',
      });

      return {
        'success': true,
        'message': 'Access request submitted successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> createUser({
    required String email,
    required String fullName,
    required String pin,
    String? phone,
    String role = 'user',
  }) async {
    try {
      final authResponse = await _client.auth.signUp(
        email: email.toLowerCase(),
        password: pin,
      );

      if (authResponse.user == null) {
        return {
          'success': false,
          'error': 'Failed to create authentication account',
        };
      }

      final hashedPin = _hashPin(pin);
      final userId = authResponse.user!.id;

      await _client.from('users_extended').insert({
        'id': userId,
        'email': email.toLowerCase(),
        'full_name': fullName,
        'pin': hashedPin,
        'role': role,
        'status': 'active',
        'phone': phone,
      });

      final permissions = role == 'admin'
          ? PermissionModel.adminPermissions(userId)
          : PermissionModel.defaultPermissions(userId);

      await _client.from('permissions').insert(permissions.toJson());

      return {
        'success': true,
        'user_id': userId,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await _client
          .from('users_extended')
          .update(updates)
          .eq('id', userId);

      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateUserPin({
    required String userId,
    required String currentPin,
    required String newPin,
  }) async {
    try {
      final hashedCurrentPin = _hashPin(currentPin);

      final userResponse = await _client
          .from('users_extended')
          .select('pin')
          .eq('id', userId)
          .maybeSingle();

      if (userResponse == null || userResponse['pin'] != hashedCurrentPin) {
        return {
          'success': false,
          'error': 'Current PIN is incorrect',
        };
      }

      final hashedNewPin = _hashPin(newPin);

      await _client
          .from('users_extended')
          .update({
            'pin': hashedNewPin,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> checkPermission(String permissionName) async {
    try {
      final permissions = await getCurrentUserPermissions();
      if (permissions == null) return false;

      final user = await getCurrentUserProfile();
      if (user?.isAdmin == true) return true;

      switch (permissionName) {
        case 'create_quotes':
          return permissions.canCreateQuotes;
        case 'edit_quotes':
          return permissions.canEditQuotes;
        case 'delete_quotes':
          return permissions.canDeleteQuotes;
        case 'view_quotes':
          return permissions.canViewQuotes;
        case 'manage_clients':
          return permissions.canManageClients;
        case 'manage_products':
          return permissions.canManageProducts;
        case 'manage_users':
          return permissions.canManageUsers;
        case 'view_reports':
          return permissions.canViewReports;
        case 'generate_invoices':
          return permissions.canGenerateInvoices;
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }
}
