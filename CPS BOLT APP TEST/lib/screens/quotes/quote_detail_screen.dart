import 'package:flutter/material.dart';
import '../../models/quote_model.dart';
import '../../models/client_model.dart';
import '../../models/user_model.dart';
import '../../services/quote_service.dart';
import '../../services/pdf_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../utils/logger.dart';
import '../../widgets/global_base_scaffold.dart';
import '../../widgets/loading_indicator.dart';

/// Quote detail screen
class QuoteDetailScreen extends StatefulWidget {
  final String quoteId;
  final UserModel currentUser;

  const QuoteDetailScreen({
    super.key,
    required this.quoteId,
    required this.currentUser,
  });

  @override
  State<QuoteDetailScreen> createState() => _QuoteDetailScreenState();
}

class _QuoteDetailScreenState extends State<QuoteDetailScreen> {
  final QuoteService _quoteService = QuoteService();
  final PDFService _pdfService = PDFService();

  QuoteModel? _quote;
  ClientModel? _client;
  List<QuoteItemModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuote();
  }

  Future<void> _loadQuote() async {
    setState(() => _isLoading = true);

    try {
      final quote = await _quoteService.getQuoteById(widget.quoteId);
      // Load client and items here
      
      setState(() {
        _quote = quote;
        _isLoading = false;
      });
    } catch (e) {
      Logger.error('Error loading quote: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading quote: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generatePDF() async {
    if (_quote == null || _client == null) return;

    try {
      final pdfBytes = await _pdfService.generateQuotePDF(
        quote: _quote!,
        client: _client!,
        items: _items,
      );

      await _pdfService.sharePDF(pdfBytes, 'Quote_${_quote!.quoteNumber}.pdf');
    } catch (e) {
      Logger.error('Error generating PDF: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBaseScaffold(
      title: _quote?.quoteNumber ?? 'Quote Details',
      currentUser: widget.currentUser,
      currentScreen: 'quote_detail',
      additionalActions: [
        if (_quote != null)
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _generatePDF,
            tooltip: 'Generate PDF',
          ),
        if (_quote != null)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to edit screen
            },
            tooltip: 'Edit Quote',
          ),
      ],
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : _quote == null
              ? _buildErrorState()
              : _buildContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AppConstants.errorColor,
          ),
          const SizedBox(height: 16),
          const Text(
            'Quote not found',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildClientInfo(),
          const SizedBox(height: 24),
          _buildItemsSection(),
          const SizedBox(height: 24),
          _buildTotalsSection(),
          const SizedBox(height: 24),
          if (_quote!.notes != null) _buildNotesSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _quote!.quoteNumber,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildStatusBadge(_quote!.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Created: ${Helpers.formatDate(_quote!.createdAt!)}',
              style: TextStyle(color: AppConstants.textSecondaryColor),
            ),
            if (_quote!.validUntil != null)
              Text(
                'Valid Until: ${Helpers.formatDate(_quote!.validUntil!)}',
                style: TextStyle(color: AppConstants.textSecondaryColor),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfo() {
    if (_client == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Client Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.business, _client!.name),
            if (_client!.email != null)
              _buildInfoRow(Icons.email, _client!.email!),
            if (_client!.phone != null)
              _buildInfoRow(Icons.phone, _client!.phone!),
            if (_client!.address != null)
              _buildInfoRow(Icons.location_on, _client!.address!),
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
            const Text(
              'Items',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (_items.isEmpty)
              const Text('No items')
            else
              ..._items.map((item) => _buildItemRow(item)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(QuoteItemModel item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.itemName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (item.description != null)
                  Text(
                    item.description!,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              'x${item.quantity}',
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              Helpers.formatCurrency(item.unitPrice),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            child: Text(
              Helpers.formatCurrency(item.total),
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTotalRow('Subtotal', _quote!.subtotal),
            if (_quote!.discount != null && _quote!.discount! > 0)
              _buildTotalRow('Discount', -_quote!.discount!),
            _buildTotalRow('VAT (${(_quote!.vatRate * 100).toStringAsFixed(0)}%)', _quote!.vat),
            const Divider(),
            _buildTotalRow(
              'Total',
              _quote!.total,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
      ),
    );
  }

  Widget _buildNotesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(_quote!.notes!),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppConstants.textSecondaryColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'approved':
        color = AppConstants.successColor;
        break;
      case 'rejected':
        color = AppConstants.errorColor;
        break;
      case 'sent':
        color = AppConstants.infoColor;
        break;
      default:
        color = AppConstants.warningColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
