import 'dart:typed_data';
import 'package:csv/csv.dart';
import '../models/item_model.dart';
import '../models/client_model.dart';
import '../utils/logger.dart';
import '../utils/helpers.dart';

/// Service for Excel/CSV import and export
class ExcelService {
  /// Export items to CSV
  Future<String> exportItemsToCSV(List<ItemModel> items) async {
    try {
      Logger.info('Exporting ${items.length} items to CSV');

      final rows = <List<dynamic>>[
        // Header row
        ['ID', 'Name', 'Description', 'Category', 'Price', 'Supplier', 'SKU', 'Stock', 'Created At'],
        // Data rows
        ...items.map((item) => [
          item.id,
          item.name,
          item.description ?? '',
          item.category ?? '',
          item.price,
          item.supplier ?? '',
          item.sku ?? '',
          item.stockQuantity ?? 0,
          item.createdAt?.toIso8601String() ?? '',
        ]),
      ];

      final csv = const ListToCsvConverter().convert(rows);
      Logger.info('CSV export completed');
      return csv;
    } catch (e) {
      Logger.error('Error exporting items to CSV: $e');
      rethrow;
    }
  }

  /// Export clients to CSV
  Future<String> exportClientsToCSV(List<ClientModel> clients) async {
    try {
      Logger.info('Exporting ${clients.length} clients to CSV');

      final rows = <List<dynamic>>[
        // Header row
        ['ID', 'Name', 'Email', 'Phone', 'Contact Person', 'Address', 'City', 'Created At'],
        // Data rows
        ...clients.map((client) => [
          client.id,
          client.name,
          client.email ?? '',
          client.phone ?? '',
          client.contactPerson ?? '',
          client.address ?? '',
          client.city ?? '',
          client.createdAt?.toIso8601String() ?? '',
        ]),
      ];

      final csv = const ListToCsvConverter().convert(rows);
      Logger.info('CSV export completed');
      return csv;
    } catch (e) {
      Logger.error('Error exporting clients to CSV: $e');
      rethrow;
    }
  }

  /// Import items from CSV
  Future<List<Map<String, dynamic>>> importItemsFromCSV(String csvContent) async {
    try {
      Logger.info('Importing items from CSV');

      final rows = const CsvToListConverter().convert(csvContent);
      
      if (rows.isEmpty) {
        throw Exception('CSV file is empty');
      }

      // First row is header
      final headers = rows[0].map((e) => e.toString().toLowerCase()).toList();
      final items = <Map<String, dynamic>>[];

      // Process data rows
      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        final item = <String, dynamic>{};

        for (int j = 0; j < headers.length && j < row.length; j++) {
          final header = headers[j];
          final value = row[j];

          // Map CSV columns to item fields
          if (header.contains('name')) {
            item['name'] = value.toString();
          } else if (header.contains('description')) {
            item['description'] = value.toString();
          } else if (header.contains('category')) {
            item['category'] = value.toString();
          } else if (header.contains('price')) {
            item['price'] = Helpers.parseDouble(value.toString()) ?? 0.0;
          } else if (header.contains('supplier')) {
            item['supplier'] = value.toString();
          } else if (header.contains('sku')) {
            item['sku'] = value.toString();
          } else if (header.contains('stock')) {
            item['stock_quantity'] = Helpers.parseInt(value.toString()) ?? 0;
          }
        }

        if (item.containsKey('name') && item['name'].toString().isNotEmpty) {
          items.add(item);
        }
      }

      Logger.info('Imported ${items.length} items from CSV');
      return items;
    } catch (e) {
      Logger.error('Error importing items from CSV: $e');
      rethrow;
    }
  }

  /// Import clients from CSV
  Future<List<Map<String, dynamic>>> importClientsFromCSV(String csvContent) async {
    try {
      Logger.info('Importing clients from CSV');

      final rows = const CsvToListConverter().convert(csvContent);
      
      if (rows.isEmpty) {
        throw Exception('CSV file is empty');
      }

      // First row is header
      final headers = rows[0].map((e) => e.toString().toLowerCase()).toList();
      final clients = <Map<String, dynamic>>[];

      // Process data rows
      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        final client = <String, dynamic>{};

        for (int j = 0; j < headers.length && j < row.length; j++) {
          final header = headers[j];
          final value = row[j];

          // Map CSV columns to client fields
          if (header.contains('name')) {
            client['name'] = value.toString();
          } else if (header.contains('email')) {
            client['email'] = value.toString();
          } else if (header.contains('phone')) {
            client['phone'] = value.toString();
          } else if (header.contains('contact')) {
            client['contact_person'] = value.toString();
          } else if (header.contains('address')) {
            client['address'] = value.toString();
          } else if (header.contains('city')) {
            client['city'] = value.toString();
          }
        }

        if (client.containsKey('name') && client['name'].toString().isNotEmpty) {
          clients.add(client);
        }
      }

      Logger.info('Imported ${clients.length} clients from CSV');
      return clients;
    } catch (e) {
      Logger.error('Error importing clients from CSV: $e');
      rethrow;
    }
  }

  /// Validate CSV format
  bool validateCSV(String csvContent) {
    try {
      final rows = const CsvToListConverter().convert(csvContent);
      return rows.isNotEmpty && rows[0].isNotEmpty;
    } catch (e) {
      Logger.error('Invalid CSV format: $e');
      return false;
    }
  }

  /// Get CSV template for items
  String getItemsCSVTemplate() {
    return const ListToCsvConverter().convert([
      ['Name', 'Description', 'Category', 'Price', 'Supplier', 'SKU', 'Stock'],
      ['Example Item', 'Item description', 'Electronics', '99.99', 'Supplier Name', 'SKU-001', '10'],
    ]);
  }

  /// Get CSV template for clients
  String getClientsCSVTemplate() {
    return const ListToCsvConverter().convert([
      ['Name', 'Email', 'Phone', 'Contact Person', 'Address', 'City'],
      ['Example Client', 'client@example.com', '+27123456789', 'John Doe', '123 Main St', 'Johannesburg'],
    ]);
  }

  /// Convert CSV bytes to string
  String csvBytesToString(Uint8List bytes) {
    return String.fromCharCodes(bytes);
  }

  /// Convert CSV string to bytes
  Uint8List csvStringToBytes(String csv) {
    return Uint8List.fromList(csv.codeUnits);
  }
}
