class PermissionModel {
  final String id;
  final String userId;
  final bool canCreateQuotes;
  final bool canEditQuotes;
  final bool canDeleteQuotes;
  final bool canViewQuotes;
  final bool canManageClients;
  final bool canManageProducts;
  final bool canManageUsers;
  final bool canViewReports;
  final bool canGenerateInvoices;
  final DateTime createdAt;
  final DateTime updatedAt;

  PermissionModel({
    required this.id,
    required this.userId,
    required this.canCreateQuotes,
    required this.canEditQuotes,
    required this.canDeleteQuotes,
    required this.canViewQuotes,
    required this.canManageClients,
    required this.canManageProducts,
    required this.canManageUsers,
    required this.canViewReports,
    required this.canGenerateInvoices,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      canCreateQuotes: json['can_create_quotes'] as bool? ?? false,
      canEditQuotes: json['can_edit_quotes'] as bool? ?? false,
      canDeleteQuotes: json['can_delete_quotes'] as bool? ?? false,
      canViewQuotes: json['can_view_quotes'] as bool? ?? true,
      canManageClients: json['can_manage_clients'] as bool? ?? false,
      canManageProducts: json['can_manage_products'] as bool? ?? false,
      canManageUsers: json['can_manage_users'] as bool? ?? false,
      canViewReports: json['can_view_reports'] as bool? ?? false,
      canGenerateInvoices: json['can_generate_invoices'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'can_create_quotes': canCreateQuotes,
      'can_edit_quotes': canEditQuotes,
      'can_delete_quotes': canDeleteQuotes,
      'can_view_quotes': canViewQuotes,
      'can_manage_clients': canManageClients,
      'can_manage_products': canManageProducts,
      'can_manage_users': canManageUsers,
      'can_view_reports': canViewReports,
      'can_generate_invoices': canGenerateInvoices,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  PermissionModel copyWith({
    String? id,
    String? userId,
    bool? canCreateQuotes,
    bool? canEditQuotes,
    bool? canDeleteQuotes,
    bool? canViewQuotes,
    bool? canManageClients,
    bool? canManageProducts,
    bool? canManageUsers,
    bool? canViewReports,
    bool? canGenerateInvoices,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PermissionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      canCreateQuotes: canCreateQuotes ?? this.canCreateQuotes,
      canEditQuotes: canEditQuotes ?? this.canEditQuotes,
      canDeleteQuotes: canDeleteQuotes ?? this.canDeleteQuotes,
      canViewQuotes: canViewQuotes ?? this.canViewQuotes,
      canManageClients: canManageClients ?? this.canManageClients,
      canManageProducts: canManageProducts ?? this.canManageProducts,
      canManageUsers: canManageUsers ?? this.canManageUsers,
      canViewReports: canViewReports ?? this.canViewReports,
      canGenerateInvoices: canGenerateInvoices ?? this.canGenerateInvoices,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static PermissionModel defaultPermissions(String userId) {
    return PermissionModel(
      id: '',
      userId: userId,
      canCreateQuotes: false,
      canEditQuotes: false,
      canDeleteQuotes: false,
      canViewQuotes: true,
      canManageClients: false,
      canManageProducts: false,
      canManageUsers: false,
      canViewReports: false,
      canGenerateInvoices: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  static PermissionModel adminPermissions(String userId) {
    return PermissionModel(
      id: '',
      userId: userId,
      canCreateQuotes: true,
      canEditQuotes: true,
      canDeleteQuotes: true,
      canViewQuotes: true,
      canManageClients: true,
      canManageProducts: true,
      canManageUsers: true,
      canViewReports: true,
      canGenerateInvoices: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
