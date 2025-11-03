import 'package:flutter/material.dart';
import '../../services/quote_service.dart';
import '../../services/client_service.dart';
import '../../services/item_service.dart';
import '../../services/auth_service.dart';
import '../../models/client_model.dart';
import '../../models/item_model.dart';
import '../../models/quote_model.dart';

class CreateQuoteScreen extends StatefulWidget {
  const CreateQuoteScreen({super.key});

  @override
  State<CreateQuoteScreen> createState() => _CreateQuoteScreenState();
}

class _CreateQuoteScreenState extends State<CreateQuoteScreen> {
  final _quoteService = QuoteService();
  final _clientService = ClientService();
  final _itemService = ItemService();
  final _authService = AuthService();

  ClientModel? _selectedClient;
  List<ClientModel> _clients = [];
  List<ItemModel> _items = [];
  List<QuoteItemModel> _quoteItems = [];

  double _taxRate = 15.0;
  double _discountRate = 0.0;
  final _notesController = TextEditingController();
  final _termsController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final clients = await _clientService.getAllClients(status: 'active');
      final items = await _itemService.getAllItems(status: 'active');

      if (mounted) {
        setState(() {
          _clients = clients;
          _items = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _addItem(ItemModel item) {
    final quoteItem = QuoteItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      quoteId: '',
      itemId: item.id,
      itemCode: item.code,
      itemName: item.name,
      description: item.description,
      quantity: 1,
      unitPrice: item.price,
      discountRate: 0,
      discountAmount: 0,
      subtotal: item.price,
      taxRate: 0,
      taxAmount: 0,
      total: item.price,
      sortOrder: _quoteItems.length,
    );

    setState(() {
      _quoteItems.add(quoteItem);
    });
  }

  Future<void> _saveQuote() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client')),
      );
      return;
    }

    if (_quoteItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userId = _authService.currentUserId;
      if (userId == null) throw Exception('User not logged in');

      final result = await _quoteService.createQuote(
        clientId: _selectedClient!.id,
        items: _quoteItems,
        taxRate: _taxRate,
        discountRate: _discountRate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        terms: _termsController.text.trim().isEmpty
            ? null
            : _termsController.text.trim(),
        createdBy: userId,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quote created successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['error'] ?? 'Failed to create quote')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quote'),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _saveQuote,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Client',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ClientModel>(
                      value: _selectedClient,
                      decoration: const InputDecoration(
                        labelText: 'Select Client',
                        border: OutlineInputBorder(),
                      ),
                      items: _clients.map((client) {
                        return DropdownMenuItem(
                          value: client,
                          child: Text(client.displayName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedClient = value);
                      },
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Items',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _showItemSelector(),
                        ),
                      ],
                    ),
                    if (_quoteItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No items added yet'),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _quoteItems.length,
                        itemBuilder: (context, index) {
                          final item = _quoteItems[index];
                          return ListTile(
                            title: Text(item.itemName),
                            subtitle: Text('${item.quantity} x \$${item.unitPrice}'),
                            trailing: Text(
                              '\$${item.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showItemSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final item = _items[index];
            return ListTile(
              title: Text(item.name),
              subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
              trailing: IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  _addItem(item);
                  Navigator.pop(context);
                },
              ),
            );
          },
        );
      },
    );
  }
}
