import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/quote_model.dart';
import '../models/client_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/logger.dart';

/// Service for generating PDF documents
class PDFService {
  /// Generate quote PDF
  Future<Uint8List> generateQuotePDF({
    required QuoteModel quote,
    required ClientModel client,
    required List<QuoteItemModel> items,
  }) async {
    try {
      Logger.info('Generating PDF for quote: ${quote.quoteNumber}');

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (context) => [
            _buildHeader(),
            pw.SizedBox(height: 20),
            _buildQuoteInfo(quote),
            pw.SizedBox(height: 20),
            _buildClientInfo(client),
            pw.SizedBox(height: 20),
            _buildItemsTable(items),
            pw.SizedBox(height: 20),
            _buildTotals(quote),
            pw.SizedBox(height: 30),
            _buildTermsAndConditions(quote),
            pw.Spacer(),
            _buildFooter(),
          ],
        ),
      );

      final bytes = await pdf.save();
      Logger.info('PDF generated successfully');
      return bytes;
    } catch (e) {
      Logger.error('Error generating PDF: $e');
      rethrow;
    }
  }

  /// Build PDF header
  pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  AppConstants.companyName,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#FF6B35'),
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  AppConstants.companyLocation,
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.Text(
                  'Phone: ${AppConstants.companyPhone}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.Text(
                  'Email: ${AppConstants.companyEmail}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        pw.Divider(thickness: 2, color: PdfColor.fromHex('#FF6B35')),
      ],
    );
  }

  /// Build quote information section
  pw.Widget _buildQuoteInfo(QuoteModel quote) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F5F5F5'),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'QUOTATION',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text('Quote #: ${quote.quoteNumber}'),
              pw.Text('Date: ${Helpers.formatDate(quote.createdAt)}'),
              if (quote.validUntil != null)
                pw.Text('Valid Until: ${Helpers.formatDate(quote.validUntil!)}'),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'Status: ${quote.status.toUpperCase()}',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: _getStatusColor(quote.status),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build client information section
  pw.Widget _buildClientInfo(ClientModel client) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Bill To:',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(client.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          if (client.contactPerson != null)
            pw.Text('Attn: ${client.contactPerson}'),
          if (client.email != null)
            pw.Text('Email: ${client.email}'),
          if (client.phone != null)
            pw.Text('Phone: ${client.phone}'),
          if (client.address != null)
            pw.Text(client.address!),
        ],
      ),
    );
  }

  /// Build items table
  pw.Widget _buildItemsTable(List<QuoteItemModel> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#FF6B35'),
          ),
          children: [
            _buildTableCell('Item', isHeader: true),
            _buildTableCell('Description', isHeader: true),
            _buildTableCell('Qty', isHeader: true),
            _buildTableCell('Unit Price', isHeader: true),
            _buildTableCell('Total', isHeader: true),
          ],
        ),
        // Items
        ...items.map((item) => pw.TableRow(
          children: [
            _buildTableCell(item.itemName ?? 'N/A'),
            _buildTableCell(item.description ?? ''),
            _buildTableCell(item.quantity.toString()),
            _buildTableCell(Helpers.formatCurrency(item.unitPrice)),
            _buildTableCell(Helpers.formatCurrency(item.totalPrice)),
          ],
        )),
      ],
    );
  }

  /// Build table cell
  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.white : PdfColors.black,
          fontSize: isHeader ? 10 : 9,
        ),
      ),
    );
  }

  /// Build totals section
  pw.Widget _buildTotals(QuoteModel quote) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 250,
        padding: const pw.EdgeInsets.all(15),
        decoration: pw.BoxDecoration(
          color: PdfColor.fromHex('#F5F5F5'),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        ),
        child: pw.Column(
          children: [
            _buildTotalRow('Subtotal:', quote.subtotal),
            if (quote.discount != null && quote.discount! > 0)
              _buildTotalRow('Discount:', -quote.discount!),
            _buildTotalRow('VAT (${(AppConstants.defaultVatRate * 100).toStringAsFixed(0)}%):', quote.vatAmount ?? 0),
            pw.Divider(thickness: 2),
            _buildTotalRow(
              'Total:',
              quote.total,
              isBold: true,
              fontSize: 14,
            ),
          ],
        ),
      ),
    );
  }

  /// Build total row
  pw.Widget _buildTotalRow(
    String label,
    double amount, {
    bool isBold = false,
    double fontSize = 10,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: fontSize,
            ),
          ),
          pw.Text(
            Helpers.formatCurrency(amount),
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }

  /// Build terms and conditions
  pw.Widget _buildTermsAndConditions(QuoteModel quote) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Terms & Conditions:',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          quote.terms ?? 'Standard terms and conditions apply.',
          style: const pw.TextStyle(fontSize: 9),
        ),
        if (quote.notes != null && quote.notes!.isNotEmpty) ...[
          pw.SizedBox(height: 10),
          pw.Text(
            'Notes:',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            quote.notes!,
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ],
    );
  }

  /// Build footer
  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Text(
          'Thank you for your business!',
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          '${AppConstants.companyName} - ${AppConstants.companyWebsite}',
          style: const pw.TextStyle(fontSize: 8),
        ),
      ],
    );
  }

  /// Get status color
  PdfColor _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'accepted':
        return PdfColors.green;
      case 'pending':
      case 'draft':
        return PdfColors.orange;
      case 'rejected':
      case 'cancelled':
        return PdfColors.red;
      default:
        return PdfColors.grey;
    }
  }

  /// Print PDF
  Future<void> printPDF(Uint8List pdfBytes) async {
    try {
      Logger.info('Printing PDF');
      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
      );
    } catch (e) {
      Logger.error('Error printing PDF: $e');
      rethrow;
    }
  }

  /// Share PDF
  Future<void> sharePDF(Uint8List pdfBytes, String filename) async {
    try {
      Logger.info('Sharing PDF: $filename');
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: filename,
      );
    } catch (e) {
      Logger.error('Error sharing PDF: $e');
      rethrow;
    }
  }
}
