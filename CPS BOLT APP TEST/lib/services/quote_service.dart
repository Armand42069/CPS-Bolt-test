import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quote_model.dart';

class QuoteService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String> _generateQuoteNumber() async {
    try {
      final settings = await _client
          .from('company_settings')
          .select('quote_prefix, next_quote_number')
          .single();

      final prefix = settings['quote_prefix'] as String? ?? 'QT';
      final nextNumber = settings['next_quote_number'] as int? ?? 1;
      final quoteNumber = '$prefix${nextNumber.toString().padLeft(6, '0')}';

      await _client
          .from('company_settings')
          .update({'next_quote_number': nextNumber + 1});

      return quoteNumber;
    } catch (e) {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      return 'QT$timestamp';
    }
  }

  Future<List<QuoteModel>> getAllQuotes({
    String? searchQuery,
    String? status,
    String? clientId,
  }) async {
    try {
      var query = _client.from('quotes').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('quote_number', '%$searchQuery%');
      }

      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }

      if (clientId != null && clientId.isNotEmpty) {
        query = query.eq('client_id', clientId);
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List).map((json) => QuoteModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<QuoteModel?> getQuoteById(String id, {bool includeItems = false}) async {
    try {
      final response = await _client
          .from('quotes')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;

      if (includeItems) {
        final items = await _client
            .from('quote_items')
            .select()
            .eq('quote_id', id)
            .order('sort_order');

        response['items'] = items;
      }

      return QuoteModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createQuote({
    required String clientId,
    required List<QuoteItemModel> items,
    double taxRate = 0,
    double discountRate = 0,
    String? notes,
    String? terms,
    DateTime? validUntil,
    required String createdBy,
  }) async {
    try {
      if (items.isEmpty) {
        return {
          'success': false,
          'error': 'Quote must have at least one item',
        };
      }

      double subtotal = 0;
      for (var item in items) {
        subtotal += item.subtotal;
      }

      final discountAmount = (subtotal * discountRate) / 100;
      final subtotalAfterDiscount = subtotal - discountAmount;
      final taxAmount = (subtotalAfterDiscount * taxRate) / 100;
      final total = subtotalAfterDiscount + taxAmount;

      final quoteNumber = await _generateQuoteNumber();

      final quoteData = {
        'quote_number': quoteNumber,
        'client_id': clientId,
        'status': 'draft',
        'version': 1,
        'subtotal': subtotal,
        'tax_rate': taxRate,
        'tax_amount': taxAmount,
        'discount_rate': discountRate,
        'discount_amount': discountAmount,
        'total': total,
        'notes': notes,
        'terms': terms,
        'valid_until': validUntil?.toIso8601String(),
        'created_by': createdBy,
      };

      final quoteResponse = await _client
          .from('quotes')
          .insert(quoteData)
          .select()
          .single();

      final quoteId = quoteResponse['id'] as String;

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        await _client.from('quote_items').insert({
          'quote_id': quoteId,
          'item_id': item.itemId,
          'item_code': item.itemCode,
          'item_name': item.itemName,
          'description': item.description,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'discount_rate': item.discountRate,
          'discount_amount': item.discountAmount,
          'subtotal': item.subtotal,
          'tax_rate': item.taxRate,
          'tax_amount': item.taxAmount,
          'total': item.total,
          'sort_order': i,
        });
      }

      final createdQuote = await getQuoteById(quoteId, includeItems: true);

      return {
        'success': true,
        'quote': createdQuote,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateQuote({
    required String id,
    String? status,
    List<QuoteItemModel>? items,
    double? taxRate,
    double? discountRate,
    String? notes,
    String? terms,
    DateTime? validUntil,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (status != null) updates['status'] = status;
      if (notes != null) updates['notes'] = notes;
      if (terms != null) updates['terms'] = terms;
      if (validUntil != null) updates['valid_until'] = validUntil.toIso8601String();

      if (items != null) {
        double subtotal = 0;
        for (var item in items) {
          subtotal += item.subtotal;
        }

        final effectiveDiscountRate = discountRate ?? 0;
        final effectiveTaxRate = taxRate ?? 0;

        final discountAmount = (subtotal * effectiveDiscountRate) / 100;
        final subtotalAfterDiscount = subtotal - discountAmount;
        final taxAmount = (subtotalAfterDiscount * effectiveTaxRate) / 100;
        final total = subtotalAfterDiscount + taxAmount;

        updates['subtotal'] = subtotal;
        updates['tax_rate'] = effectiveTaxRate;
        updates['tax_amount'] = taxAmount;
        updates['discount_rate'] = effectiveDiscountRate;
        updates['discount_amount'] = discountAmount;
        updates['total'] = total;

        await _client.from('quote_items').delete().eq('quote_id', id);

        for (int i = 0; i < items.length; i++) {
          final item = items[i];
          await _client.from('quote_items').insert({
            'quote_id': id,
            'item_id': item.itemId,
            'item_code': item.itemCode,
            'item_name': item.itemName,
            'description': item.description,
            'quantity': item.quantity,
            'unit_price': item.unitPrice,
            'discount_rate': item.discountRate,
            'discount_amount': item.discountAmount,
            'subtotal': item.subtotal,
            'tax_rate': item.taxRate,
            'tax_amount': item.taxAmount,
            'total': item.total,
            'sort_order': i,
          });
        }
      }

      if (taxRate != null) updates['tax_rate'] = taxRate;
      if (discountRate != null) updates['discount_rate'] = discountRate;

      await _client.from('quotes').update(updates).eq('id', id);

      final updatedQuote = await getQuoteById(id, includeItems: true);

      return {
        'success': true,
        'quote': updatedQuote,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> deleteQuote(String id) async {
    try {
      await _client.from('quotes').delete().eq('id', id);

      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> duplicateQuote(String id, String createdBy) async {
    try {
      final original = await getQuoteById(id, includeItems: true);
      if (original == null) {
        return {
          'success': false,
          'error': 'Quote not found',
        };
      }

      return await createQuote(
        clientId: original.clientId,
        items: original.items,
        taxRate: original.taxRate,
        discountRate: original.discountRate,
        notes: original.notes,
        terms: original.terms,
        validUntil: original.validUntil,
        createdBy: createdBy,
      );
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> createQuoteVersion(
      String parentQuoteId, String createdBy) async {
    try {
      final parent = await getQuoteById(parentQuoteId, includeItems: true);
      if (parent == null) {
        return {
          'success': false,
          'error': 'Parent quote not found',
        };
      }

      final result = await createQuote(
        clientId: parent.clientId,
        items: parent.items,
        taxRate: parent.taxRate,
        discountRate: parent.discountRate,
        notes: parent.notes,
        terms: parent.terms,
        validUntil: parent.validUntil,
        createdBy: createdBy,
      );

      if (result['success'] == true && result['quote'] != null) {
        final newQuote = result['quote'] as QuoteModel;
        await _client.from('quotes').update({
          'parent_quote_id': parentQuoteId,
          'version': parent.version + 1,
        }).eq('id', newQuote.id);
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Stream<List<QuoteModel>> watchQuotes() {
    return _client
        .from('quotes')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => QuoteModel.fromJson(json)).toList());
  }
}
