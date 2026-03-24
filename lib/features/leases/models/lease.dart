class Lease {
  final String id;
  final String propertyId;
  final String tenantId;
  final String unitNumber;
  final double rentAmount;
  final double securityDeposit;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Lease({
    required this.id,
    required this.propertyId,
    required this.tenantId,
    required this.unitNumber,
    required this.rentAmount,
    required this.securityDeposit,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'Active' && endDate.isAfter(DateTime.now());
  bool get isExpired => endDate.isBefore(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'tenantId': tenantId,
      'unitNumber': unitNumber,
      'rentAmount': rentAmount,
      'securityDeposit': securityDeposit,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Lease.fromMap(Map<String, dynamic> map) {
    return Lease(
      id: map['id'] as String,
      propertyId: map['propertyId'] as String,
      tenantId: map['tenantId'] as String,
      unitNumber: map['unitNumber'] as String,
      rentAmount: (map['rentAmount'] as num).toDouble(),
      securityDeposit: (map['securityDeposit'] as num).toDouble(),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      status: map['status'] as String,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Lease copyWith({
    String? id,
    String? propertyId,
    String? tenantId,
    String? unitNumber,
    double? rentAmount,
    double? securityDeposit,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lease(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      tenantId: tenantId ?? this.tenantId,
      unitNumber: unitNumber ?? this.unitNumber,
      rentAmount: rentAmount ?? this.rentAmount,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
