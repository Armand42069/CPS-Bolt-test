import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../utils/logger.dart';
import 'email_service.dart';
import 'auth_service.dart';

/// Service for managing user access requests
class UserRequestService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final EmailService _emailService = EmailService();
  final AuthService _authService = AuthService();

  /// Create a new user access request
  Future<Map<String, dynamic>?> createUserRequest({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String pin,
    String? department,
    String? reason,
  }) async {
    try {
      Logger.info('Creating user request for: $email');

      final response = await _supabase.from('user_requests').insert({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'pin_hash': pin, // In production, this should be hashed
        'department': department,
        'reason': reason,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      }).select().single();

      Logger.info('User request created successfully: ${response['id']}');
      return response;
    } catch (e) {
      Logger.error('Error creating user request: $e');
      return null;
    }
  }

  /// Get all pending user requests
  Future<List<Map<String, dynamic>>> getPendingRequests() async {
    try {
      Logger.info('Fetching pending user requests');

      final response = await _supabase
          .from('user_requests')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      Logger.info('Found ${response.length} pending requests');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error fetching pending requests: $e');
      return [];
    }
  }

  /// Get all user requests
  Future<List<Map<String, dynamic>>> getAllRequests() async {
    try {
      Logger.info('Fetching all user requests');

      final response = await _supabase
          .from('user_requests')
          .select()
          .order('created_at', ascending: false);

      Logger.info('Found ${response.length} total requests');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error fetching all requests: $e');
      return [];
    }
  }

  /// Approve a user request
  Future<bool> approveUserRequest(String requestId) async {
    try {
      Logger.info('Approving user request: $requestId');

      // Get the request details
      final request = await _supabase
          .from('user_requests')
          .select()
          .eq('id', requestId)
          .single();

      if (request == null) {
        Logger.error('Request not found: $requestId');
        return false;
      }

      // Create user account
      final user = await _authService.createUser(
        firstName: request['first_name'],
        lastName: request['last_name'],
        email: request['email'],
        phone: request['phone'],
        pin: request['pin_hash'],
        role: 'user',
      );

      if (user == null) {
        Logger.error('Failed to create user account');
        return false;
      }

      // Update request status
      await _supabase.from('user_requests').update({
        'status': 'approved',
        'approved_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);

      // Send approval email (don't fail if email fails)
      try {
        await _emailService.sendApprovalEmail(
          toEmail: request['email'],
          firstName: request['first_name'],
          userEmail: request['email'],
        );
      } catch (emailError) {
        Logger.warning('Failed to send approval email: $emailError');
      }

      Logger.info('User request approved successfully: $requestId');
      return true;
    } catch (e) {
      Logger.error('Error approving user request: $e');
      return false;
    }
  }

  /// Reject a user request
  Future<bool> rejectUserRequest(String requestId, {String? reason}) async {
    try {
      Logger.info('Rejecting user request: $requestId');

      // Get the request details
      final request = await _supabase
          .from('user_requests')
          .select()
          .eq('id', requestId)
          .single();

      if (request == null) {
        Logger.error('Request not found: $requestId');
        return false;
      }

      // Update request status
      await _supabase.from('user_requests').update({
        'status': 'rejected',
        'rejected_at': DateTime.now().toIso8601String(),
        'rejection_reason': reason,
      }).eq('id', requestId);

      // Send rejection email (don't fail if email fails)
      try {
        await _emailService.sendRejectionEmail(
          toEmail: request['email'],
          firstName: request['first_name'],
        );
      } catch (emailError) {
        Logger.warning('Failed to send rejection email: $emailError');
      }

      Logger.info('User request rejected successfully: $requestId');
      return true;
    } catch (e) {
      Logger.error('Error rejecting user request: $e');
      return false;
    }
  }

  /// Delete a user request
  Future<bool> deleteUserRequest(String requestId) async {
    try {
      Logger.info('Deleting user request: $requestId');

      await _supabase.from('user_requests').delete().eq('id', requestId);

      Logger.info('User request deleted successfully: $requestId');
      return true;
    } catch (e) {
      Logger.error('Error deleting user request: $e');
      return false;
    }
  }

  /// Get request by ID
  Future<Map<String, dynamic>?> getRequestById(String requestId) async {
    try {
      Logger.info('Fetching user request: $requestId');

      final response = await _supabase
          .from('user_requests')
          .select()
          .eq('id', requestId)
          .single();

      return response;
    } catch (e) {
      Logger.error('Error fetching request: $e');
      return null;
    }
  }

  /// Check if email already has a request
  Future<bool> hasExistingRequest(String email) async {
    try {
      final response = await _supabase
          .from('user_requests')
          .select()
          .eq('email', email)
          .eq('status', 'pending');

      return response.isNotEmpty;
    } catch (e) {
      Logger.error('Error checking existing request: $e');
      return false;
    }
  }
}
