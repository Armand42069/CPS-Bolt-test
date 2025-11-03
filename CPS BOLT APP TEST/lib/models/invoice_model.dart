class InvoiceItemModel {
  final String id;
  final String invoiceId;
  final String? itemId;
  final String itemCode;
  final String itemName;
  final String? description;
  final double quantity;
  final double unitPrice;
  final double discountRate;
  final double discountAmount;
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double total;
  final int sortOrder;

  InvoiceItemModel({
    required this.id,
    required this.invoiceId,
    this.itemId,
    required this.itemCode,
    required this.itemName,
    this.description,
    required this.quantity,
    required this.unitPrice,
    required this.discountRate,
    required this.discountAmount,
    required this.subtotal,
    required this.taxRate,
    required this.taxAmount,
    required this.total,
    required this.sortOrder,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id'] as String,
      invoiceId: json['invoice_id'] as String,
      itemId: json['item_id'] as String?,
      itemCode: json['item_code'] as String,
      itemName: json['item_name'] as String,
      description: json['description'] as String?,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      discountRate: (json['discount_rate'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num).toDouble(),
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'item_id': itemId,
      'item_code': itemCode,
      'item_name': itemName,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'discount_rate': discountRate,
      'discount_amount': discountAmount,
      'subtotal': subtotal,
      'tax_rate': taxRate,
      'tax_amount': taxAmount,
      'total': total,
      'sort_order': sortOrder,
    };
  }
}

class InvoiceModel {
  final String id;
  final String invoiceNumber;
  final String? quoteId;
  final String clientId;
  final String status;
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double discountRate;
  final double discountAmount;
  final double total;
  final double amountPaid;
  final double balance;
  final String? notes;
  final String? terms;
  final DateTime? dueDate;
  final DateTime? paidDate;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<InvoiceItemModel> items;

  InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    this.quoteId,
    required this.clientId,
    required this.status,
    required this.subtotal,
    required this.taxRate,
    required this.taxAmount,
    required this.discountRate,
    required this.discountAmount,
    required this.total,
    required this.amountPaid,
    required this.balance,
    this.notes,
    this.terms,
    this.dueDate,
    this.paidDate,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    List<InvoiceItemModel> itemsList = [];
    if (json['items'] != null && json['items'] is List) {
      itemsList = (json['items'] as List)
          .map((item) => InvoiceItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return InvoiceModel(
      id: json['id'] as String,
      invoiceNumber: json['invoice_number'] as String,
      quoteId: json['quote_id'] as String?,
      clientId: json['client_id'] as String,
      status: json['status'] as String? ?? 'draft',
      subtotal: (json['subtotal'] as num).toDouble(),
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      discountRate: (json['discount_rate'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
      balance: (json['balance'] as num).toDouble(),
      notes: json['notes'] as String?,
      terms: json['terms'] as String?,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      paidDate: json['paid_date'] != null
          ? DateTime.parse(json['paid_date'] as String)
          : null,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      items: itemsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'quote_id': quoteId,
      'client_id': clientId,
      'status': status,
      'subtotal': subtotal,
      'tax_rate': taxRate,
      'tax_amount': taxAmount,
      'discount_rate': discountRate,
      'discount_amount': discountAmount,
      'total': total,
      'amount_paid': amountPaid,
      'balance': balance,
      'notes': notes,
      'terms': terms,
      'due_date': dueDate?.toIso8601String(),
      'paid_date': paidDate?.toIso8601String(),
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  InvoiceModel copyWith({
    String? id,
    String? invoiceNumber,
    String? quoteId,
    String? clientId,
    String? status,
    double? subtotal,
    double? taxRate,
    double? taxAmount,
    double? discountRate,
    double? discountAmount,
    double? total,
    double? amountPaid,
    double? balance,
    String? notes,
    String? terms,
    DateTime? dueDate,
    DateTime? paidDate,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<InvoiceItemModel>? items,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      quoteId: quoteId ?? this.quoteId,
      clientId: clientId ?? this.clientId,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      discountRate: discountRate ?? this.discountRate,
      discountAmount: discountAmount ?? this.discountAmount,
      total: total ?? this.total,
      amountPaid: amountPaid ?? this.amountPaid,
      balance: balance ?? this.balance,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  bool get isDraft => status == 'draft';
  bool get isPaid => status == 'paid';
  bool get isOverdue =>
      status == 'overdue' ||
      (status != 'paid' && dueDate != null && dueDate!.isBefore(DateTime.now()));
}
