import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/stock/model/product_model.dart';
import 'package:mahallak_pos/features/stock/view/barcode_scanner_screen.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  List<Product> _products = [];
  String _searchTerm = '';

  final _searchController = TextEditingController();
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final barcodeController = TextEditingController();
  final categoryController = TextEditingController();
  final costPriceController = TextEditingController();
  final expiryDateController = TextEditingController();

  DateTime? selectedExpiryDate;
  File? selectedImage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final productList = await DatabaseHelper.instance.getAllProducts();
    setState(() {
      _products = productList.map((e) => Product.fromMap(e)).toList();
    });
  }

  //add
  bool _isUploadingImage = false;
  bool _isFormChanged = false;

  void _showAddProductDialog() {
    nameController.clear();
    priceController.clear();
    quantityController.clear();
    barcodeController.clear();
    categoryController.clear();
    costPriceController.clear();
    expiryDateController.clear();
    selectedExpiryDate = null;
    selectedImage = null;
    _isFormChanged = false;

    showModalBottomSheet(
      context: context,

      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            if (_isFormChanged) {
              final confirm = await showDialog<bool>(
                context: context,
                builder:
                    (ctx) => AlertDialog(
                      title: const Text('لم يتم الحفظ'),
                      content: const Text('هل تريد الخروج مع حفظ التغييرات؟'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('إلغاء'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx, true);
                          },
                          child: const Text('حفظ'),
                        ),
                      ],
                    ),
              );
              return confirm ?? false;
            }
            return true;
          },
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: StatefulBuilder(
              builder:
                  (context, setModalState) => SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'إضافة منتج جديد',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          nameController,
                          'اسم المنتج *',
                          onChanged: (_) => _isFormChanged = true,
                        ),
                        _buildTextField(
                          priceController,
                          'سعر البيع *',
                          type: TextInputType.number,
                          onChanged: (_) => _isFormChanged = true,
                        ),
                        _buildTextField(
                          quantityController,
                          'الكمية',
                          type: TextInputType.number,
                          onChanged: (_) => _isFormChanged = true,
                        ),
                        _buildTextField(
                          costPriceController,
                          'سعر الشراء',
                          type: TextInputType.number,
                          onChanged: (_) => _isFormChanged = true,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                barcodeController,
                                'الباركود',

                                onChanged: (_) => _isFormChanged = true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.qr_code_scanner,
                                color: Colors.blue,
                              ),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const BarcodeScannerPage(),
                                  ),
                                );
                                if (result != null) {
                                  setModalState(() {
                                    barcodeController.text = result;
                                    _isFormChanged = true;
                                  });
                                }
                              },
                            ),
                          ],
                        ),

                        _buildTextField(
                          categoryController,
                          'الفئة',
                          onChanged: (_) => _isFormChanged = true,
                        ),
                        GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              locale: const Locale('ar', ''),
                            );
                            if (picked != null) {
                              setModalState(() {
                                selectedExpiryDate = picked;
                                expiryDateController.text = DateFormat(
                                  'yyyy-MM-dd',
                                ).format(picked);
                                _isFormChanged = true;
                              });
                            }
                          },
                          child: AbsorbPointer(
                            child: _buildTextField(
                              expiryDateController,
                              'تاريخ الانتهاء (اختياري)',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // صورة
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () async {
                                setModalState(() => _isUploadingImage = true);
                                final picked = await ImagePicker().pickImage(
                                  source: ImageSource.gallery,
                                );
                                if (picked != null) {
                                  await Future.delayed(
                                    const Duration(milliseconds: 800),
                                  ); // محاكاة رفع
                                  setModalState(() {
                                    selectedImage = File(picked.path);
                                    _isUploadingImage = false;
                                    _isFormChanged = true;
                                  });
                                } else {
                                  setModalState(
                                    () => _isUploadingImage = false,
                                  );
                                }
                              },
                              icon: const Icon(Icons.image),
                              label: const Text('إضافة صورة'),
                            ),
                            const SizedBox(width: 10),
                            if (_isUploadingImage)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            if (!_isUploadingImage && selectedImage != null)
                              const Text(
                                '✔️ صورة مضافة',
                                style: TextStyle(color: Colors.green),
                              ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () async {
                            if (nameController.text.isEmpty ||
                                priceController.text.isEmpty)
                              return;

                            final product = Product(
                              name: nameController.text,
                              price:
                                  double.tryParse(priceController.text) ?? 0.0,
                              quantity: int.tryParse(
                                quantityController.text ?? '',
                              ),
                              barcode:
                                  barcodeController.text.isNotEmpty
                                      ? barcodeController.text
                                      : null,
                              category:
                                  categoryController.text.isNotEmpty
                                      ? categoryController.text
                                      : null,
                              costPrice: double.tryParse(
                                costPriceController.text,
                              ),
                              expiryDate: selectedExpiryDate,
                              imagePath: selectedImage?.path,
                            );

                            await DatabaseHelper.instance.insertProduct(
                              product.toMap(),
                            );
                            _loadProducts();
                            Navigator.pop(context);
                          },
                          child: const Center(child: Text('إضافة المنتج')),
                        ),
                      ],
                    ),
                  ),
            ),
          ),
        );
      },
    );
  }

  // edit
  void _showEditProductDialog(Product product) {
    nameController.text = product.name;
    priceController.text = product.price.toString();
    quantityController.text = product.quantity?.toString() ?? '';
    barcodeController.text = product.barcode ?? '';
    categoryController.text = product.category ?? '';
    costPriceController.text = product.costPrice?.toString() ?? '';
    selectedExpiryDate = product.expiryDate;
    expiryDateController.text =
        product.expiryDate != null
            ? DateFormat('yyyy-MM-dd').format(product.expiryDate!)
            : '';
    selectedImage = product.imagePath != null ? File(product.imagePath!) : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تعديل المنتج',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(nameController, 'اسم المنتج *'),
                  _buildTextField(
                    priceController,
                    'سعر البيع *',
                    type: TextInputType.number,
                  ),
                  _buildTextField(
                    quantityController,
                    'الكمية',
                    type: TextInputType.number,
                  ),
                  _buildTextField(
                    costPriceController,
                    'سعر الشراء',
                    type: TextInputType.number,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(barcodeController, 'الباركود'),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(
                          Icons.qr_code_scanner,
                          color: Colors.blue,
                        ),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BarcodeScannerPage(),
                            ),
                          );
                          if (result != null) {
                            setState(() {
                              barcodeController.text = result;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  _buildTextField(categoryController, 'الفئة'),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        locale: const Locale('ar', ''),
                      );
                      if (picked != null) {
                        setState(() {
                          selectedExpiryDate = picked;
                          expiryDateController.text = DateFormat(
                            'yyyy-MM-dd',
                          ).format(picked);
                        });
                      }
                    },
                    child: AbsorbPointer(
                      child: _buildTextField(
                        expiryDateController,
                        'تاريخ الانتهاء (اختياري)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final picked = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                          );
                          if (picked != null) {
                            setState(() => selectedImage = File(picked.path));
                          }
                        },
                        icon: const Icon(Icons.image),
                        label: const Text('تغيير الصورة'),
                      ),
                      const SizedBox(width: 10),
                      if (selectedImage != null)
                        const Text(
                          '✔️ صورة مضافة',
                          style: TextStyle(color: Colors.green),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isEmpty ||
                          priceController.text.isEmpty)
                        return;

                      final updatedProduct = Product(
                        id: product.id,
                        name: nameController.text,
                        price: double.tryParse(priceController.text) ?? 0.0,
                        quantity: int.tryParse(quantityController.text ?? ''),
                        barcode:
                            barcodeController.text.isNotEmpty
                                ? barcodeController.text
                                : null,
                        category:
                            categoryController.text.isNotEmpty
                                ? categoryController.text
                                : null,
                        costPrice: double.tryParse(costPriceController.text),
                        expiryDate: selectedExpiryDate,
                        imagePath: selectedImage?.path,
                      );

                      await DatabaseHelper.instance.updateProduct(
                        updatedProduct.toMap(),
                      );
                      Navigator.pop(context);
                      _loadProducts();
                    },
                    child: const Center(child: Text('حفظ التعديلات')),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType? type,
    void Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        onChanged: onChanged,
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _deleteProduct(int id) async {
    await DatabaseHelper.instance.deleteProduct(id);
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts =
        _products.where((product) {
          final name = product.name.toLowerCase();
          final category = product.category?.toLowerCase() ?? '';
          final query = _searchTerm.toLowerCase();
          return name.contains(query) || category.contains(query);
        }).toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'إدارة المخزون',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inventory_2, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 4),
                Text(
                  '${filteredProducts.length}',
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Enhanced Header Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Modern Search Field
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم المنتج أو الفئة...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                      prefixIcon: Container(
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          Icons.search,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                      ),
                      suffixIcon:
                          _searchTerm.isNotEmpty
                              ? IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: Colors.grey.shade600,
                                  size: 20,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchTerm = '');
                                },
                              )
                              : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                    onChanged: (value) => setState(() => _searchTerm = value),
                  ),
                ),
                const SizedBox(height: 20),

                // Enhanced Add Product Button
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade600, Colors.blue.shade400],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _showAddProductDialog,
                    icon: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    label: const Text(
                      'إضافة منتج جديد',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Enhanced Products List Section
          Expanded(
            child:
                filteredProducts.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                      onRefresh: () async {
                        await Future.delayed(const Duration(milliseconds: 500));
                        await _loadProducts();
                      },
                      color: Colors.blue,
                      backgroundColor: Colors.white,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: filteredProducts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return _buildProductCard(context, product);
                        },
                      ),
                    ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductDialog,
        backgroundColor: Colors.blue,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 50),
          const SizedBox(height: 20),
          Text(
            'لا توجد منتجات متاحة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'انقر على زر + لإضافة منتج جديد',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _showAddProductDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'إضافة منتج جديد',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showEditProductDialog(product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Product Image
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  image:
                      product.imagePath != null
                          ? DecorationImage(
                            image: FileImage(File(product.imagePath!)),
                            fit: BoxFit.cover,
                          )
                          : null,
                ),
                child:
                    product.imagePath == null
                        ? Icon(
                          Icons.inventory_2,
                          size: 30,
                          color: Colors.grey.shade400,
                        )
                        : null,
              ),
              const SizedBox(width: 12),

              // Product Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category ?? 'بدون فئة',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${product.quantity ?? 0} متوفر',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            NumberFormat.currency(
                              symbol: 'ر.س',
                              decimalDigits: 2,
                            ).format(product.price),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action Buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color: Colors.blue.shade600,
                      size: 20,
                    ),
                    onPressed: () => _showEditProductDialog(product),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: Colors.red.shade600,
                      size: 20,
                    ),
                    onPressed: () => _showDeleteConfirmation(product.id!),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(int productId) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('حذف المنتج'),
            content: const Text('هل أنت متأكد أنك تريد حذف هذا المنتج؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  _deleteProduct(productId);
                  Navigator.pop(context);
                },
                child: const Text('حذف', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }
}
