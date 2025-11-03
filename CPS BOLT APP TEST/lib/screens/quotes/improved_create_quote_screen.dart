import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/client_model.dart';
import '../../models/item_model.dart';
import '../../models/quote_model.dart';
import '../../services/quote_service.dart';
import '../../services/client_service.dart';
import '../../services/item_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../utils/helpers.dart';
import '../../utils/logger.dart';
import '../../widgets/global_base_scaffold.dart';
import '../../widgets/custom_text_field.dart';

/// Improved create quote screen
class ImprovedCreateQuoteScreen extends StatefulWidget {
  final UserModel currentUser;

  const ImprovedCreateQuoteScreen({
    super.key,
    required this.currentUser,
  });

  @override
  State<ImprovedCreateQuoteScreen> createState() => _ImprovedCreateQuoteScreenState();
}

class _ImprovedCreateQuoteScreenState extends State<ImprovedCreateQuoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final QuoteService _quoteService = QuoteService();
  final ClientService _clientService = ClientService();
  final ItemService _itemService = ItemService();

  List<ClientModel> _clients = [];
  List<ItemModel> _items = [];
  List<QuoteItemModel> _selectedItems = [];
  
  ClientModel? _selectedClient;
  DateTime? _validUntil;
  final _notesController = TextEditingController();
  final _discountController = TextEditingController();
  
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
    _discountController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final clients = await _clientService.getAllClients();
      final items = await _itemService.getAllItems();

      setState(() {
        _clients = clients;
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      Logger.error('Error loading data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  void _addItem(ItemModel item) {
    setState(() {
      _selectedItems.add(QuoteItemModel(
        itemId: item.id!,
        itemName: item.name,
        description: item.description,
        quantity: 1,
        unitPrice: item.price,
        total: item.price,
      ));
    });
  }

  void _removeItem(int index) {
    setState(() {
      _selectedItems.removeAt(index);
    });
  }

  void _updateQuantity(int index, int quantity) {
    setState(() {
      final item = _selectedItems[index];
      _selectedItems[index] = QuoteItemModel(
        itemId: item.itemId,
        itemName: item.itemName,
        description: item.description,
        quantity: quantity,
        unitPrice: item.unitPrice,
        total: item.unitPrice * quantity,
      );
    });
  }

  double get _subtotal {
    return _selectedItems.fold(0, (sum, item) => sum + item.total);
  }

  double get _discount {
    return double.tryParse(_discountController.text) ?? 0;
  }

  double get _vat {
    return (_subtotal - _discount) * AppConstants.defaultVatRate;
  }

  double get _total {
    return _subtotal - _discount + _vat;
  }

  Future<void> _saveQuote() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client')),
      );
      return;
    }
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final quote = await _quoteService.createQuote(
        clientId: _selectedClient!.id!,
        clientName: _selectedClient!.name,
        items: _selectedItems,
        subtotal: _subtotal,
        discount: _discount,
        vat: _vat,
        total: _total,
        vatRate: AppConstants.defaultVatRate,
        validUntil: _validUntil,
        notes: _notesController.text.trim(),
        createdBy: widget.currentUser.id!,
      );

      if (quote != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quote created successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      Logger.error('Error creating quote: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating quote: $e')),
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
    return GlobalBaseScaffold(
      title: 'Create Quote',
      currentUser: widget.currentUser,
      currentScreen: 'create_quote',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                children: [
                  _buildClientSection(),
                  const SizedBox(height: 16),
                  _buildItemsSection(),
                  const SizedBox(height: 16),
                  _buildDetailsSection(),
                  const SizedBox(height: 16),
                  _buildTotalsSection(),
                  const SizedBox(height: 24),
                  _buildActions(),
                ],
              ),
            ),
    );
  }

  Widget _buildClientSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Client',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ClientModel>(
              value: _selectedClient,
              decoration: const InputDecoration(
                labelText: 'Select Client',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
              items: _clients.map((client) {
                return DropdownMenuItem(
                  value: client,
                  child: Text(client.name),
                );
              }).toList(),
              onChanged: (client) {
                setState(() {
                  _selectedClient = client;
                });
              },
              validator: (value) => value == null ? 'Please select a client' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return Card(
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
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _showAddItemDialog,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_selectedItems.isEmpty)
              Center(
                child: Text(
                  'No items added',
                  style: TextStyle(color: AppConstants.textSecondaryColor),
                ),
              )
            else
              ..._selectedItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return _buildItemRow(index, item);
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(int index, QuoteItemModel item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  color: AppConstants.errorColor,
                  onPressed: () => _removeItem(index),
                ),
              ],
            ),
            if (item.description != null) ...[
              const SizedBox(height: 4),
              Text(
                item.description!,
                style: TextStyle(
                  fontSize: 12,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: item.quantity > 1
                            ? () => _updateQuantity(index, item.quantity - 1)
                            : null,
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => _updateQuantity(index, item.quantity + 1),
                      ),
                    ],
                  ),
                ),
                Text(
                  Helpers.formatCurrency(item.unitPrice),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 16),
                Text(
                  Helpers.formatCurrency(item.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Valid Until'),
              subtitle: Text(
                _validUntil != null
                    ? Helpers.formatDate(_validUntil!)
                    : 'Not set',
              ),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _validUntil ?? DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    _validUntil = date;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Notes',
              hint: 'Add any additional notes',
              controller: _notesController,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTotalRow('Subtotal', _subtotal),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Discount',
                    hint: '0.00',
                    controller: _discountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildTotalRow('VAT (${(AppConstants.defaultVatRate * 100).toStringAsFixed(0)}%)', _vat),
            const Divider(height: 24),
            _buildTotalRow('Total', _total, isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          Helpers.formatCurrency(amount),
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? AppConstants.primaryColor : null,
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveQuote,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create Quote'),
          ),
        ),
      ],
    );
  }

  void _showAddItemDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Item'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return ListTile(
                title: Text(item.name),
                subtitle: Text(Helpers.formatCurrency(item.price)),
                onTap: () {
                  _addItem(item);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
