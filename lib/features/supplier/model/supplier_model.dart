class Supplier {
  final int? id;
  final String name;
  final String? phone;
  final String? notes;

  Supplier({this.id, required this.name, this.phone, this.notes});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'notes': notes,
  };

  factory Supplier.fromMap(Map<String, dynamic> map) => Supplier(
    id: map['id'],
    name: map['name'],
    phone: map['phone'],
    notes: map['notes'],
  );
}
