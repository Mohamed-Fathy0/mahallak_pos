class SupplierPayment {
  final int? id;
  final int supplierId;
  final double amount;
  final String date;
  final String? note;

  SupplierPayment({
    this.id,
    required this.supplierId,
    required this.amount,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'supplier_id': supplierId,
    'amount': amount,
    'date': date,
    'note': note,
  };

  factory SupplierPayment.fromMap(Map<String, dynamic> map) => SupplierPayment(
    id: map['id'],
    supplierId: map['supplier_id'],
    amount: map['amount'],
    date: map['date'],
    note: map['note'],
  );
}
