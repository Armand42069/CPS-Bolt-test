import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/client_model.dart';

class ClientService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<ClientModel>> getAllClients({
    String? searchQuery,
    String? status,
  }) async {
    try {
      var query = _client.from('clients').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or(
            'name.ilike.%$searchQuery%,email.ilike.%$searchQuery%');
      }

      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List).map((json) => ClientModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ClientModel?> getClientById(String id) async {
    try {
      final response = await _client
          .from('clients')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return ClientModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createClient({
    required String name,
    String? email,
    String? phone,
    String? contactPerson,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    String? vatNumber,
    String? notes,
    required String createdBy,
  }) async {
    try {
      if (email != null && email.isNotEmpty) {
        final existing = await _client
            .from('clients')
            .select('id')
            .eq('email', email)
            .maybeSingle();

        if (existing != null) {
          return {
            'success': false,
            'error': 'A client with this email already exists',
          };
        }
      }

      final data = {
        'name': name,
        'email': email,
        'phone': phone,
        'contact_person': contactPerson,
        'address': address,
        'city': city,
        'postal_code': postalCode,
        'country': country,
        'vat_number': vatNumber,
        'notes': notes,
        'status': 'active',
        'created_by': createdBy,
      };

      final response = await _client
          .from('clients')
          .insert(data)
          .select()
          .single();

      return {
        'success': true,
        'client': ClientModel.fromJson(response),
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateClient({
    required String id,
    String? name,
    String? email,
    String? phone,
    String? contactPerson,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    String? vatNumber,
    String? notes,
    String? status,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (email != null) updates['email'] = email;
      if (phone != null) updates['phone'] = phone;
      if (contactPerson != null) updates['contact_person'] = contactPerson;
      if (address != null) updates['address'] = address;
      if (city != null) updates['city'] = city;
      if (postalCode != null) updates['postal_code'] = postalCode;
      if (country != null) updates['country'] = country;
      if (vatNumber != null) updates['vat_number'] = vatNumber;
      if (notes != null) updates['notes'] = notes;
      if (status != null) updates['status'] = status;

      final response = await _client
          .from('clients')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return {
        'success': true,
        'client': ClientModel.fromJson(response),
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> deleteClient(String id) async {
    try {
      final quotesCheck = await _client
          .from('quotes')
          .select('id')
          .eq('client_id', id)
          .limit(1);

      if (quotesCheck.isNotEmpty) {
        return {
          'success': false,
          'error':
              'Cannot delete client with existing quotes. Archive instead.',
        };
      }

      await _client.from('clients').delete().eq('id', id);

      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getClientStats(String clientId) async {
    try {
      final quotes = await _client
          .from('quotes')
          .select('total, status')
          .eq('client_id', clientId);

      final invoices = await _client
          .from('invoices')
          .select('total, status, balance')
          .eq('client_id', clientId);

      double totalQuoted = 0;
      double totalInvoiced = 0;
      double totalOutstanding = 0;
      int quoteCount = quotes.length;
      int invoiceCount = invoices.length;

      for (var quote in quotes) {
        totalQuoted += (quote['total'] as num).toDouble();
      }

      for (var invoice in invoices) {
        totalInvoiced += (invoice['total'] as num).toDouble();
        if (invoice['status'] != 'paid') {
          totalOutstanding += (invoice['balance'] as num).toDouble();
        }
      }

      return {
        'success': true,
        'stats': {
          'quote_count': quoteCount,
          'invoice_count': invoiceCount,
          'total_quoted': totalQuoted,
          'total_invoiced': totalInvoiced,
          'total_outstanding': totalOutstanding,
        },
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Stream<List<ClientModel>> watchClients() {
    return _client
        .from('clients')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => ClientModel.fromJson(json)).toList());
  }
}
