
class Tenant {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String propertyId;
  final String propertyTitle;
  final DateTime leaseStart;
  final DateTime leaseEnd;
  final double rentAmount;
  final String status; // Active, Expired, etc.

  Tenant({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.propertyId,
    required this.propertyTitle,
    required this.leaseStart,
    required this.leaseEnd,
    required this.rentAmount,
    this.status = 'Active',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'leaseStart': leaseStart.toIso8601String(),
      'leaseEnd': leaseEnd.toIso8601String(),
      'rentAmount': rentAmount,
      'status': status,
    };
  }

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      propertyId: json['propertyId'],
      propertyTitle: json['propertyTitle'] ?? 'Unnamed Property',
      leaseStart: DateTime.parse(json['leaseStart']),
      leaseEnd: DateTime.parse(json['leaseEnd']),
      rentAmount: json['rentAmount'].toDouble(),
      status: json['status'] ?? 'Active',
    );
  }
}
