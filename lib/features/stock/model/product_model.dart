// ignore_for_file: public_member_api_docs, sort_constructors_first
class Product {
  final int? id;
  final String name;
  final double price;
  final int? quantity;
  final String? barcode;
  final String? category;
  final DateTime? expiryDate;
  final double? costPrice;
  final String? imagePath;

  Product({
    this.id,
    required this.name,
    required this.price,
    this.quantity,
    this.barcode,
    this.category,
    this.expiryDate,
    this.costPrice,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'barcode': barcode,
      'category': category,
      'expiryDate': expiryDate?.toIso8601String(),
      'costPrice': costPrice,
      'imagePath': imagePath,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      quantity: map['quantity'],
      barcode: map['barcode'],
      category: map['category'],
      expiryDate:
          map['expiryDate'] != null
              ? DateTime.tryParse(map['expiryDate'])
              : null,
      costPrice: map['costPrice'],
      imagePath: map['imagePath'],
    );
  }
}
