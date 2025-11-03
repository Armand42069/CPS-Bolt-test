import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/item_model.dart';

class ItemService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<ItemModel>> getAllItems({
    String? searchQuery,
    String? category,
    String? status,
  }) async {
    try {
      var query = _client.from('items').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or(
            'code.ilike.%$searchQuery%,name.ilike.%$searchQuery%,description.ilike.%$searchQuery%');
      }

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List).map((json) => ItemModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ItemModel?> getItemById(String id) async {
    try {
      final response = await _client
          .from('items')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return ItemModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<ItemModel?> getItemByCode(String code) async {
    try {
      final response = await _client
          .from('items')
          .select()
          .eq('code', code)
          .maybeSingle();

      if (response == null) return null;
      return ItemModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _client
          .from('items')
          .select('category')
          .not('category', 'is', null);

      final categories = <String>{};
      for (var item in response) {
        if (item['category'] != null) {
          categories.add(item['category'] as String);
        }
      }

      return categories.toList()..sort();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createItem({
    required String code,
    required String name,
    String? description,
    String? category,
    required double price,
    double? cost,
    String unit = 'unit',
    String? imageUrl,
    List<String>? images,
    int stockQuantity = 0,
    required String createdBy,
  }) async {
    try {
      final existing = await getItemByCode(code);
      if (existing != null) {
        return {
          'success': false,
          'error': 'An item with this code already exists',
        };
      }

      final data = {
        'code': code,
        'name': name,
        'description': description,
        'category': category,
        'price': price,
        'cost': cost,
        'unit': unit,
        'image_url': imageUrl,
        'images': images,
        'stock_quantity': stockQuantity,
        'status': 'active',
        'created_by': createdBy,
      };

      final response = await _client
          .from('items')
          .insert(data)
          .select()
          .single();

      return {
        'success': true,
        'item': ItemModel.fromJson(response),
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateItem({
    required String id,
    String? code,
    String? name,
    String? description,
    String? category,
    double? price,
    double? cost,
    String? unit,
    String? imageUrl,
    List<String>? images,
    int? stockQuantity,
    String? status,
  }) async {
    try {
      if (code != null) {
        final existing = await _client
            .from('items')
            .select('id')
            .eq('code', code)
            .neq('id', id)
            .maybeSingle();

        if (existing != null) {
          return {
            'success': false,
            'error': 'An item with this code already exists',
          };
        }
      }

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (code != null) updates['code'] = code;
      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (category != null) updates['category'] = category;
      if (price != null) updates['price'] = price;
      if (cost != null) updates['cost'] = cost;
      if (unit != null) updates['unit'] = unit;
      if (imageUrl != null) updates['image_url'] = imageUrl;
      if (images != null) updates['images'] = images;
      if (stockQuantity != null) updates['stock_quantity'] = stockQuantity;
      if (status != null) updates['status'] = status;

      final response = await _client
          .from('items')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return {
        'success': true,
        'item': ItemModel.fromJson(response),
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> deleteItem(String id) async {
    try {
      final quoteItemsCheck = await _client
          .from('quote_items')
          .select('id')
          .eq('item_id', id)
          .limit(1);

      if (quoteItemsCheck.isNotEmpty) {
        return {
          'success': false,
          'error':
              'Cannot delete item used in quotes. Archive instead.',
        };
      }

      await _client.from('items').delete().eq('id', id);

      return {'success': true};
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateStock(String id, int adjustment) async {
    try {
      final item = await getItemById(id);
      if (item == null) {
        return {
          'success': false,
          'error': 'Item not found',
        };
      }

      final newQuantity = item.stockQuantity + adjustment;
      if (newQuantity < 0) {
        return {
          'success': false,
          'error': 'Insufficient stock',
        };
      }

      await _client
          .from('items')
          .update({
            'stock_quantity': newQuantity,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);

      return {'success': true, 'new_quantity': newQuantity};
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Stream<List<ItemModel>> watchItems() {
    return _client
        .from('items')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => ItemModel.fromJson(json)).toList());
  }
}
