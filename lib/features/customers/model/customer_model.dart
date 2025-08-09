class Customer {
  final int? id;
  final String name;
  final String? phone;
  final String? notes;
  final double totalDebt;
  final double totalPaid;

  Customer({
    this.id,
    required this.name,
    this.phone,
    this.notes,
    this.totalDebt = 0.0,
    this.totalPaid = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'notes': notes,
    'totalDebt': totalDebt,
    'totalPaid': totalPaid,
  };

  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
    id: map['id'],
    name: map['name'],
    phone: map['phone'],
    notes: map['notes'],
    totalDebt: (map['totalDebt'] ?? 0).toDouble(),
    totalPaid: (map['totalPaid'] ?? 0).toDouble(),
  );
}
