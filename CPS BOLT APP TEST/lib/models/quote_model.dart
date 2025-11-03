class QuoteItemModel {
  final String id;
  final String quoteId;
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

  QuoteItemModel({
    required this.id,
    required this.quoteId,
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

  factory QuoteItemModel.fromJson(Map<String, dynamic> json) {
    return QuoteItemModel(
      id: json['id'] as String,
      quoteId: json['quote_id'] as String,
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
      'quote_id': quoteId,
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

  QuoteItemModel copyWith({
    String? id,
    String? quoteId,
    String? itemId,
    String? itemCode,
    String? itemName,
    String? description,
    double? quantity,
    double? unitPrice,
    double? discountRate,
    double? discountAmount,
    double? subtotal,
    double? taxRate,
    double? taxAmount,
    double? total,
    int? sortOrder,
  }) {
    return QuoteItemModel(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      itemId: itemId ?? this.itemId,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discountRate: discountRate ?? this.discountRate,
      discountAmount: discountAmount ?? this.discountAmount,
      subtotal: subtotal ?? this.subtotal,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      total: total ?? this.total,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class QuoteModel {
  final String id;
  final String quoteNumber;
  final String clientId;
  final String status;
  final int version;
  final String? parentQuoteId;
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double discountRate;
  final double discountAmount;
  final double total;
  final String? notes;
  final String? terms;
  final DateTime? validUntil;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<QuoteItemModel> items;

  QuoteModel({
    required this.id,
    required this.quoteNumber,
    required this.clientId,
    required this.status,
    required this.version,
    this.parentQuoteId,
    required this.subtotal,
    required this.taxRate,
    required this.taxAmount,
    required this.discountRate,
    required this.discountAmount,
    required this.total,
    this.notes,
    this.terms,
    this.validUntil,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    List<QuoteItemModel> itemsList = [];
    if (json['items'] != null && json['items'] is List) {
      itemsList = (json['items'] as List)
          .map((item) => QuoteItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return QuoteModel(
      id: json['id'] as String,
      quoteNumber: json['quote_number'] as String,
      clientId: json['client_id'] as String,
      status: json['status'] as String? ?? 'draft',
      version: json['version'] as int? ?? 1,
      parentQuoteId: json['parent_quote_id'] as String?,
      subtotal: (json['subtotal'] as num).toDouble(),
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      discountRate: (json['discount_rate'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      notes: json['notes'] as String?,
      terms: json['terms'] as String?,
      validUntil: json['valid_until'] != null
          ? DateTime.parse(json['valid_until'] as String)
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
      'quote_number': quoteNumber,
      'client_id': clientId,
      'status': status,
      'version': version,
      'parent_quote_id': parentQuoteId,
      'subtotal': subtotal,
      'tax_rate': taxRate,
      'tax_amount': taxAmount,
      'discount_rate': discountRate,
      'discount_amount': discountAmount,
      'total': total,
      'notes': notes,
      'terms': terms,
      'valid_until': validUntil?.toIso8601String(),
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  QuoteModel copyWith({
    String? id,
    String? quoteNumber,
    String? clientId,
    String? status,
    int? version,
    String? parentQuoteId,
    double? subtotal,
    double? taxRate,
    double? taxAmount,
    double? discountRate,
    double? discountAmount,
    double? total,
    String? notes,
    String? terms,
    DateTime? validUntil,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<QuoteItemModel>? items,
  }) {
    return QuoteModel(
      id: id ?? this.id,
      quoteNumber: quoteNumber ?? this.quoteNumber,
      clientId: clientId ?? this.clientId,
      status: status ?? this.status,
      version: version ?? this.version,
      parentQuoteId: parentQuoteId ?? this.parentQuoteId,
      subtotal: subtotal ?? this.subtotal,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      discountRate: discountRate ?? this.discountRate,
      discountAmount: discountAmount ?? this.discountAmount,
      total: total ?? this.total,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      validUntil: validUntil ?? this.validUntil,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  bool get isDraft => status == 'draft';
  bool get isSent => status == 'sent';
  bool get isAccepted => status == 'accepted';
  bool get isExpired => status == 'expired' ||
      (validUntil != null && validUntil!.isBefore(DateTime.now()));
}
