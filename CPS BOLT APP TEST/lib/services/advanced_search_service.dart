import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';

/// Service for advanced search functionality
class AdvancedSearchService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Search across multiple tables
  Future<Map<String, List<Map<String, dynamic>>>> searchAll(String query) async {
    try {
      Logger.info('Performing global search: $query');

      final results = <String, List<Map<String, dynamic>>>{};

      // Search in parallel
      final futures = await Future.wait([
        searchClients(query),
        searchItems(query),
        searchQuotes(query),
      ]);

      results['clients'] = futures[0];
      results['items'] = futures[1];
      results['quotes'] = futures[2];

      final totalResults = results.values.fold<int>(0, (sum, list) => sum + list.length);
      Logger.info('Found $totalResults total results');

      return results;
    } catch (e) {
      Logger.error('Error in global search: $e');
      return {};
    }
  }

  /// Search clients
  Future<List<Map<String, dynamic>>> searchClients(String query) async {
    try {
      Logger.debug('Searching clients: $query');

      final response = await _supabase
          .from('clients')
          .select()
          .or('name.ilike.%$query%,email.ilike.%$query%,phone.ilike.%$query%,contact_person.ilike.%$query%')
          .limit(50);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error searching clients: $e');
      return [];
    }
  }

  /// Search items/products
  Future<List<Map<String, dynamic>>> searchItems(String query) async {
    try {
      Logger.debug('Searching items: $query');

      final response = await _supabase
          .from('items')
          .select()
          .or('name.ilike.%$query%,description.ilike.%$query%,category.ilike.%$query%,sku.ilike.%$query%')
          .limit(50);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error searching items: $e');
      return [];
    }
  }

  /// Search quotes
  Future<List<Map<String, dynamic>>> searchQuotes(String query) async {
    try {
      Logger.debug('Searching quotes: $query');

      final response = await _supabase
          .from('quotes')
          .select()
          .or('quote_number.ilike.%$query%,client_name.ilike.%$query%,notes.ilike.%$query%')
          .limit(50);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error searching quotes: $e');
      return [];
    }
  }

  /// Advanced client search with filters
  Future<List<Map<String, dynamic>>> advancedClientSearch({
    String? name,
    String? email,
    String? city,
    DateTime? createdAfter,
    DateTime? createdBefore,
  }) async {
    try {
      Logger.debug('Advanced client search with filters');

      var query = _supabase.from('clients').select();

      if (name != null && name.isNotEmpty) {
        query = query.ilike('name', '%$name%');
      }

      if (email != null && email.isNotEmpty) {
        query = query.ilike('email', '%$email%');
      }

      if (city != null && city.isNotEmpty) {
        query = query.ilike('city', '%$city%');
      }

      if (createdAfter != null) {
        query = query.gte('created_at', createdAfter.toIso8601String());
      }

      if (createdBefore != null) {
        query = query.lte('created_at', createdBefore.toIso8601String());
      }

      final response = await query.limit(100);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error in advanced client search: $e');
      return [];
    }
  }

  /// Advanced item search with filters
  Future<List<Map<String, dynamic>>> advancedItemSearch({
    String? name,
    String? category,
    double? minPrice,
    double? maxPrice,
    int? minStock,
    int? maxStock,
  }) async {
    try {
      Logger.debug('Advanced item search with filters');

      var query = _supabase.from('items').select();

      if (name != null && name.isNotEmpty) {
        query = query.ilike('name', '%$name%');
      }

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }

      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }

      if (minStock != null) {
        query = query.gte('stock_quantity', minStock);
      }

      if (maxStock != null) {
        query = query.lte('stock_quantity', maxStock);
      }

      final response = await query.limit(100);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error in advanced item search: $e');
      return [];
    }
  }

  /// Advanced quote search with filters
  Future<List<Map<String, dynamic>>> advancedQuoteSearch({
    String? quoteNumber,
    String? clientName,
    String? status,
    DateTime? createdAfter,
    DateTime? createdBefore,
    double? minTotal,
    double? maxTotal,
  }) async {
    try {
      Logger.debug('Advanced quote search with filters');

      var query = _supabase.from('quotes').select();

      if (quoteNumber != null && quoteNumber.isNotEmpty) {
        query = query.ilike('quote_number', '%$quoteNumber%');
      }

      if (clientName != null && clientName.isNotEmpty) {
        query = query.ilike('client_name', '%$clientName%');
      }

      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }

      if (createdAfter != null) {
        query = query.gte('created_at', createdAfter.toIso8601String());
      }

      if (createdBefore != null) {
        query = query.lte('created_at', createdBefore.toIso8601String());
      }

      if (minTotal != null) {
        query = query.gte('total', minTotal);
      }

      if (maxTotal != null) {
        query = query.lte('total', maxTotal);
      }

      final response = await query.limit(100);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error in advanced quote search: $e');
      return [];
    }
  }

  /// Get search suggestions
  Future<List<String>> getSearchSuggestions(String query, String table) async {
    try {
      Logger.debug('Getting search suggestions for: $query');

      final response = await _supabase
          .from(table)
          .select('name')
          .ilike('name', '%$query%')
          .limit(10);

      return response.map<String>((item) => item['name'].toString()).toList();
    } catch (e) {
      Logger.error('Error getting search suggestions: $e');
      return [];
    }
  }

  /// Get recent searches (from cache/local storage)
  Future<List<String>> getRecentSearches() async {
    // This would typically load from local storage
    Logger.debug('Getting recent searches');
    return [];
  }

  /// Save search to history
  Future<void> saveSearchToHistory(String query) async {
    // This would typically save to local storage
    Logger.debug('Saving search to history: $query');
  }

  /// Clear search history
  Future<void> clearSearchHistory() async {
    Logger.debug('Clearing search history');
  }
}
