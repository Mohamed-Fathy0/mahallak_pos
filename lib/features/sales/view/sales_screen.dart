import 'package:flutter/material.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/customers/model/customer_model.dart';
import 'package:mahallak_pos/features/customers/view/widgets/addCustomer_dialog.dart';
import 'package:mahallak_pos/features/stock/model/product_model.dart';
import 'package:mahallak_pos/features/stock/view/barcode_scanner_screen.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  final List<Map<String, dynamic>> cartItems = [];
  late AnimationController _cartAnimationController;
  late Animation<double> _cartAnimation;
  bool _isLoading = false;
  String _paymentType = 'cash'; // default
  Customer? _selectedCustomer;
  double _paidAmount = 0.0;

  double get total => cartItems.fold(
    0.0,
    (sum, item) => sum + (item['price'] * item['quantity']),
  );

  int get totalItems =>
      cartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));

  @override
  void initState() {
    super.initState();
    _cartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _cartAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _cartAnimationController,
        curve: Curves.elasticOut,
      ),
    );
    _loadProducts();
  }

  @override
  void dispose() {
    _cartAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final data = await DatabaseHelper.instance.getAllProducts();
      _allProducts = data.map((e) => Product.fromMap(e)).toList();
      setState(() => _filteredProducts = _allProducts);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addProduct(Product product) {
    final index = cartItems.indexWhere((item) => item['id'] == product.id);
    if (index != -1) {
      setState(() => cartItems[index]['quantity'] += 1);
    } else {
      setState(() {
        cartItems.add({
          'id': product.id,
          'name': product.name,
          'price': product.price,
          'quantity': 1,
        });
      });
    }
    _cartAnimationController.forward().then((_) {
      _cartAnimationController.reverse();
    });
  }

  void _removeProduct(int index) {
    setState(() => cartItems.removeAt(index));
  }

  void _updateQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _removeProduct(index);
    } else {
      setState(() => cartItems[index]['quantity'] = quantity);
    }
  }

  void _clearCart() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الإفراغ'),
            content: const Text('هل أنت متأكد من إفراغ السلة؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => cartItems.clear());
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text(
                  'إفراغ',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  void _selectCustomerDialog() async {
    final selected = await showDialog<Customer>(
      context: context,
      builder: (context) {
        // بناء Dialog لاختيار العميل من القائمة (أو زر لإضافة جديد)
        return SimpleDialog(
          title: const Text('اختر العميل'),
          children: [
            // استخدم بيانات العملاء المحفوظين
            FutureBuilder(
              future: DatabaseHelper.instance.getAllCustomers(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final customers = snapshot.data!;
                return Column(
                  children:
                      customers.map((cMap) {
                        final c = Customer.fromMap(cMap);
                        return ListTile(
                          title: Text(c.name),
                          onTap: () => Navigator.pop(context, c),
                        );
                      }).toList(),
                );
              },
            ),
            TextButton(
              child: const Text('إضافة عميل جديد'),
              onPressed: () async {
                final newCustomer = await showDialog(
                  context: context,
                  builder: (_) => const AddCustomerDialog(),
                );
                if (newCustomer != null) {
                  Navigator.pop(context, newCustomer);
                }
              },
            ),
          ],
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedCustomer = selected;
      });
    }
  }

  void _finishSale() async {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('السلة فارغة! أضف منتجات للبيع'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await DatabaseHelper.instance.saveInvoice(total, cartItems);
      await DatabaseHelper.instance.decreaseProductQuantities(cartItems);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('تم البيع بنجاح'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('عدد الأصناف: $totalItems'),
                  const SizedBox(height: 8),
                  Text(
                    'الإجمالي: ${total.toStringAsFixed(2)} ج',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'طريقة الدفع:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Radio<String>(
                            value: 'cash',
                            groupValue: _paymentType,
                            onChanged: (val) {
                              setState(() {
                                _paymentType = val!;
                                _selectedCustomer = null;
                                _paidAmount = 0.0;
                              });
                            },
                          ),
                          const Text('نقدي'),
                          const SizedBox(width: 16),
                          Radio<String>(
                            value: 'credit',
                            groupValue: _paymentType,
                            onChanged: (val) {
                              setState(() {
                                _paymentType = val!;
                              });
                              _selectCustomerDialog(); // افتح اختيار العميل
                            },
                          ),
                          const Text('آجل'),
                        ],
                      ),
                      if (_paymentType == 'credit') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedCustomer != null
                                  ? 'العميل: ${_selectedCustomer!.name}'
                                  : 'لم يتم اختيار عميل',
                              style: const TextStyle(color: Colors.blue),
                            ),
                            TextButton(
                              onPressed: _selectCustomerDialog,
                              child: const Text('تغيير'),
                            ),
                          ],
                        ),
                        TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'المبلغ المدفوع (إن وجد)',
                          ),
                          onChanged: (val) {
                            setState(() {
                              _paidAmount = double.tryParse(val) ?? 0.0;
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _clearCartSilently();
                  },
                  child: const Text('موافق'),
                ),
              ],
            ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearCartSilently() => setState(() => cartItems.clear());

  void _updateSearch(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filteredProducts =
          _allProducts.where((product) {
            return product.name.toLowerCase().contains(q) ||
                (product.category?.toLowerCase().contains(q) ?? false);
          }).toList();
    });
  }

  Future<void> _handleBarcodeScan(String barcode) async {
    final product = _allProducts.firstWhere(
      (p) => p.barcode == barcode,
      orElse: () => Product(id: null, name: '', price: 0),
    );

    if (product.id != null) {
      _addProduct(product);
    } else {
      final result = await showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text('المنتج غير مسجل'),
              content: const Text('هل ترغب في تسجيله الآن؟'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('لا'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('نعم'),
                ),
              ],
            ),
      );

      if (result == true) {
        final newProduct = await Navigator.push<Product>(
          context,
          MaterialPageRoute(
            builder: (context) => BarcodeScannerPage(preFilledBarcode: barcode),
          ),
        );

        if (newProduct != null) {
          await _loadProducts();
          _addProduct(newProduct);
        }
      }
    }
  }

  double _getCartQuantity(int? productId) {
    final Map<String, dynamic> item = cartItems.firstWhere(
      (item) => item['id'] == productId,
      orElse: () => {},
    );

    if (!item.containsKey('quantity') || item['quantity'] == null) return 0.0;

    return (item['quantity'] as num).toDouble();
  }

  Widget _buildProductCard(Product product) {
    final double displayedQuantity =
        (product.quantity ?? 0) - _getCartQuantity(product.id);

    Text('المخزون المتبقي: $displayedQuantity');

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.inventory, color: Colors.blue),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('السعر: ${product.price.toStringAsFixed(2)} ج'),
            if (product.quantity != null)
              Text(
                'المخزون المتبقي: ${displayedQuantity.toInt()}',
                style: TextStyle(
                  color:
                      (product.quantity! > 10) ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        trailing: Container(
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(20),
          ),
          child: IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _addProduct(product),
          ),
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${item['price'].toStringAsFixed(2)} ج',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed:
                        () => _updateQuantity(index, item['quantity'] - 1),
                    icon: const Icon(Icons.remove, size: 18),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Text(
                      item['quantity'].toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        () => _updateQuantity(index, item['quantity'] + 1),
                    icon: const Icon(Icons.add, size: 18),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(item['price'] * item['quantity']).toStringAsFixed(2)} ج',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  onPressed: () => _removeProduct(index),
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('نقطة البيع'),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          if (cartItems.isNotEmpty)
            AnimatedBuilder(
              animation: _cartAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _cartAnimation.value,
                  child: Container(
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$totalItems',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  // Search Section
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: const InputDecoration(
                                hintText: 'بحث باسم المنتج أو الفئة',
                                prefixIcon: Icon(Icons.search),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              onChanged: _updateSearch,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.qr_code_scanner,
                              color: Colors.white,
                            ),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => const BarcodeScannerPage(),
                                ),
                              );
                              if (result != null)
                                await _handleBarcodeScan(result);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Main Content
                  Expanded(
                    child:
                        cartItems.isEmpty && _searchController.text.isEmpty
                            ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_cart_outlined,
                                    size: 80,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'ابدأ بالبحث عن المنتجات أو امسح الباركود',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            : ListView(
                              children: [
                                // Products Section
                                if (_searchController.text.isNotEmpty &&
                                    _filteredProducts.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'المنتجات (${_filteredProducts.length})',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  ..._filteredProducts.map(
                                    (product) => _buildProductCard(product),
                                  ),
                                ],

                                // Cart Section
                                if (cartItems.isNotEmpty) ...[
                                  Container(
                                    color: Colors.white,
                                    padding: const EdgeInsets.all(16),
                                    margin: const EdgeInsets.only(top: 16),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.shopping_cart,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'السلة ($totalItems أصناف)',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...cartItems.asMap().entries.map(
                                    (entry) =>
                                        _buildCartItem(entry.value, entry.key),
                                  ),
                                  const SizedBox(
                                    height: 100,
                                  ), // Space for bottom sheet
                                ],
                              ],
                            ),
                  ),
                ],
              ),

      // Bottom Sheet for Total and Actions
      bottomSheet:
          cartItems.isNotEmpty
              ? Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الإجمالي:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${total.toStringAsFixed(2)} ج',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: ElevatedButton(
                              onPressed: _finishSale,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'إنهاء البيع',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _clearCart,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: const BorderSide(color: Colors.red),
                              ),
                              child: const Text(
                                'إفراغ',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
              : null,
    );
  }
}
