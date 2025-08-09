import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  List<Map<String, dynamic>> _invoices = [];
  List<Map<String, dynamic>> _filteredInvoices = [];
  bool _isLoading = true;
  DateTime? _selectedDate;
  String _sortBy = 'newest';
  double? _minTotal, _maxTotal;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: 'ر.س',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() => _isLoading = true);
    final invoices = await DatabaseHelper.instance.getAllInvoices();
    setState(() {
      _invoices = invoices;
      _filteredInvoices = invoices;
      _isLoading = false;
    });
    _applyFilters();
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = List.from(_invoices);

    // Date filter
    if (_selectedDate != null) {
      final selectedDateStr = _dateFormat.format(_selectedDate!);
      filtered =
          filtered.where((invoice) {
            final invoiceDate = DateTime.parse(invoice['date']);
            return _dateFormat.format(invoiceDate) == selectedDateStr;
          }).toList();
    }

    // Total amount range filter
    if (_minTotal != null) {
      filtered =
          filtered.where((invoice) => invoice['total'] >= _minTotal!).toList();
    }
    if (_maxTotal != null) {
      filtered =
          filtered.where((invoice) => invoice['total'] <= _maxTotal!).toList();
    }

    // Sorting
    filtered.sort((a, b) {
      final dateA = DateTime.parse(a['date']);
      final dateB = DateTime.parse(b['date']);
      return _sortBy == 'newest'
          ? dateB.compareTo(dateA)
          : dateA.compareTo(dateB);
    });

    setState(() => _filteredInvoices = filtered);
  }

  Future<void> _showDatePickerDialog() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('ar', ''),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _applyFilters();
      });
    }
  }

  void _showTotalRangeDialog() {
    final minController = TextEditingController(
      text: _minTotal?.toStringAsFixed(2) ?? '',
    );
    final maxController = TextEditingController(
      text: _maxTotal?.toStringAsFixed(2) ?? '',
    );

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تصفية حسب المبلغ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: minController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'الحد الأدنى',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: maxController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'الحد الأقصى',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _minTotal =
                        minController.text.isNotEmpty
                            ? double.tryParse(minController.text)
                            : null;
                    _maxTotal =
                        maxController.text.isNotEmpty
                            ? double.tryParse(maxController.text)
                            : null;
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
                child: const Text('تطبيق'),
              ),
            ],
          ),
    );
  }

  Future<void> _returnFullInvoice(Map invoice) async {
    final List<dynamic> items = invoice['items'];

    final List<Map<String, dynamic>> returnItems =
        items.map((item) {
          return {
            'name': item['product_name'],
            'quantity': item['quantity'],
            'price': item['price'],
            'id': null, // لن يتم خصمها
          };
        }).toList();

    final double totalReturn = returnItems.fold(0, (sum, item) {
      return sum + (item['quantity'] * item['price']);
    });

    await DatabaseHelper.instance.saveInvoice(
      -totalReturn, // بالسالب لإظهار أنه مرتجع
      returnItems,
      customerId: invoice['customer_id'],
      paid: 0,
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم إرجاع الفاتورة بالكامل')));
  }

  Future<void> _returnItem(Map invoice, Map item) async {
    await DatabaseHelper.instance.saveInvoice(
      -(item['price'] * item['quantity']),
      [
        {
          'name': item['product_name'],
          'quantity': item['quantity'],
          'price': item['price'],
          'id': null,
        },
      ],
      customerId: invoice['customer_id'],
      paid: 0,
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم إرجاع المنتج: ${item['product_name']}')),
    );
  }

  void _showInvoiceDetails(int invoiceId) async {
    final invoice = await DatabaseHelper.instance.getInvoiceWithItems(
      invoiceId,
    );
    if (invoice == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    if (invoice['original_invoice_id'] == null) ...[
                      ElevatedButton.icon(
                        onPressed: () => _returnFullInvoice(invoice),
                        icon: const Icon(Icons.undo),
                        label: const Text("إرجاع كامل الفاتورة"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'فاتورة #${invoice['id']}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🗓 التاريخ: ${DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.parse(invoice['date']))}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '💵 الإجمالي: ${_currencyFormat.format(invoice['total'])}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '🛒 المنتجات',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount: invoice['items'].length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = invoice['items'][index];
                          final int quantity = item['quantity'];
                          final double price = item['price'];
                          final double total = quantity * price;

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade300,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.teal.shade100,
                                child: Text(quantity.toString()),
                              ),
                              title: Text(item['product_name']),
                              subtitle: Text(
                                'السعر: ${_currencyFormat.format(price)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _currencyFormat.format(total),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.undo,
                                      color: Colors.red,
                                    ),
                                    tooltip: 'إرجاع هذا المنتج',
                                    onPressed: () => _returnItem(invoice, item),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,

        title: const Text('الفواتير'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterOptions,
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredInvoices.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.receipt_long,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text('لا توجد فواتير'),
                    if (_selectedDate != null ||
                        _minTotal != null ||
                        _maxTotal != null)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedDate = null;
                            _minTotal = null;
                            _maxTotal = null;
                            _applyFilters();
                          });
                        },
                        child: const Text('إزالة الفلاتر'),
                      ),
                  ],
                ),
              )
              : RefreshIndicator(
                onRefresh: _loadInvoices,
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _filteredInvoices.length,
                  itemBuilder: (context, index) {
                    final invoice = _filteredInvoices[index];
                    return Card(
                      color: Colors.white,
                      elevation: 4,

                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.receipt, color: Colors.blue),
                        ),
                        title: Text(
                          'فاتورة #${invoice['id']}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat(
                                'yyyy-MM-dd HH:mm',
                              ).format(DateTime.parse(invoice['date'])),
                            ),
                            SizedBox(height: 4),

                            Text(
                              _currencyFormat.format(invoice['total']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => _showInvoiceDetails(invoice['id']),
                      ),
                    );
                  },
                ),
              ),
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'خيارات التصفية',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('تصفية حسب التاريخ'),
                  trailing: Text(
                    _selectedDate != null
                        ? _dateFormat.format(_selectedDate!)
                        : 'اختر تاريخ',
                    style: TextStyle(
                      color: _selectedDate != null ? Colors.blue : Colors.grey,
                    ),
                  ),
                  onTap: _showDatePickerDialog,
                ),
                ListTile(
                  leading: const Icon(Icons.attach_money),
                  title: const Text('تصفية حسب المبلغ'),
                  trailing: Text(
                    _minTotal != null || _maxTotal != null
                        ? '${_minTotal != null ? 'من ${_minTotal!.toStringAsFixed(2)} ' : ''}'
                            '${_maxTotal != null ? 'إلى ${_maxTotal!.toStringAsFixed(2)}' : ''}'
                        : 'تعيين النطاق',
                    style: TextStyle(
                      color:
                          _minTotal != null || _maxTotal != null
                              ? Colors.blue
                              : Colors.grey,
                    ),
                  ),
                  onTap: _showTotalRangeDialog,
                ),
                const Divider(),
                const Text('ترتيب الفواتير:'),
                RadioListTile(
                  title: const Text('الأحدث أولاً'),
                  value: 'newest',
                  groupValue: _sortBy,
                  onChanged: (value) {
                    setState(() {
                      _sortBy = value.toString();
                      _applyFilters();
                    });
                    Navigator.pop(context);
                  },
                ),
                RadioListTile(
                  title: const Text('الأقدم أولاً'),
                  value: 'oldest',
                  groupValue: _sortBy,
                  onChanged: (value) {
                    setState(() {
                      _sortBy = value.toString();
                      _applyFilters();
                    });
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 16),
                if (_selectedDate != null ||
                    _minTotal != null ||
                    _maxTotal != null)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedDate = null;
                        _minTotal = null;
                        _maxTotal = null;
                        _applyFilters();
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('إزالة كل الفلاتر'),
                  ),
              ],
            ),
          ),
    );
  }
}
