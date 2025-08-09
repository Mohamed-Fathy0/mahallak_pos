class Return {
  final int id;
  final int invoiceId;
  final String date;
  final String? reason;

  Return({
    required this.id,
    required this.invoiceId,
    required this.date,
    this.reason,
  });

  factory Return.fromMap(Map<String, dynamic> map) => Return(
    id: map['id'],
    invoiceId: map['invoice_id'],
    date: map['date'],
    reason: map['reason'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'invoice_id': invoiceId,
    'date': date,
    'reason': reason,
  };
}
