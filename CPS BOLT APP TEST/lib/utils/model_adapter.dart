import '../models/user_model.dart';
import '../models/client_model.dart';
import '../models/item_model.dart';
import '../models/quote_model.dart';
import '../models/invoice_model.dart';
import '../models/permission_model.dart';
import 'logger.dart';

/// Model adapter for converting between different data formats
class ModelAdapter {
  /// Convert database JSON to UserModel
  static UserModel? userFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return UserModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to UserModel: $e');
      return null;
    }
  }

  /// Convert UserModel to database JSON
  static Map<String, dynamic>? userToJson(UserModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting UserModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of UserModel
  static List<UserModel> userListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => userFromJson(json as Map<String, dynamic>?))
        .whereType<UserModel>()
        .toList();
  }

  /// Convert database JSON to ClientModel
  static ClientModel? clientFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return ClientModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to ClientModel: $e');
      return null;
    }
  }

  /// Convert ClientModel to database JSON
  static Map<String, dynamic>? clientToJson(ClientModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting ClientModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of ClientModel
  static List<ClientModel> clientListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => clientFromJson(json as Map<String, dynamic>?))
        .whereType<ClientModel>()
        .toList();
  }

  /// Convert database JSON to ItemModel
  static ItemModel? itemFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return ItemModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to ItemModel: $e');
      return null;
    }
  }

  /// Convert ItemModel to database JSON
  static Map<String, dynamic>? itemToJson(ItemModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting ItemModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of ItemModel
  static List<ItemModel> itemListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => itemFromJson(json as Map<String, dynamic>?))
        .whereType<ItemModel>()
        .toList();
  }

  /// Convert database JSON to QuoteModel
  static QuoteModel? quoteFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return QuoteModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to QuoteModel: $e');
      return null;
    }
  }

  /// Convert QuoteModel to database JSON
  static Map<String, dynamic>? quoteToJson(QuoteModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting QuoteModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of QuoteModel
  static List<QuoteModel> quoteListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => quoteFromJson(json as Map<String, dynamic>?))
        .whereType<QuoteModel>()
        .toList();
  }

  /// Convert database JSON to QuoteItemModel
  static QuoteItemModel? quoteItemFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return QuoteItemModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to QuoteItemModel: $e');
      return null;
    }
  }

  /// Convert QuoteItemModel to database JSON
  static Map<String, dynamic>? quoteItemToJson(QuoteItemModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting QuoteItemModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of QuoteItemModel
  static List<QuoteItemModel> quoteItemListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => quoteItemFromJson(json as Map<String, dynamic>?))
        .whereType<QuoteItemModel>()
        .toList();
  }

  /// Convert database JSON to InvoiceModel
  static InvoiceModel? invoiceFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return InvoiceModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to InvoiceModel: $e');
      return null;
    }
  }

  /// Convert InvoiceModel to database JSON
  static Map<String, dynamic>? invoiceToJson(InvoiceModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting InvoiceModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of InvoiceModel
  static List<InvoiceModel> invoiceListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => invoiceFromJson(json as Map<String, dynamic>?))
        .whereType<InvoiceModel>()
        .toList();
  }

  /// Convert database JSON to PermissionModel
  static PermissionModel? permissionFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    
    try {
      return PermissionModel.fromJson(json);
    } catch (e) {
      Logger.error('Error converting JSON to PermissionModel: $e');
      return null;
    }
  }

  /// Convert PermissionModel to database JSON
  static Map<String, dynamic>? permissionToJson(PermissionModel? model) {
    if (model == null) return null;
    
    try {
      return model.toJson();
    } catch (e) {
      Logger.error('Error converting PermissionModel to JSON: $e');
      return null;
    }
  }

  /// Convert list of JSON to list of PermissionModel
  static List<PermissionModel> permissionListFromJson(List<dynamic>? jsonList) {
    if (jsonList == null) return [];
    
    return jsonList
        .map((json) => permissionFromJson(json as Map<String, dynamic>?))
        .whereType<PermissionModel>()
        .toList();
  }

  /// Safe string extraction from JSON
  static String? getString(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    return value?.toString();
  }

  /// Safe int extraction from JSON
  static int? getInt(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  /// Safe double extraction from JSON
  static double? getDouble(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Safe bool extraction from JSON
  static bool? getBool(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is int) return value != 0;
    return null;
  }

  /// Safe DateTime extraction from JSON
  static DateTime? getDateTime(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        Logger.error('Error parsing DateTime from $key: $e');
        return null;
      }
    }
    return null;
  }

  /// Safe list extraction from JSON
  static List<T>? getList<T>(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    if (value is List) {
      return value.cast<T>();
    }
    return null;
  }

  /// Safe map extraction from JSON
  static Map<String, dynamic>? getMap(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    final value = json[key];
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  /// Merge two JSON objects
  static Map<String, dynamic> merge(
    Map<String, dynamic> base,
    Map<String, dynamic> override,
  ) {
    final result = Map<String, dynamic>.from(base);
    override.forEach((key, value) {
      result[key] = value;
    });
    return result;
  }

  /// Deep clone a JSON object
  static Map<String, dynamic> clone(Map<String, dynamic> json) {
    return Map<String, dynamic>.from(json.map((key, value) {
      if (value is Map) {
        return MapEntry(key, clone(Map<String, dynamic>.from(value)));
      } else if (value is List) {
        return MapEntry(key, List.from(value));
      }
      return MapEntry(key, value);
    }));
  }

  /// Remove null values from JSON
  static Map<String, dynamic> removeNulls(Map<String, dynamic> json) {
    final result = <String, dynamic>{};
    json.forEach((key, value) {
      if (value != null) {
        if (value is Map) {
          result[key] = removeNulls(Map<String, dynamic>.from(value));
        } else {
          result[key] = value;
        }
      }
    });
    return result;
  }

  /// Flatten nested JSON
  static Map<String, dynamic> flatten(
    Map<String, dynamic> json, {
    String separator = '.',
  }) {
    final result = <String, dynamic>{};
    
    void flattenRecursive(Map<String, dynamic> map, String prefix) {
      map.forEach((key, value) {
        final newKey = prefix.isEmpty ? key : '$prefix$separator$key';
        if (value is Map) {
          flattenRecursive(Map<String, dynamic>.from(value), newKey);
        } else {
          result[newKey] = value;
        }
      });
    }
    
    flattenRecursive(json, '');
    return result;
  }
}
