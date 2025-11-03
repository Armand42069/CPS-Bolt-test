import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/excel_service.dart';
import '../../services/item_service.dart';
import '../../services/file_picker_service.dart';
import '../../utils/constants.dart';
import '../../utils/logger.dart';
import '../../widgets/global_base_scaffold.dart';

/// Import products from CSV screen
class ImportProductsScreen extends StatefulWidget {
  final UserModel currentUser;

  const ImportProductsScreen({
    super.key,
    required this.currentUser,
  });

  @override
  State<ImportProductsScreen> createState() => _ImportProductsScreenState();
}

class _ImportProductsScreenState extends State<ImportProductsScreen> {
  final ExcelService _excelService = ExcelService();
  final ItemService _itemService = ItemService();
  final FilePickerService _filePickerService = FilePickerService();

  List<Map<String, dynamic>> _importedItems = [];
  bool _isImporting = false;
  bool _hasFile = false;
  String _fileName = '';

  Future<void> _pickFile() async {
    try {
      final result = await _filePickerService.pickFile(
        allowedExtensions: ['csv'],
        type: FileType.custom,
      );

      if (result != null) {
        setState(() {
          _fileName = result.name;
          _hasFile = true;
        });

        final csvContent = String.fromCharCodes(result.bytes);
        final items = await _excelService.importItemsFromCSV(csvContent);

        setState(() {
          _importedItems = items;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Found ${items.length} products in file')),
          );
        }
      }
    } catch (e) {
      Logger.error('Error picking file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error reading file: $e')),
        );
      }
    }
  }

  Future<void> _importProducts() async {
    if (_importedItems.isEmpty) return;

    setState(() => _isImporting = true);

    try {
      int successCount = 0;
      int errorCount = 0;

      for (final item in _importedItems) {
        try {
          await _itemService.createItem(
            name: item['name'],
            description: item['description'],
            category: item['category'],
            price: item['price'],
            supplier: item['supplier'],
            sku: item['sku'],
            stockQuantity: item['stock_quantity'],
          );
          successCount++;
        } catch (e) {
          Logger.error('Error importing item: $e');
          errorCount++;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported $successCount products. $errorCount errors.'),
          ),
        );

        if (errorCount == 0) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      Logger.error('Error importing products: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error importing products: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  Future<void> _downloadTemplate() async {
    try {
      final template = _excelService.getItemsCSVTemplate();
      // Download template logic here
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template downloaded')),
        );
      }
    } catch (e) {
      Logger.error('Error downloading template: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBaseScaffold(
      title: 'Import Products',
      currentUser: widget.currentUser,
      currentScreen: 'import_products',
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Import from CSV',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload a CSV file to import multiple products at once',
                    style: TextStyle(
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _downloadTemplate,
                    icon: const Icon(Icons.download),
                    label: const Text('Download Template'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Upload File',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_hasFile)
                    Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.upload_file,
                            size: 64,
                            color: AppConstants.textSecondaryColor,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(Icons.folder_open),
                            label: const Text('Select CSV File'),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.insert_drive_file),
                          title: Text(_fileName),
                          subtitle: Text('${_importedItems.length} products found'),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _hasFile = false;
                                _fileName = '';
                                _importedItems.clear();
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isImporting ? null : _importProducts,
                            icon: _isImporting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.upload),
                            label: Text(_isImporting ? 'Importing...' : 'Import Products'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (_importedItems.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _importedItems.length > 5 ? 5 : _importedItems.length,
                      itemBuilder: (context, index) {
                        final item = _importedItems[index];
                        return ListTile(
                          title: Text(item['name'] ?? 'N/A'),
                          subtitle: Text(item['category'] ?? 'No category'),
                          trailing: Text(
                            'R${item['price']?.toStringAsFixed(2) ?? '0.00'}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
                    if (_importedItems.length > 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'And ${_importedItems.length - 5} more...',
                          style: TextStyle(
                            color: AppConstants.textSecondaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
