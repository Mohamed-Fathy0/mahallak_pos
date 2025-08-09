import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/supplier/model/supplier_model.dart';
import 'package:mahallak_pos/features/supplier/view/screens/supplier_details_screen.dart';
import 'package:mahallak_pos/features/supplier/view/widgets/add_supplier_dialog.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen>
    with TickerProviderStateMixin {
  final DatabaseHelper databaseHelper = DatabaseHelper.instance;
  late Future<List<Supplier>> _suppliersFuture;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isSearchActive = false;
  String _searchQuery = '';

  // Debounce timer for search optimization
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _suppliersFuture = databaseHelper.getAllSuppliers();
    _searchController.addListener(_onSearchChanged);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    // Cancel previous timer
    _debounceTimer?.cancel();

    // Start new timer for debounced search
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      final query = _searchController.text.trim();
      if (query != _searchQuery) {
        setState(() {
          _searchQuery = query;
          _isSearchActive = query.isNotEmpty;
          _suppliersFuture =
              query.isEmpty
                  ? databaseHelper.getAllSuppliers()
                  : databaseHelper.searchSuppliers(query);
        });
      }
    });
  }

  Future<void> _refreshSuppliers() async {
    setState(() {
      _suppliersFuture =
          _searchQuery.isEmpty
              ? databaseHelper.getAllSuppliers()
              : databaseHelper.searchSuppliers(_searchQuery);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearchActive = false;
      _searchQuery = '';
      _suppliersFuture = databaseHelper.getAllSuppliers();
    });
  }

  Future<void> _deleteSupplier(Supplier supplier) async {
    final confirmed = await _showDeleteConfirmationDialog(supplier);
    if (confirmed == true) {
      try {
        await databaseHelper.deleteSupplier(supplier.id!);
        _refreshSuppliers();
        _showSnackBar(
          'تم حذف المورد "${supplier.name}" بنجاح',
          Colors.green,
          Icons.check_circle,
        );
      } catch (e) {
        _showSnackBar('فشل في حذف المورد: $e', Colors.red, Icons.error);
      }
    }
  }

  Future<bool?> _showDeleteConfirmationDialog(Supplier supplier) {
    return showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text('تأكيد الحذف'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('هل أنت متأكد من حذف المورد؟'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          supplier.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          supplier.name,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'لا يمكن التراجع عن هذا الإجراء.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('حذف'),
              ),
            ],
          ),
    );
  }

  void _showSnackBar(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // void _showSupplierOptions(Supplier supplier) {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder:
  //         (context) => Container(
  //           padding: const EdgeInsets.all(20),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Container(
  //                 width: 40,
  //                 height: 4,
  //                 decoration: BoxDecoration(
  //                   color: Colors.grey[300],
  //                   borderRadius: BorderRadius.circular(2),
  //                 ),
  //               ),
  //               const SizedBox(height: 20),
  //               ListTile(
  //                 leading: CircleAvatar(
  //                   backgroundColor:
  //                       Theme.of(context).colorScheme.primaryContainer,
  //                   child: Text(
  //                     supplier.name.substring(0, 1).toUpperCase(),
  //                     style: TextStyle(
  //                       color: Theme.of(context).colorScheme.onPrimaryContainer,
  //                     ),
  //                   ),
  //                 ),
  //                 title: Text(
  //                   supplier.name,
  //                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //                 subtitle:
  //                     supplier.phone != null && supplier.phone!.isNotEmpty
  //                         ? Text(supplier.phone!)
  //                         : null,
  //               ),
  //               const Divider(),
  //               ListTile(
  //                 leading: const Icon(Icons.visibility),
  //                 title: const Text('عرض التفاصيل'),
  //                 onTap: () async {
  //                   Navigator.pop(context);
  //                   await Navigator.push(
  //                     context,
  //                     MaterialPageRoute(
  //                       builder:
  //                           (context) =>
  //                               SupplierDetailsScreen(supplier: supplier),
  //                     ),
  //                   );
  //                   _refreshSuppliers();
  //                 },
  //               ),
  //               ListTile(
  //                 leading: const Icon(Icons.edit, color: Colors.blue),
  //                 title: const Text('تعديل'),
  //                 onTap: () async {
  //                   Navigator.pop(context);
  //                   await showDialog(
  //                     context: context,
  //                     builder: (_) => AddSupplierDialog(),
  //                   );
  //                   _refreshSuppliers();
  //                 },
  //               ),
  //               ListTile(
  //                 leading: const Icon(Icons.delete, color: Colors.red),
  //                 title: const Text('حذف', style: TextStyle(color: Colors.red)),
  //                 onTap: () {
  //                   Navigator.pop(context);
  //                   _deleteSupplier(supplier);
  //                 },
  //               ),
  //               const SizedBox(height: 10),
  //             ],
  //           ),
  //         ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الموردين"),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        actions: [
          if (_isSearchActive)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearSearch,
              tooltip: 'مسح البحث',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshSuppliers,
            tooltip: 'تحديث',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await showDialog(
            context: context,
            builder: (_) => const AddSupplierDialog(),
          );
          _refreshSuppliers();
        },
        icon: const Icon(Icons.add),
        label: const Text("إضافة مورد"),
        elevation: 4,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Enhanced Search Bar
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'ابحث عن مورد...',
                  prefixIcon: Icon(
                    Icons.search,
                    color:
                        _isSearchActive
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                  ),
                  suffixIcon:
                      _isSearchActive
                          ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: _clearSearch,
                          )
                          : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
            ),

            // Search Results Indicator
            if (_isSearchActive)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'نتائج البحث عن: "$_searchQuery"',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            // Suppliers List
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshSuppliers,
                child: FutureBuilder<List<Supplier>>(
                  future: _suppliersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('جاري تحميل البيانات...'),
                          ],
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'حدث خطأ أثناء جلب البيانات',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'تحقق من اتصالك بالإنترنت وحاول مرة أخرى',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey[600]),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: _refreshSuppliers,
                              icon: const Icon(Icons.refresh),
                              label: const Text('حاول مرة أخرى'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isSearchActive
                                  ? Icons.search_off
                                  : Icons.group_off,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 24),
                            Text(
                              _isSearchActive
                                  ? 'لا توجد نتائج للبحث'
                                  : 'لا يوجد موردين مسجلين',
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _isSearchActive
                                  ? 'جرب البحث بكلمات مختلفة'
                                  : 'انقر على زر "+" لإضافة مورد جديد',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Colors.grey[500]),
                              textAlign: TextAlign.center,
                            ),
                            if (_isSearchActive) ...[
                              const SizedBox(height: 24),
                              OutlinedButton.icon(
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.clear),
                                label: const Text('مسح البحث'),
                              ),
                            ],
                          ],
                        ),
                      );
                    }

                    final suppliers = snapshot.data!;
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: suppliers.length,
                      itemBuilder: (context, index) {
                        final supplier = suppliers[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Card(
                            elevation: 2,
                            shadowColor: Colors.blue.withOpacity(0.1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => SupplierDetailsScreen(
                                          supplier: supplier,
                                        ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Hero(
                                      tag: 'supplier_${supplier.id}',
                                      child: CircleAvatar(
                                        radius: 28,
                                        backgroundColor: Colors.blue.shade100,
                                        child: Text(
                                          supplier.name
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            supplier.name,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (supplier.phone != null &&
                                              supplier.phone!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4.0,
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.phone,
                                                    size: 16,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    supplier.phone!,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () async {
                                            await showDialog(
                                              context: context,
                                              builder:
                                                  (_) => AddSupplierDialog(
                                                    existingSupplier: supplier,
                                                  ),
                                            );
                                            _refreshSuppliers();
                                          },
                                          tooltip: 'تعديل',
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () async {
                                            final confirm = await showDialog<
                                              bool
                                            >(
                                              context: context,
                                              builder:
                                                  (_) => AlertDialog(
                                                    title: const Text(
                                                      'تأكيد الحذف',
                                                    ),
                                                    content: Text(
                                                      'هل تريد حذف ${supplier.name}؟',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              context,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'إلغاء',
                                                        ),
                                                      ),
                                                      ElevatedButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              context,
                                                              true,
                                                            ),
                                                        child: const Text(
                                                          'حذف',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            );
                                            if (confirm == true) {
                                              await databaseHelper
                                                  .deleteSupplier(supplier.id!);
                                              _refreshSuppliers();
                                            }
                                          },
                                          tooltip: 'حذف',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
