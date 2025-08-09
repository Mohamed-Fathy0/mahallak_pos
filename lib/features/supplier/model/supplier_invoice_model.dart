class SupplierInvoice {
  final int? id;
  final int supplierId;
  final String description;
  final double totalAmount;
  final double paidAmount;
  final String date;

  SupplierInvoice({
    this.id,
    required this.supplierId,
    required this.description,
    required this.totalAmount,
    required this.paidAmount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'supplier_id': supplierId,
    'description': description,
    'total_amount': totalAmount,
    'paid_amount': paidAmount,
    'date': date,
  };

  factory SupplierInvoice.fromMap(Map<String, dynamic> map) => SupplierInvoice(
    id: map['id'],
    supplierId: map['supplier_id'],
    description: map['description'],
    totalAmount: map['total_amount'],
    paidAmount: map['paid_amount'],
    date: map['date'],
  );
}
