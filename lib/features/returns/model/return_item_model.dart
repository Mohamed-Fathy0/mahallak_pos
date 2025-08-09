// models/return_item_model.dart
class ReturnItem {
  final int id;
  final int returnId;
  final String productName;
  final int quantity;
  final double price;

  ReturnItem({
    required this.id,
    required this.returnId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory ReturnItem.fromMap(Map<String, dynamic> map) => ReturnItem(
    id: map['id'],
    returnId: map['return_id'],
    productName: map['product_name'],
    quantity: map['quantity'],
    price: map['price'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'return_id': returnId,
    'product_name': productName,
    'quantity': quantity,
    'price': price,
  };
}
